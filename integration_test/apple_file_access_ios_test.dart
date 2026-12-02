import 'dart:io';
import 'dart:typed_data';

import 'package:audio_core/audio_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

Uint8List _buildSilentWavBytes({int sampleRate = 44100, int durationMs = 100}) {
  final numSamples = (sampleRate * durationMs) ~/ 1000;
  final dataSize = numSamples * 2; // 16-bit mono
  final buffer = ByteData(44 + dataSize);
  void writeAscii(int offset, String s) {
    for (var i = 0; i < s.length; i++) {
      buffer.setUint8(offset + i, s.codeUnitAt(i));
    }
  }

  writeAscii(0, 'RIFF');
  buffer.setUint32(4, 36 + dataSize, Endian.little);
  writeAscii(8, 'WAVE');
  writeAscii(12, 'fmt ');
  buffer.setUint32(16, 16, Endian.little);
  buffer.setUint16(20, 1, Endian.little); // PCM
  buffer.setUint16(22, 1, Endian.little); // mono
  buffer.setUint32(24, sampleRate, Endian.little);
  buffer.setUint32(28, sampleRate * 2, Endian.little);
  buffer.setUint16(32, 2, Endian.little);
  buffer.setUint16(34, 16, Endian.little);
  writeAscii(36, 'data');
  buffer.setUint32(40, dataSize, Endian.little);
  return buffer.buffer.asUint8List();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('iOS real device AppleFileAccess channel & sandbox behavior', (
    tester,
  ) async {
    expect(Platform.isIOS, isTrue);

    // 1. Verify AppleOpenedFiles channel is registered on audio_core.apple_file_access
    final pending = await AppleOpenedFiles.attach();
    expect(pending, isA<List<String>>());

    // 2. Verify app sandbox Documents directory behavior
    final docDir = await getApplicationDocumentsDirectory();
    final sandboxFile = File(p.join(docDir.path, '_ios_access_probe.txt'));
    await sandboxFile.writeAsString('probe');
    addTearDown(() async {
      if (await sandboxFile.exists()) {
        await sandboxFile.delete();
      }
    });

    final hasSandboxPersistent = await AppleFileAccess.hasPersistent(
      docDir.path,
    );
    expect(
      hasSandboxPersistent,
      isTrue,
      reason: 'Sandbox Documents should always be reported as accessible',
    );

    final sandboxLease = await AppleFileAccess.hold(
      path: docDir.path,
      holder: AppleFileAccessHolder.scanner,
    );
    expect(sandboxLease.granted, isTrue);

    final content = await AppleFileAccess.withRead(
      sandboxFile.path,
      () => sandboxFile.readAsString(),
    );
    expect(content, 'probe');

    await sandboxLease.release();

    // 3. Verify unauthorized external container path behavior
    const unauthorizedPath =
        '/var/mobile/Containers/Data/Application/00000000-0000-0000-0000-000000000000/Documents/nonexistent.mp3';
    expect(await AppleFileAccess.hasPersistent(unauthorizedPath), isFalse);
    expect(await AppleFileAccess.registerPersistent(unauthorizedPath), isFalse);
    expect(await AppleFileAccess.resolveBookmarkPath(unauthorizedPath), isNull);

    final deniedLease = await AppleFileAccess.hold(
      path: unauthorizedPath,
      holder: AppleFileAccessHolder.scanner,
    );
    expect(
      deniedLease.granted,
      isFalse,
      reason: 'Unauthorized external path must report granted=false on real iOS',
    );
    await deniedLease.release();
  });

  testWidgets(
    '真机复现1：其他 App 容器存在与自身沙盒同名文件时，不能被原生误放行',
    (tester) async {
      expect(Platform.isIOS, isTrue);

      final docDir = await getApplicationDocumentsDirectory();
      final localFile = File(p.join(docDir.path, '_ios_collision_probe.mp3'));
      await localFile.writeAsString('local-sandbox-copy');
      addTearDown(() async {
        if (await localFile.exists()) {
          await localFile.delete();
        }
      });

      const otherAppSameNamePath =
          '/var/mobile/Containers/Data/Application/00000000-0000-0000-0000-000000000000/Documents/_ios_collision_probe.mp3';

      final lease = await AppleFileAccess.hold(
        path: otherAppSameNamePath,
        holder: AppleFileAccessHolder.scanner,
      );
      addTearDown(
        () => AppleFileAccess.release(
          path: otherAppSameNamePath,
          holder: AppleFileAccessHolder.scanner,
        ),
      );

      expect(
        lease.granted,
        isFalse,
        reason: '未授权的其他 App 容器路径不能因为自身沙盒恰好有同名文件而被原生 resolveSandboxInternalPath 误放行',
      );
    },
  );

  testWidgets(
    '真机复现2：播放控制器连续切歌时，旧曲目的 playback 作用域租约应及时释放',
    (tester) async {
      expect(Platform.isIOS, isTrue);

      final docDir = await getApplicationDocumentsDirectory();
      final wavBytes = _buildSilentWavBytes();
      final track1 = File(p.join(docDir.path, '_ios_switch_1.wav'));
      final track2 = File(p.join(docDir.path, '_ios_switch_2.wav'));
      final track3 = File(p.join(docDir.path, '_ios_switch_3.wav'));
      await track1.writeAsBytes(wavBytes, flush: true);
      await track2.writeAsBytes(wavBytes, flush: true);
      await track3.writeAsBytes(wavBytes, flush: true);
      addTearDown(() async {
        await AppleFileAccess.releaseAll(holder: AppleFileAccessHolder.playback);
        for (final f in [track1, track2, track3]) {
          if (await f.exists()) await f.delete();
        }
      });

      final controller = AudioCoreController();
      await controller.initialize();
      await AppleFileAccess.releaseAll(holder: AppleFileAccessHolder.playback);

      await controller.playTrackUri(track1.path, autoPlay: false);
      await controller.playTrackUri(track2.path, autoPlay: false);
      await controller.playTrackUri(track3.path, autoPlay: false);

      expect(
        AppleFileAccess.isHeld(
          path: track3.path,
          holder: AppleFileAccessHolder.playback,
        ),
        isTrue,
        reason: '当前播放曲目应持有 playback 租约',
      );
      expect(
        AppleFileAccess.isHeld(
          path: track1.path,
          holder: AppleFileAccessHolder.playback,
        ),
        isFalse,
        reason: '切歌后上一首曲目（track1）的 playback 租约应释放，不能无限累积',
      );
      expect(
        AppleFileAccess.isHeld(
          path: track2.path,
          holder: AppleFileAccessHolder.playback,
        ),
        isFalse,
        reason: '切歌后上一首曲目（track2）的 playback 租约应释放，不能无限累积',
      );
    },
  );
}
