import 'dart:io';
import 'dart:typed_data';

import 'package:audio_core/audio_core.dart' hide Playlist;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/library/playlist_service.dart';
import 'package:vynody/player/lyrics/lyrics_cache_repository.dart';
import 'package:vynody/player/lyrics/lyrics_service.dart';
import 'package:vynody/player/lyrics/sources/sidecar_lrc_provider.dart';
import 'package:vynody/player/scanner/ios_path_manager.dart';
import 'package:vynody/player/scanner/scanner_path_utils.dart';
import 'package:vynody/player/settings/settings_service.dart';
import 'package:vynody/utils/artwork_export_helper.dart';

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

  testWidgets(
    '真机复现3：APFS .minimalBookmark 内核往返与 /private/var 路径去重等价性',
    (tester) async {
      expect(Platform.isIOS, isTrue);

      final docDir = await getApplicationDocumentsDirectory();
      final probeFile = File(p.join(docDir.path, '_ios_bookmark_roundtrip.wav'));
      await probeFile.writeAsBytes(_buildSilentWavBytes(), flush: true);
      addTearDown(() async {
        await AppleFileAccess.releaseAll(holder: AppleFileAccessHolder.playback);
        if (await probeFile.exists()) {
          await probeFile.delete();
        }
      });

      final roundtripPath = await MethodChannelAppleFileAccessGateway.channel
          .invokeMethod<String>(
            'debugVerifyMinimalBookmarkRoundtrip',
            <String, Object?>{'path': probeFile.path},
          );
      expect(
        roundtripPath,
        isNotNull,
        reason: '真机 APFS 上创建并解析 .minimalBookmark 必须成功',
      );

      final rawPath = probeFile.path;
      final varPath = rawPath.startsWith('/private/var/')
          ? rawPath.substring('/private'.length)
          : rawPath;
      final privateVarPath = varPath.startsWith('/var/')
          ? '/private$varPath'
          : varPath;

      await AppleFileAccess.hold(
        path: privateVarPath,
        holder: AppleFileAccessHolder.playback,
      );
      await AppleFileAccess.hold(
        path: varPath,
        holder: AppleFileAccessHolder.playback,
      );

      expect(
        AppleFileAccess.heldPaths(holder: AppleFileAccessHolder.playback),
        equals(<String>{AppleFileAccessManager.normalizePath(varPath)}),
        reason: '/private/var 与 /var 必须去重为同一规范租约键',
      );
    },
  );

  testWidgets(
    '真机复现4：Crossfade 交叉淡入期间双曲目同时保有 playback 租约，过渡结束后旧曲目自动释放',
    (tester) async {
      expect(Platform.isIOS, isTrue);

      final docDir = await getApplicationDocumentsDirectory();
      final wavBytes = _buildSilentWavBytes(durationMs: 2000);
      final track1 = File(p.join(docDir.path, '_ios_crossfade_1.wav'));
      final track2 = File(p.join(docDir.path, '_ios_crossfade_2.wav'));
      await track1.writeAsBytes(wavBytes, flush: true);
      await track2.writeAsBytes(wavBytes, flush: true);
      addTearDown(() async {
        await AppleFileAccess.releaseAll(holder: AppleFileAccessHolder.playback);
        for (final f in [track1, track2]) {
          if (await f.exists()) await f.delete();
        }
      });

      final controller = AudioCoreController();
      await controller.initialize();
      await AppleFileAccess.releaseAll(holder: AppleFileAccessHolder.playback);

      // 先正常开始播放 track1，确保满足 NativeCrossfadeTransition 的 isActivelyPlaying 条件
      await controller.playTrackUri(track1.path, autoPlay: true);
      await Future<void>.delayed(const Duration(milliseconds: 200));

      await controller.crossfadeToUri(
        track2.path,
        duration: const Duration(milliseconds: 400),
      );

      expect(
        AppleFileAccess.isHeld(
          path: track1.path,
          holder: AppleFileAccessHolder.playback,
        ),
        isTrue,
        reason: 'Crossfade 刚开始时，正在淡出的 track1 不能被提前释放',
      );
      expect(
        AppleFileAccess.isHeld(
          path: track2.path,
          holder: AppleFileAccessHolder.playback,
        ),
        isTrue,
        reason: 'Crossfade 目标曲目 track2 必须持有 playback 租约',
      );

      // 等待 duration(400ms) + 150ms 缓冲后，旧曲目租约应自动回收
      await Future<void>.delayed(const Duration(milliseconds: 750));
      expect(
        AppleFileAccess.isHeld(
          path: track1.path,
          holder: AppleFileAccessHolder.playback,
        ),
        isFalse,
        reason: 'Crossfade 淡出完成后旧曲目 track1 的租约应自动释放',
      );
      expect(
        AppleFileAccess.isHeld(
          path: track2.path,
          holder: AppleFileAccessHolder.playback,
        ),
        isTrue,
      );

      await controller.clearPlayback();
    },
  );

  testWidgets(
    '真机复现5：真机沙盒 UUID 迁移与歌单防误改端到端验证',
    (tester) async {
      expect(Platform.isIOS, isTrue);

      final docDir = await getApplicationDocumentsDirectory();
      final libDir = await getApplicationSupportDirectory();
      final tempDir = await getTemporaryDirectory();
      final prefs = await SharedPreferences.getInstance();

      const fakeOldUuid = '11111111-2222-3333-4444-555555555555';
      final oldContainerPrefix =
          '/var/mobile/Containers/Data/Application/$fakeOldUuid';

      ScannerPathUtils.setIosSandboxDirs(
        docDir: docDir.path,
        libDir: libDir.path,
        historicalSandboxUuids: const [fakeOldUuid],
      );

      // 1. 验证自定义背景图在真机沙盒 UUID 升级后自动映射到当前 Application Support
      final bgDir = Directory(p.join(libDir.path, 'custom_backgrounds'));
      await bgDir.create(recursive: true);
      final bgFile = File(p.join(bgDir.path, '_ios_bg_probe.png'));
      await bgFile.writeAsBytes(const <int>[1, 2, 3, 4], flush: true);

      // externalRoot 不能位于 docDir 内，否则会被 externalRoots 过滤掉
      final extRootDir = Directory(p.join(tempDir.path, '_ios_ext_root_probe'));
      await extRootDir.create(recursive: true);
      final realExtSong = File(p.join(extRootDir.path, 'sub', 'real.wav'));
      await realExtSong.create(recursive: true);
      await realExtSong.writeAsBytes(_buildSilentWavBytes(), flush: true);

      final prevBg = prefs.getString('playback_background_custom_image_path');
      final prevRoots = prefs.getStringList('root_paths');
      addTearDown(() async {
        if (prevBg != null) {
          await prefs.setString('playback_background_custom_image_path', prevBg);
        } else {
          await prefs.remove('playback_background_custom_image_path');
        }
        if (prevRoots != null) {
          await prefs.setStringList('root_paths', prevRoots);
        } else {
          await prefs.remove('root_paths');
        }
        if (await bgFile.exists()) await bgFile.delete();
        if (await extRootDir.exists()) await extRootDir.delete(recursive: true);
      });

      final settings = SettingsService(prefs);
      settings.playbackBackgroundCustomImagePath =
          '$oldContainerPrefix/Library/Application Support/custom_backgrounds/_ios_bg_probe.png';
      expect(
        IosPathManager.resolveSandboxPath(settings.playbackBackgroundCustomImagePath),
        IosPathManager.normalize(bgFile.path),
      );
      expect(File(settings.playbackBackgroundCustomImagePath).existsSync(), isTrue);

      // 2. 验证歌单自愈在真机上不会把不存在的歌曲误改写到外部目录，存在时可正常恢复
      await prefs.setStringList('root_paths', [extRootDir.path]);
      final playlistService = PlaylistService();
      await Future<void>.delayed(const Duration(milliseconds: 100));

      final missingSongPath = p.join(docDir.path, 'deleted', 'missing.wav');
      final movableSongPath = p.join(docDir.path, 'sub', 'real.wav');
      await playlistService.addPlaylist(
        Playlist(
          id: '_ios_integration_heal_pl',
          name: 'iOS Integration Heal',
          songs: [
            MusicFile(path: missingSongPath, name: 'missing.wav', isMissing: true),
            MusicFile(path: movableSongPath, name: 'real.wav', isMissing: true),
          ],
        ),
      );
      addTearDown(() => playlistService.deletePlaylist('_ios_integration_heal_pl'));

      await playlistService.refreshRootPaths();
      final pl = playlistService.playlists.firstWhere(
        (item) => item.id == '_ios_integration_heal_pl',
      );
      expect(pl.songs[0].path, missingSongPath);
      expect(pl.songs[1].path, ScannerPathUtils.normalizePath(realExtSong.path));
      expect(pl.songs[1].isMissing, isFalse);
    },
  );

  testWidgets(
    '真机复现6（第四轮）：旁挂 LRC、封面导出与外部 thumbnails 路径分类在真机通道闭环',
    (tester) async {
      expect(Platform.isIOS, isTrue);

      final docDir = await getApplicationDocumentsDirectory();
      final supportDir = await getApplicationSupportDirectory();
      IosPathManager.configure(docDir: docDir.path, libDir: supportDir.path);

      // 1. 外部容器 Documents 下的 thumbnails 文件夹不应被重写为内部缓存路径
      const otherAppThumb =
          '/var/mobile/Containers/Data/Application/OTHER-APP-UUID/Documents/thumbnails/cover.jpg';
      expect(
        IosPathManager.classify(otherAppThumb),
        IosPathKind.externalAppContainer,
      );
      expect(
        IosPathManager.resolveSandboxPath(otherAppThumb),
        otherAppThumb,
      );

      // 2. SidecarLrcProvider 与 ArtworkExportHelper 在真机上通过 AppleFileAccess.withRead 正常读取
      final probeDir = Directory(p.join(docDir.path, '_ios_r4_probe'));
      await probeDir.create(recursive: true);
      final songFile = File(p.join(probeDir.path, 'demo.wav'));
      final lrcFile = File(p.join(probeDir.path, 'demo.lrc'));
      final coverFile = File(p.join(probeDir.path, 'cover.jpg'));
      await songFile.writeAsBytes(_buildSilentWavBytes(), flush: true);
      await lrcFile.writeAsString('[00:00.50]Real iOS Sidecar LRC', flush: true);
      await coverFile.writeAsBytes(const <int>[0xFF, 0xD8, 0xFF, 0xE0], flush: true);
      addTearDown(() async {
        if (await probeDir.exists()) {
          await probeDir.delete(recursive: true);
        }
      });

      final provider = SidecarLrcProvider(
        cacheRepository: LyricsCacheRepository(),
      );
      final lyricResult = await provider.load(
        LyricsQuery(
          filePath: songFile.path,
          fileName: 'demo.wav',
          title: 'Demo',
          artist: 'Artist',
          album: 'Album',
          duration: const Duration(seconds: 1),
        ),
        saveToDb: false,
      );
      expect(lyricResult, isNotNull);
      expect(lyricResult!.lyricsText, contains('Real iOS Sidecar LRC'));

      final coverBytes = await ArtworkExportHelper.resolveCoverBytes(
        filePath: coverFile.path,
      );
      expect(coverBytes, isNotNull);
      expect(coverBytes!.length, 4);
    },
  );
}
