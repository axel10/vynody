import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vynody/player/lyrics/desktop_lyrics_manager.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/lyrics/lyrics_controller_dependencies.dart';
import 'package:vynody/player/lyrics/lyrics_cache_repository.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/lyrics/lyrics_controller.dart';
import 'package:vynody/player/lyrics/lyrics_controller_state.dart';
import 'package:vynody/player/lyrics/lyrics_ai_service.dart';
import 'package:vynody/player/lyrics/lyrics_ai_task_queue.dart';
import 'package:vynody/player/lyrics/lyrics_preheat_controller.dart';
import 'package:vynody/player/lyrics/lyrics_service.dart';
import 'package:vynody/player/remote/remote_service_providers.dart';

final lyricsControllerDependenciesProvider =
    Provider<LyricsControllerDependencies>((ref) {
      final audioService = ref.read(audioServiceProvider);
      return audioService.lyricsControllerDependencies;
    });

final lyricsCacheRepositoryProvider = Provider<LyricsCacheRepository>((ref) {
  final deps = ref.watch(lyricsControllerDependenciesProvider);
  return LyricsCacheRepository(db: deps.db);
});

final lyricsAiRuntimeConfigProvider = Provider<LyricsAiRuntimeConfig>((ref) {
  return ref.watch(
    settingsServiceProvider.select(
      (settings) => LyricsAiRuntimeConfig(
        generationPrimaryModel: settings.generationPrimaryModel,
        generationFallbackModel: settings.generationFallbackModel,
        karaokePrimaryModel: settings.karaokePrimaryModel,
        karaokeFallbackModel: settings.karaokeFallbackModel,
        translationPrimaryModel: settings.translationPrimaryModel,
        translationFallbackModel: settings.translationFallbackModel,
        geminiApiKey: settings.geminiApiKey,
        openRouterApiKey: settings.openRouterApiKey,
        doubaoApiKey: settings.doubaoApiKey,
        deepseekApiKey: settings.deepseekApiKey,
        customProviderApiKey: settings.customProviderApiKey,
        customProviderBaseUrl: settings.customProviderBaseUrl,
        customProviderName: settings.customProviderName,
        customProviderProtocol: settings.customProviderProtocol,
        customProviderOpenAiAudioFormat:
            settings.customProviderOpenAiAudioFormat,
        customProviderGeminiAudioUploadMode:
            settings.customProviderGeminiAudioUploadMode,
        customProviders: settings.customProviders,
      ),
    ),
  );
});

final lyricsAiServiceProvider = Provider<LyricsAiService>((ref) {
  return LyricsAiService(
    readConfig: () => ref.read(lyricsAiRuntimeConfigProvider),
    remoteMediaResolver: () => ref.read(remoteMediaResolverProvider.future),
  );
});

final lyricsServiceProvider = Provider<LyricsService>((ref) {
  return LyricsService(
    remoteLyricsFetcher: (query, {CancelToken? cancelToken}) async {
      final resolver = await ref.read(remoteMediaResolverProvider.future);
      // 必须带上真实元数据：服务端若不支持 getLyricsBySongId，
      // 会退回到按 artist+title 查询，缺了元数据就必然查空。
      return resolver.fetchLyrics(
        MusicFile(
          path: query.filePath,
          name: query.fileName,
          title: query.title,
          artist: query.artist,
          album: query.album,
        ),
        cancelToken: cancelToken,
      );
    },
    // 同目录同名 lrc：本地走文件系统，WebDAV / SMB 由此读取远端旁挂文件。
    remoteSidecarReader: (songPath) async {
      final resolver = await ref.read(remoteMediaResolverProvider.future);
      return resolver.fetchSidecarLrc(songPath);
    },
    // 内嵌歌词：远程走 HTTP Range 分片读取，不下载整首。
    remoteEmbeddedLyricsReader: (songPath) async {
      final resolver = await ref.read(remoteMediaResolverProvider.future);
      return resolver.fetchEmbeddedLyrics(songPath);
    },
  );
});



final lyricsTranslationLanguageCodeProvider = Provider<String>((ref) {
  return ref.watch(
    settingsServiceProvider.select(
      (settings) => settings.effectiveLyricsTranslationTargetLanguageCode,
    ),
  );
});

final lyricsAiTaskQueueProvider = Provider<LyricsAiTaskQueue>((ref) {
  return LyricsAiTaskQueue();
});

final lyricsPreheatProvider =
    NotifierProvider<LyricsPreheatController, LyricsPreheatState>(
      LyricsPreheatController.new,
    );

final lyricsControllerProvider =
    NotifierProvider<LyricsController, LyricsControllerState>(
      LyricsController.new,
    );

class _LyricsPanelScrollStateNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setScrolling(bool value) {
    state = value;
  }
}

class _LyricsLayoutRevisionNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void bump() {
    state = state + 1;
  }
}

final lyricsPanelScrollAnimatingProvider =
    NotifierProvider<_LyricsPanelScrollStateNotifier, bool>(
      _LyricsPanelScrollStateNotifier.new,
    );

final lyricsLayoutRevisionProvider =
    NotifierProvider<_LyricsLayoutRevisionNotifier, int>(
      _LyricsLayoutRevisionNotifier.new,
    );

final desktopLyricsManagerProvider = Provider<DesktopLyricsManager>((ref) {
  final manager = DesktopLyricsManager(ref);
  ref.onDispose(() => manager.dispose());
  return manager;
});

