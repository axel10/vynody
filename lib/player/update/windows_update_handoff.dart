import 'dart:async';
import 'dart:convert';
import 'dart:io';

const updaterFileName = 'VynodyUpdater.exe';
const pendingFileName = 'pending';

/// Keep the protocol free of Flutter dependencies so a disposable Dart
/// process can exercise the exact shutdown sequence on Windows.
Future<void> startWindowsUpdater({
  required File helper,
  required Directory job,
  required String kind,
  required String digest,
  required bool restart,
}) async {
  // A temporary copy can replace the installed helper along with the player.
  final exe = await helper.copy(
    File.fromUri(job.uri.resolve(updaterFileName)).path,
  );
  final process = await Process.start(
    exe.path,
    ['--apply', '$pid', kind, digest, restart ? 'restart' : 'exit'],
    workingDirectory: job.path,
    mode: ProcessStartMode.detachedWithStdio,
  );
  unawaited(process.stderr.drain<void>());
  await process.stdin.close();
  // READY confirms that the helper has opened the player handle, checked
  // the installation type and locked the verified bytes against changes.
  final reply = await process.stdout
      .transform(utf8.decoder)
      .transform(const LineSplitter())
      .first
      .timeout(const Duration(seconds: 20));
  if (reply != 'READY') throw StateError('Updater rejected the handoff');
  // A detached process cannot rely on stdin surviving player shutdown.
  // Leave this marker for the next launch if installation fails.
  await File.fromUri(job.uri.resolve(pendingFileName)).create(exclusive: true);
}
