import 'dart:io';
import 'dart:typed_data';

import 'package:audio_core/audio_core.dart' hide Playlist;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:scoped_file_access/scoped_file_access.dart';
import 'package:scoped_file_access/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/library/playlist_service.dart';
import 'package:vynody/player/lyrics/lyrics_cache_repository.dart';
import 'package:vynody/player/lyrics/lyrics_service.dart';
import 'package:vynody/player/lyrics/sources/sidecar_lrc_provider.dart';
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

  testWidgets('iOS real device ScopedFileAccess channel & sandbox behavior', (
    tester,
  ) async {
    expect(Platform.isIOS, isTrue);

    // 1. Verify drainPendingOpenedFiles works cleanly
    final pending = await ScopedFileAccess.drainPendingOpenedFiles();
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

    final hasSandboxPersistent = await ScopedFileAccess.hasPersistentGrant(
      docDir.path,
    );
    expect(
      hasSandboxPersistent,
      isTrue,
      reason: 'Sandbox Documents should always be reported as accessible',
    );

    final sandboxLease = await ScopedFileAccess.hold(
      docDir.path,
      holder: ScopedAccessHolder.scanner,
    );
    expect(sandboxLease.granted, isTrue);

    final content = await ScopedFileAccess.withReadAccess(
      sandboxFile.path,
      (readablePath) => File(readablePath).readAsString(),
    );
    expect(content, 'probe');

    await sandboxLease.release();

    // 3. Verify unauthorized external container path behavior
    const unauthorizedPath =
        '/var/mobile/Containers/Data/Application/00000000-0000-0000-0000-000000000000/Documents/nonexistent.mp3';
    expect(await ScopedFileAccess.hasPersistentGrant(unauthorizedPath), isFalse);
    expect(
      await ScopedFileAccess.registerPersistentGrant(unauthorizedPath),
      isFalse,
    );

    final deniedLease = await ScopedFileAccess.hold(
      unauthorizedPath,
      holder: ScopedAccessHolder.scanner,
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

      final lease = await ScopedFileAccess.hold(
        otherAppSameNamePath,
        holder: ScopedAccessHolder.scanner,
      );
      addTearDown(
        () => ScopedFileAccess.release(
          otherAppSameNamePath,
          holder: ScopedAccessHolder.scanner,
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
        await ScopedFileAccess.releaseHolder(ScopedAccessHolder.playback);
        for (final f in [track1, track2, track3]) {
          if (await f.exists()) await f.delete();
        }
      });

      final controller = AudioCoreController();
      await controller.initialize();
      await ScopedFileAccess.releaseHolder(ScopedAccessHolder.playback);

      await controller.playTrackUri(track1.path, autoPlay: false);
      await controller.playTrackUri(track2.path, autoPlay: false);
      await controller.playTrackUri(track3.path, autoPlay: false);

      expect(
        ScopedFileAccess.isHeld(
          track3.path,
          holder: ScopedAccessHolder.playback,
        ),
        isTrue,
        reason: '当前播放曲目应持有 playback 租约',
      );
      expect(
        ScopedFileAccess.isHeld(
          track1.path,
          holder: ScopedAccessHolder.playback,
        ),
        isFalse,
        reason: '切歌后上一首曲目（track1）的 playback 租约应释放，不能无限累积',
      );
      expect(
        ScopedFileAccess.isHeld(
          track2.path,
          holder: ScopedAccessHolder.playback,
        ),
        isFalse,
        reason: '切歌后上一首曲目（track2）的 playback 租约应释放，不能无限累积',
      );
    },
  );

  testWidgets(
    '真机复现3：沙盒内 /private/var 与 /var 路径租约键去重等价性',
    (tester) async {
      expect(Platform.isIOS, isTrue);

      final docDir = await getApplicationDocumentsDirectory();
      final probeFile = File(p.join(docDir.path, '_ios_bookmark_roundtrip.wav'));
      await probeFile.writeAsBytes(_buildSilentWavBytes(), flush: true);
      addTearDown(() async {
        await ScopedFileAccess.releaseHolder(ScopedAccessHolder.playback);
        if (await probeFile.exists()) {
          await probeFile.delete();
        }
      });

      // 注：自身沙盒路径在原生层由 sandboxChecker 直接放行，此处验证的是
      // Dart 侧 /private/var 与 /var 租约键归一去重；真实外部 APFS 书签往返
      // 由下方「已授权外部目录」用例覆盖。
      expect(
        await ScopedFileAccess.registerPersistentGrant(probeFile.path),
        isTrue,
      );

      final rawPath = probeFile.path;
      final varPath = rawPath.startsWith('/private/var/')
          ? rawPath.substring('/private'.length)
          : rawPath;
      final privateVarPath = varPath.startsWith('/var/')
          ? '/private$varPath'
          : varPath;

      await ScopedFileAccess.hold(
        privateVarPath,
        holder: ScopedAccessHolder.playback,
      );
      await ScopedFileAccess.hold(
        varPath,
        holder: ScopedAccessHolder.playback,
      );

      expect(
        ScopedFileAccess.heldPaths(holder: ScopedAccessHolder.playback),
        equals(<String>{AppleScopedFileAccessBackend.normalizeApplePath(varPath)}),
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
        await ScopedFileAccess.releaseHolder(ScopedAccessHolder.playback);
        for (final f in [track1, track2]) {
          if (await f.exists()) await f.delete();
        }
      });

      final controller = AudioCoreController();
      await controller.initialize();
      await ScopedFileAccess.releaseHolder(ScopedAccessHolder.playback);

      // 先正常开始播放 track1，确保满足 NativeCrossfadeTransition 的 isActivelyPlaying 条件
      await controller.playTrackUri(track1.path, autoPlay: true);
      await Future<void>.delayed(const Duration(milliseconds: 200));

      await controller.crossfadeToUri(
        track2.path,
        duration: const Duration(milliseconds: 400),
      );

      expect(
        ScopedFileAccess.isHeld(
          track1.path,
          holder: ScopedAccessHolder.playback,
        ),
        isTrue,
        reason: 'Crossfade 刚开始时，正在淡出的 track1 不能被提前释放',
      );
      expect(
        ScopedFileAccess.isHeld(
          track2.path,
          holder: ScopedAccessHolder.playback,
        ),
        isTrue,
        reason: 'Crossfade 目标曲目 track2 必须持有 playback 租约',
      );

      // 等待 duration(400ms) + 150ms 缓冲后，旧曲目租约应自动回收
      await Future<void>.delayed(const Duration(milliseconds: 750));
      expect(
        ScopedFileAccess.isHeld(
          track1.path,
          holder: ScopedAccessHolder.playback,
        ),
        isFalse,
        reason: 'Crossfade 淡出完成后旧曲目 track1 的租约应自动释放',
      );
      expect(
        ScopedFileAccess.isHeld(
          track2.path,
          holder: ScopedAccessHolder.playback,
        ),
        isTrue,
      );

      await controller.clearPlayback();

      // 交叉淡入结束后必须一条不剩：这是删除 _isApple 分支后最容易回归的点
      //（旧实现靠平台判断决定要不要在 Timer 里回收租约，现在无条件回收）。
      expect(
        ScopedFileAccess.heldPaths(holder: ScopedAccessHolder.playback),
        isEmpty,
        reason: '停止播放后 playback 租约必须全部释放，任何残留都会让文件被独占',
      );
    },
  );

  testWidgets(
    '真机复现7：连续切歌不累积 playback 租约，clearPlayback 后归零',
    (tester) async {
      expect(Platform.isIOS, isTrue);

      final docDir = await getApplicationDocumentsDirectory();
      final wavBytes = _buildSilentWavBytes(durationMs: 1500);
      final tracks = <File>[];
      for (var i = 0; i < 3; i++) {
        final file = File(p.join(docDir.path, '_ios_lease_cycle_$i.wav'));
        await file.writeAsBytes(wavBytes, flush: true);
        tracks.add(file);
      }
      addTearDown(() async {
        await ScopedFileAccess.releaseHolder(ScopedAccessHolder.playback);
        for (final file in tracks) {
          if (await file.exists()) await file.delete();
        }
      });

      final controller = AudioCoreController();
      await controller.initialize();
      await ScopedFileAccess.releaseHolder(ScopedAccessHolder.playback);

      for (final track in tracks) {
        await controller.playTrackUri(track.path, autoPlay: true);
        await Future<void>.delayed(const Duration(milliseconds: 300));
        expect(
          ScopedFileAccess.isHeld(
            track.path,
            holder: ScopedAccessHolder.playback,
          ),
          isTrue,
          reason: '正在播放的曲目必须持有 playback 租约',
        );
      }

      final heldAfterSwitch =
          ScopedFileAccess.heldPaths(holder: ScopedAccessHolder.playback);
      expect(
        heldAfterSwitch,
        hasLength(1),
        reason:
            '切歌只应保留当前曲目的租约，历史曲目必须已释放（实际持有：$heldAfterSwitch）',
      );

      await controller.clearPlayback();
      expect(
        ScopedFileAccess.heldPaths(holder: ScopedAccessHolder.playback),
        isEmpty,
        reason: 'clearPlayback 之后不应残留任何 playback 租约',
      );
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
        ScopedFileAccess.resolvePathSync(
          settings.playbackBackgroundCustomImagePath,
        ),
        ScopedFileAccess.resolvePathSync(bgFile.path),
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
      ScopedFileAccess.configureSandbox(
        docDir: docDir.path,
        libDir: supportDir.path,
      );

      // 1. 外部容器 Documents 下的 thumbnails 文件夹不应被重写为内部缓存路径
      const otherAppThumb =
          '/var/mobile/Containers/Data/Application/OTHER-APP-UUID/Documents/thumbnails/cover.jpg';
      expect(
        ScopedFileAccess.resolvePathSync(otherAppThumb),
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

  testWidgets('iOS withWritableFile 直写 / 原子写 / 失败回滚与临时文件清理', (
    tester,
  ) async {
    expect(Platform.isIOS, isTrue);

    final docDir = await getApplicationDocumentsDirectory();
    final target = p.join(docDir.path, '_ios_writable_probe.txt');
    final targetFile = File(target);
    addTearDown(() async {
      if (await targetFile.exists()) {
        await targetFile.delete();
      }
    });

    // 1. directOrStage —— 沙盒内应直写目标路径，不走无谓 staging
    final directPath = await ScopedFileAccess.withWritableFile<String>(
      target,
      (writablePath) async {
        await File(writablePath).writeAsString('ios-direct');
        return writablePath;
      },
    );
    expect(
      p.equals(
        AppleScopedFileAccessBackend.normalizeApplePath(directPath),
        AppleScopedFileAccessBackend.normalizeApplePath(target),
      ),
      isTrue,
      reason: '直写模式必须给出目标路径本身',
    );
    expect(await targetFile.readAsString(), 'ios-direct');

    // 2. atomic —— 必须走 staging，commit 后目标更新为完整新内容
    final stagedPath = await ScopedFileAccess.withWritableFile<String>(
      target,
      (writablePath) async {
        expect(
          p.equals(
            AppleScopedFileAccessBackend.normalizeApplePath(writablePath),
            AppleScopedFileAccessBackend.normalizeApplePath(target),
          ),
          isFalse,
          reason: 'atomic 模式必须提供独立 staging 路径',
        );
        await File(writablePath).writeAsString('ios-atomic');
        return writablePath;
      },
      mode: WriteMode.atomic,
    );
    expect(p.equals(stagedPath, target), isFalse);
    expect(await targetFile.readAsString(), 'ios-atomic');

    // 3. action 抛异常 —— 原文件不被覆盖，临时 staging 文件必须清理
    await expectLater(
      ScopedFileAccess.withWritableFile<void>(
        target,
        (writablePath) async {
          await File(writablePath).writeAsString('half-written');
          throw StateError('ios write aborted');
        },
        mode: WriteMode.atomic,
      ),
      throwsA(isA<StateError>()),
    );
    expect(
      await targetFile.readAsString(),
      'ios-atomic',
      reason: 'atomic 写入失败时目标必须保留旧内容',
    );

    final tempDir = await getTemporaryDirectory();
    final leftovers = await tempDir
        .list()
        .where((e) => p.basename(e.path).startsWith('write_'))
        .toList();
    expect(
      leftovers,
      isEmpty,
      reason: 'staging 临时文件在成功与失败路径上都应被删除',
    );
  });

  testWidgets('iOS directoryExists / fileExists / stat / canAccess / canWrite 语义边界', (
    tester,
  ) async {
    expect(Platform.isIOS, isTrue);

    final docDir = await getApplicationDocumentsDirectory();
    final probeDir = Directory(p.join(docDir.path, '_ios_semantics_probe'));
    await probeDir.create(recursive: true);
    final probeFile = File(p.join(probeDir.path, 'sample.txt'));
    await probeFile.writeAsString('hello-ios', flush: true);
    addTearDown(() async {
      if (await probeDir.exists()) {
        await probeDir.delete(recursive: true);
      }
    });

    expect(await ScopedFileAccess.directoryExists(probeDir.path), isTrue);
    expect(await ScopedFileAccess.fileExists(probeFile.path), isTrue);
    expect(
      await ScopedFileAccess.fileExists(probeDir.path),
      isFalse,
      reason: '目录不应被 fileExists 判为存在',
    );
    expect(
      await ScopedFileAccess.directoryExists(probeFile.path),
      isFalse,
      reason: '文件不应被 directoryExists 判为目录',
    );
    expect(
      await ScopedFileAccess.fileExists(p.join(probeDir.path, 'missing.txt')),
      isFalse,
    );
    expect(
      await ScopedFileAccess.directoryExists('${probeDir.path}_missing'),
      isFalse,
    );

    final fileStat = await ScopedFileAccess.stat(probeFile.path);
    expect(fileStat, isNotNull);
    expect(fileStat!.isDirectory, isFalse);
    expect(fileStat.size, 9);

    expect(await ScopedFileAccess.canAccess(probeDir.path), isTrue);
    expect(await ScopedFileAccess.canAccess(probeFile.path), isTrue);
    expect(await ScopedFileAccess.canWrite(probeDir.path), isTrue);
    expect(await ScopedFileAccess.canWrite(probeFile.path), isTrue);

    const deniedPath =
        '/var/mobile/Containers/Data/Application/00000000-0000-0000-0000-000000000000/Documents/denied.mp3';
    expect(await ScopedFileAccess.canAccess(deniedPath), isFalse);
    expect(await ScopedFileAccess.canWrite(deniedPath), isFalse);
  });

  testWidgets('iOS 扫描枚举（streamEntries / listEntries）与流式读写删闭环', (
    tester,
  ) async {
    expect(Platform.isIOS, isTrue);

    final docDir = await getApplicationDocumentsDirectory();
    final rootDir = Directory(p.join(docDir.path, '_ios_io_roundtrip_probe'));
    final subDir = Directory(p.join(rootDir.path, 'Album'));
    await subDir.create(recursive: true);
    addTearDown(() async {
      if (await rootDir.exists()) {
        await rootDir.delete(recursive: true);
      }
    });

    final wavBytes = _buildSilentWavBytes(durationMs: 150);
    final topWav = p.join(rootDir.path, '01.wav');
    final nestedWav = p.join(subDir.path, '02.wav');
    final lrcPath = p.join(subDir.path, '02.lrc');
    final streamPath = p.join(rootDir.path, 'received.bin');

    await ScopedFileAccess.writeBytes(topWav, wavBytes);
    await ScopedFileAccess.writeBytes(nestedWav, wavBytes);
    await ScopedFileAccess.writeString(lrcPath, '[00:01.00]Lyrics line');
    await ScopedFileAccess.writeStream(
      streamPath,
      Stream<List<int>>.fromIterable(const <List<int>>[
        <int>[1, 2, 3],
        <int>[4, 5, 6],
      ]),
    );

    // 1. 读回校验
    expect(await ScopedFileAccess.readString(lrcPath), '[00:01.00]Lyrics line');
    expect(await ScopedFileAccess.readBytes(topWav), equals(wavBytes));

    final streamChunks = await ScopedFileAccess.openRead(streamPath).toList();
    final streamMerged = streamChunks.expand((chunk) => chunk).toList();
    expect(streamMerged, equals(const <int>[1, 2, 3, 4, 5, 6]));

    // 2. 非递归 vs 递归枚举 + 扩展名过滤
    final shallowWavs = await ScopedFileAccess.streamEntries(
      rootDir.path,
      recursive: false,
      extensions: const <String>['.wav'],
    ).toList();
    expect(shallowWavs.map((e) => p.basename(e.path)).toSet(), {'01.wav'});

    final recursiveWavs = await ScopedFileAccess.listEntries(
      rootDir.path,
      recursive: true,
      extensions: const <String>['.wav'],
    );
    expect(
      recursiveWavs.map((e) => p.basename(e.path)).toSet(),
      {'01.wav', '02.wav'},
    );
    expect(recursiveWavs.every((e) => e.size == wavBytes.length), isTrue);

    // 3. 删除校验
    expect(await ScopedFileAccess.delete(streamPath), isTrue);
    expect(await ScopedFileAccess.fileExists(streamPath), isFalse);
  });

  testWidgets('iOS 正在播放时修改标签（边播边写）写入生效且不残留写租约', (
    tester,
  ) async {
    expect(Platform.isIOS, isTrue);

    final docDir = await getApplicationDocumentsDirectory();
    final trackFile = File(p.join(docDir.path, '_ios_play_and_tag.wav'));
    await trackFile.writeAsBytes(_buildSilentWavBytes(durationMs: 1500), flush: true);
    addTearDown(() async {
      await ScopedFileAccess.releaseHolder(ScopedAccessHolder.playback);
      await ScopedFileAccess.releaseHolder(ScopedAccessHolder.writer);
      if (await trackFile.exists()) {
        await trackFile.delete();
      }
    });

    final controller = AudioCoreController();
    await controller.initialize();
    await ScopedFileAccess.releaseHolder(ScopedAccessHolder.playback);

    await controller.playTrackUri(trackFile.path, autoPlay: true);
    await Future<void>.delayed(const Duration(milliseconds: 200));

    final updated = await controller.updateMetadata(
      AudioTrack(id: trackFile.path, uri: trackFile.path),
      metadata: const TrackMetadataUpdate(
        title: 'iOS 边播边写测试曲目',
        artist: 'Vynody Integration',
      ),
    );
    expect(updated, isTrue, reason: '正在播放时修改 WAV 标签应成功');

    final readBack = await controller.getTrackMetadata(path: trackFile.path);
    expect(readBack.title, 'iOS 边播边写测试曲目');
    expect(readBack.artist, 'Vynody Integration');
    expect(
      ScopedFileAccess.heldPaths(holder: ScopedAccessHolder.writer),
      isEmpty,
      reason: '标签写入完成后不应残留 writer 租约',
    );

    await controller.clearPlayback();
    expect(
      ScopedFileAccess.heldPaths(holder: ScopedAccessHolder.playback),
      isEmpty,
      reason: '停止播放后 playback 租约应归零',
    );
  });

  testWidgets('iOS 特殊字符路径（中文、空格、#/?%、Emoji、NFC/NFD、file://）读写与枚举兼容', (
    tester,
  ) async {
    expect(Platform.isIOS, isTrue);

    final docDir = await getApplicationDocumentsDirectory();
    final specialDir = Directory(
      p.join(docDir.path, '_ios_special_中文 专辑 #1 %20 ? 🎵'),
    );
    await specialDir.create(recursive: true);
    addTearDown(() async {
      if (await specialDir.exists()) {
        await specialDir.delete(recursive: true);
      }
    });

    final specialFile = p.join(specialDir.path, 'Cafe\u0301 #2 %50 曲目.lrc');
    await ScopedFileAccess.writeString(specialFile, '[00:00.00]Special Path OK');

    expect(await ScopedFileAccess.directoryExists(specialDir.path), isTrue);
    expect(await ScopedFileAccess.fileExists(specialFile), isTrue);
    expect(await ScopedFileAccess.readString(specialFile), '[00:00.00]Special Path OK');

    // 验证 file:// URI 经由 withReadAccess 自动归一后可读
    final fileUri = Uri.file(specialFile).toString();
    final uriContent = await ScopedFileAccess.withReadAccess(
      fileUri,
      (readablePath) => File(readablePath).readAsString(),
    );
    expect(uriContent, '[00:00.00]Special Path OK');

    final listed = await ScopedFileAccess.streamEntries(
      specialDir.path,
      recursive: false,
      extensions: const <String>['.lrc'],
    ).toList();
    expect(listed, hasLength(1));
    expect(listed.first.size, greaterThan(0));
  });

  testWidgets('iOS 已授权外部目录（若存在）跨启动书签恢复、真实读写与多 Holder 并发验证', (
    tester,
  ) async {
    expect(Platform.isIOS, isTrue);

    final docDir = await getApplicationDocumentsDirectory();
    final supportDir = await getApplicationSupportDirectory();
    ScopedFileAccess.configureSandbox(
      docDir: docDir.path,
      libDir: supportDir.path,
    );

    // 1. 跨进程启动期 syncGrants 不应抛异常
    final migrated = await ScopedFileAccess.syncGrants();
    expect(migrated, isA<Map<String, String>>());

    // 2. 筛选出非自身沙盒的真实外部授权目录
    final allRoots = await ScopedFileAccess.listGrantedRoots();
    final externalRoots = <String>[];
    for (final root in allRoots) {
      if (!ScopedFileAccess.isAppPrivatePath(root) &&
          await ScopedFileAccess.directoryExists(root)) {
        externalRoots.add(root);
      }
    }

    if (externalRoots.isEmpty) {
      // ignore: avoid_print
      print(
        '[integration] 未检测到已手动授权的 iOS 外部目录书签（共 ${allRoots.length} 条记录），'
        '跳过外部目录真实安全作用域验证；可在 App 中通过系统文件选择器授权任意外部目录后重跑。',
      );
      return;
    }

    final extRoot = externalRoots.first;
    // ignore: avoid_print
    print('[integration] 使用已授权 iOS 外部目录进行真实安全作用域验证：$extRoot');

    expect(await ScopedFileAccess.hasPersistentGrant(extRoot), isTrue);
    final resolvedRoot = await ScopedFileAccess.resolvePath(extRoot);
    expect(resolvedRoot, isNotEmpty);
    expect(await ScopedFileAccess.directoryExists(resolvedRoot), isTrue);
    expect(await ScopedFileAccess.canAccess(resolvedRoot), isTrue);

    // 3. 外部目录枚举
    final entries = await ScopedFileAccess.streamEntries(
      resolvedRoot,
      recursive: false,
    ).take(20).toList();
    expect(entries, isA<List<ScopedFileEntry>>());

    // 4. 多 Holder 并发共享同一外部目录作用域：释放 playback 后 scanner 仍保持可访问
    final scannerLease = await ScopedFileAccess.hold(
      resolvedRoot,
      holder: ScopedAccessHolder.scanner,
    );
    final playbackLease = await ScopedFileAccess.hold(
      resolvedRoot,
      holder: ScopedAccessHolder.playback,
    );
    addTearDown(() async {
      await playbackLease.release();
      await scannerLease.release();
    });

    expect(scannerLease.granted, isTrue);
    expect(playbackLease.granted, isTrue);

    // 并发瞬时 reader 访问
    final listedDuringHold = await ScopedFileAccess.withReadAccess(
      resolvedRoot,
      (readableDir) async => Directory(readableDir).list().take(5).toList(),
    );
    expect(listedDuringHold, isA<List<FileSystemEntity>>());

    // 释放 playback 后，scanner 持有的原生安全作用域必须仍然有效
    await playbackLease.release();
    expect(
      ScopedFileAccess.isHeld(resolvedRoot, holder: ScopedAccessHolder.scanner),
      isTrue,
    );
    final stillReadable = await Directory(resolvedRoot).list().take(1).toList();
    expect(stillReadable, isA<List<FileSystemEntity>>());

    // 5. 外部目录写权限与真实外部文件播放/Crossfade 验证
    final writable = await ScopedFileAccess.canWrite(resolvedRoot);
    if (!writable) {
      // 只读外部位置：确认至少读链路畅通
      if (entries.isNotEmpty) {
        expect(await ScopedFileAccess.stat(entries.first.path), isNotNull);
      }
      return;
    }

    final probeTxt = p.join(resolvedRoot, '._vynody_ios_ext_probe.txt');
    final extTrack1 = p.join(resolvedRoot, '._vynody_ios_ext_play_1.wav');
    final extTrack2 = p.join(resolvedRoot, '._vynody_ios_ext_play_2.wav');
    addTearDown(() async {
      await ScopedFileAccess.releaseHolder(ScopedAccessHolder.playback);
      for (final path in [probeTxt, extTrack1, extTrack2]) {
        if (await ScopedFileAccess.fileExists(path)) {
          await ScopedFileAccess.delete(path);
        }
      }
    });

    // 5a. 外部目录 withWritableFile 直写 / atomic / 异常回滚 / 删除
    await ScopedFileAccess.withWritableFile<void>(
      probeTxt,
      (writablePath) => File(writablePath).writeAsString('ext-direct'),
    );
    expect(await ScopedFileAccess.readString(probeTxt), 'ext-direct');

    await ScopedFileAccess.withWritableFile<void>(
      probeTxt,
      (writablePath) => File(writablePath).writeAsString('ext-atomic'),
      mode: WriteMode.atomic,
    );
    expect(await ScopedFileAccess.readString(probeTxt), 'ext-atomic');

    await expectLater(
      ScopedFileAccess.withWritableFile<void>(
        probeTxt,
        (writablePath) async {
          await File(writablePath).writeAsString('ext-corrupt');
          throw StateError('ext atomic abort');
        },
        mode: WriteMode.atomic,
      ),
      throwsA(isA<StateError>()),
    );
    expect(await ScopedFileAccess.readString(probeTxt), 'ext-atomic');
    expect(await ScopedFileAccess.delete(probeTxt), isTrue);
    expect(await ScopedFileAccess.fileExists(probeTxt), isFalse);

    // 5b. 外部目录内真实音频播放 + Crossfade 租约回收（不走沙盒短路）
    final wavBytes = _buildSilentWavBytes(durationMs: 2000);
    await ScopedFileAccess.writeBytes(extTrack1, wavBytes);
    await ScopedFileAccess.writeBytes(extTrack2, wavBytes);

    final controller = AudioCoreController();
    await controller.initialize();
    await ScopedFileAccess.releaseHolder(ScopedAccessHolder.playback);

    await controller.playTrackUri(extTrack1, autoPlay: true);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    await controller.crossfadeToUri(
      extTrack2,
      duration: const Duration(milliseconds: 400),
    );
    expect(
      ScopedFileAccess.isHeld(extTrack1, holder: ScopedAccessHolder.playback),
      isTrue,
    );
    expect(
      ScopedFileAccess.isHeld(extTrack2, holder: ScopedAccessHolder.playback),
      isTrue,
    );

    await Future<void>.delayed(const Duration(milliseconds: 750));
    expect(
      ScopedFileAccess.isHeld(extTrack1, holder: ScopedAccessHolder.playback),
      isFalse,
    );
    expect(
      ScopedFileAccess.isHeld(extTrack2, holder: ScopedAccessHolder.playback),
      isTrue,
    );

    await controller.clearPlayback();
    expect(
      ScopedFileAccess.heldPaths(holder: ScopedAccessHolder.playback),
      isEmpty,
    );
  });
}
