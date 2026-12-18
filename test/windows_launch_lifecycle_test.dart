@TestOn('windows')
library;

import 'dart:async';
import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

const int _wmClose = 0x0010;

final DynamicLibrary _user32 = DynamicLibrary.open('user32.dll');

typedef _FindWindowWNative = IntPtr Function(
  Pointer<Utf16> lpClassName,
  Pointer<Utf16> lpWindowName,
);
typedef _FindWindowWDart = int Function(
  Pointer<Utf16> lpClassName,
  Pointer<Utf16> lpWindowName,
);

typedef _PostMessageWNative = Int32 Function(
  IntPtr hWnd,
  Uint32 msg,
  IntPtr wParam,
  IntPtr lParam,
);
typedef _PostMessageWDart = int Function(
  int hWnd,
  int msg,
  int wParam,
  int lParam,
);

typedef _IsWindowVisibleNative = Int32 Function(IntPtr hWnd);
typedef _IsWindowVisibleDart = int Function(int hWnd);

final _findWindowW =
    _user32.lookupFunction<_FindWindowWNative, _FindWindowWDart>('FindWindowW');
final _postMessageW = _user32
    .lookupFunction<_PostMessageWNative, _PostMessageWDart>('PostMessageW');
final _isWindowVisible =
    _user32.lookupFunction<_IsWindowVisibleNative, _IsWindowVisibleDart>(
  'IsWindowVisible',
);

int _findVynodyMainHwnd() {
  final className = 'FLUTTER_RUNNER_WIN32_WINDOW'.toNativeUtf16();
  final windowName = 'Vynody'.toNativeUtf16();
  try {
    return _findWindowW(className, windowName);
  } finally {
    calloc.free(className);
    calloc.free(windowName);
  }
}

String _resolveReleaseExePath() {
  return p.normalize(
    p.join(
      Directory.current.path,
      'build',
      'windows',
      'x64',
      'runner',
      'Release',
      'Vynody.exe',
    ),
  );
}

File _resolveVynodyLogFile() {
  final appData = Platform.environment['APPDATA'] ?? '';
  return File(p.join(appData, 'Vynody', 'Vynody', 'logs', 'vynody.log'));
}

File _resolveRunnerLogFile() {
  final localAppData = Platform.environment['LOCALAPPDATA'] ?? '';
  return File(p.join(localAppData, 'Vynody', 'logs', 'runner-launch.log'));
}

Future<int> _readLineCount(File file) async {
  if (!await file.exists()) return 0;
  final lines = await file.readAsLines();
  return lines.length;
}

Future<List<String>> _readNewLines(File file, int fromLine) async {
  if (!await file.exists()) return const [];
  final lines = await file.readAsLines();
  if (fromLine >= lines.length) return const [];
  return lines.sublist(fromLine);
}

Future<void> _waitForWindowReady({
  required int pid,
  required File vynodyLog,
  required int logStartLine,
  required Duration timeout,
}) async {
  final deadline = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(deadline)) {
    final newLines = await _readNewLines(vynodyLog, logStartLine);
    final sawWindowReady =
        newLines.any((line) => line.contains('window ready to show'));
    final hwnd = _findVynodyMainHwnd();
    if (sawWindowReady && hwnd != 0 && _isWindowVisible(hwnd) != 0) {
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
  final tail = await _readNewLines(vynodyLog, logStartLine);
  fail(
    'Timed out after ${timeout.inSeconds}s waiting for window ready & visible '
    '(pid=$pid). New log lines:\n${tail.join('\n')}',
  );
}

void main() {
  final exePath = _resolveReleaseExePath();
  final exeExists = File(exePath).existsSync();
  final prefsFile = File(
    p.join(
      Platform.environment['APPDATA'] ?? '',
      'Vynody',
      'Vynody',
      'shared_preferences.json',
    ),
  );
  final closeActionIsExit = prefsFile.existsSync() &&
      prefsFile.readAsStringSync().contains('"flutter.close_window_action":"exit"');

  test(
    'Windows release exe launches within timeout, exits cleanly without crash, and relaunches immediately',
    () async {
      final vynodyLog = _resolveVynodyLogFile();
      final runnerLog = _resolveRunnerLogFile();
      final spawnedPids = <int>[];

      try {
        // 1. First launch: must show window within timeout.
        final logLineBeforeLaunch1 = await _readLineCount(vynodyLog);
        final runnerLineBeforeLaunch1 = await _readLineCount(runnerLog);
        final proc1 = await Process.start(exePath, const []);
        unawaited(proc1.stdout.drain<void>());
        unawaited(proc1.stderr.drain<void>());
        spawnedPids.add(proc1.pid);

        await _waitForWindowReady(
          pid: proc1.pid,
          vynodyLog: vynodyLog,
          logStartLine: logLineBeforeLaunch1,
          timeout: const Duration(seconds: 12),
        );

        // 2. Graceful exit via WM_CLOSE: must exit with code 0 (no crash).
        final hwnd1 = _findVynodyMainHwnd();
        expect(hwnd1, isNot(0));
        expect(_postMessageW(hwnd1, _wmClose, 0, 0), isNot(0));

        final exitCode1 = await proc1.exitCode.timeout(
          const Duration(seconds: 10),
        );
        expect(
          exitCode1,
          0,
          reason: 'First instance should exit cleanly with exitCode 0',
        );

        final runnerLines1 = await _readNewLines(
          runnerLog,
          runnerLineBeforeLaunch1,
        );
        expect(
          runnerLines1.any((l) => l.contains('=== wWinMain end ===')),
          isTrue,
          reason: 'Win32 message loop should exit cleanly on shutdown',
        );

        // 3. Immediate relaunch: must not be swallowed by stale mutex or hang.
        final logLineBeforeLaunch2 = await _readLineCount(vynodyLog);
        final proc2 = await Process.start(exePath, const []);
        unawaited(proc2.stdout.drain<void>());
        unawaited(proc2.stderr.drain<void>());
        spawnedPids.add(proc2.pid);

        await _waitForWindowReady(
          pid: proc2.pid,
          vynodyLog: vynodyLog,
          logStartLine: logLineBeforeLaunch2,
          timeout: const Duration(seconds: 12),
        );

        final hwnd2 = _findVynodyMainHwnd();
        expect(hwnd2, isNot(0));
        expect(_postMessageW(hwnd2, _wmClose, 0, 0), isNot(0));

        final exitCode2 = await proc2.exitCode.timeout(
          const Duration(seconds: 10),
        );
        expect(
          exitCode2,
          0,
          reason: 'Second instance should exit cleanly with exitCode 0',
        );
      } finally {
        for (final pid in spawnedPids) {
          Process.killPid(pid);
        }
      }
    },
    skip: !exeExists
        ? 'Release build not found at $exePath (run flutter build windows --release first)'
        : !closeActionIsExit
            ? 'Requires flutter.close_window_action == "exit" in shared_preferences.json'
            : false,
    timeout: const Timeout(Duration(seconds: 45)),
  );
}
