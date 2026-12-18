import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/audio/playback_source.dart';
import 'package:vynody/player/library/playlist_service.dart';
import 'package:vynody/player/scanner/scanner_service.dart';
import 'package:vynody/player/settings/settings_service.dart';
import 'package:collection/collection.dart';
import 'package:window_manager/window_manager.dart';
import 'package:vynody/pages/main_layout_riverpod.dart';
import 'package:vynody/player/platform/right_queue_drawer_controller.dart';
import 'package:vynody/player/pro/pro_license_service.dart';
import 'package:vynody/player/audio/media_drop_import_service.dart';
import 'package:vynody/player/settings/shortcut_bindings.dart';
import 'package:vynody/utils/app_log.dart';
import 'package:vynody/utils/localized_text.dart';

final standaloneQueueWindowManagerProvider =
    Provider<StandaloneQueueWindowManager>((ref) {
  final manager = StandaloneQueueWindowManager(ref);
  ref.onDispose(manager.dispose);
  return manager;
});

final isStandaloneQueueWindowOpenProvider =
    StateProvider<bool>((ref) => false);

class StandaloneQueueWindowManager {
  final Ref ref;
  String? _subWindowId;
  WindowController? _subWindowController;
  late final WindowMethodChannel _mainChannel;

  ProviderSubscription<List<MusicFile>>? _queueSub;
  ProviderSubscription<MusicFile?>? _musicSub;
  ProviderSubscription<bool>? _isPlayingSub;
  ProviderSubscription<int>? _currentIndexSub;
  ProviderSubscription<ScannerService>? _scannerSub;
  ProviderSubscription<PlaylistService>? _playlistSub;
  ProviderSubscription<SettingsService>? _settingsSub;
  StreamSubscription<void>? _windowsChangedSub;
  StreamSubscription<String>? _windowHiddenSub;
  Timer? _debounceSyncTimer;

  StandaloneQueueWindowManager(this.ref) {
    if (!Platform.isWindows && !Platform.isMacOS && !Platform.isLinux) return;
    _mainChannel = const WindowMethodChannel(
      'vynody/standalone_queue_main',
      mode: ChannelMode.unidirectional,
    );
    _initIpcHandler();
    _initWindowsChangedListener();
  }

  bool get isWindowOpen => ref.read(isStandaloneQueueWindowOpenProvider);

  void _initWindowsChangedListener() {
    _windowsChangedSub?.cancel();
    _windowsChangedSub = onWindowsChanged.listen((_) async {
      if (_subWindowId == null) return;
      try {
        final allWindows = await WindowController.getAll();
        final exists = allWindows.any((w) => w.windowId == _subWindowId);
        if (!exists) {
          AppLog.log(
            '[StandaloneQueue] Sub-window $_subWindowId closed natively',
            mirrorToConsole: true,
          );
          _onSubWindowClosed();
        }
      } catch (e) {
        AppLog.log('[StandaloneQueue] Error checking window existence: $e');
      }
    });

    _windowHiddenSub?.cancel();
    _windowHiddenSub = onWindowHidden.listen((hiddenWindowId) {
      if (_subWindowId == null || hiddenWindowId != _subWindowId) return;
      AppLog.log(
        '[StandaloneQueue] Sub-window $_subWindowId hidden natively',
        mirrorToConsole: true,
      );
      _onSubWindowHidden();
    });
  }

  void _initIpcHandler() {
    _mainChannel.setMethodCallHandler((call) async {
      AppLog.log(
        '[StandaloneQueue] IPC method received: ${call.method}',
        mirrorToConsole: true,
      );

      final audio = ref.read(audioServiceProvider);

      switch (call.method) {
        case 'request_initial_sync':
          _syncFullStateToSubWindow();
          return true;

        case 'request_thumbnail':
          final path = call.arguments as String?;
          if (path != null && path.isNotEmpty) {
            unawaited(ref.read(scannerServiceProvider).loadThumbnailForPath(path));
          }
          return true;

        case 'play_index':
          final index = call.arguments as int?;
          if (index != null) {
            audio.playAtIndex(index);
          }
          return true;

        case 'play_music':
          final songJson = call.arguments as Map?;
          if (songJson != null) {
            final song = _musicFileFromJson(Map<String, dynamic>.from(songJson));
            audio.playFile(song.path, song.name);
          }
          return true;

        case 'remove_index':
          final index = call.arguments as int?;
          if (index != null) {
            audio.removeFromPlaylist(index);
          }
          return true;

        case 'remove_indices':
          final rawIndices = call.arguments as List?;
          if (rawIndices != null) {
            final indices = rawIndices.cast<int>();
            await audio.removeTracksAt(indices);
          }
          return true;

        case 'clear_queue':
          audio.clearPlaylist();
          return true;

        case 'reorder':
          final args = call.arguments as Map?;
          if (args != null) {
            final oldIndex = args['oldIndex'] as int;
            final newIndex = args['newIndex'] as int;
            audio.moveQueueTrack(oldIndex, newIndex);
          }
          return true;

        case 'add_files':
          final args = call.arguments as Map?;
          AppLog.log('[StandaloneQueue] IPC add_files received args: $args', mirrorToConsole: true);
          debugPrint('[StandaloneQueue] IPC add_files received args: $args');
          if (args != null) {
            final paths = List<String>.from(args['paths'] ?? []);
            final insertIndex = args['insertIndex'] as int?;
            final playNow = args['playNow'] as bool? ?? false;
            await handleDroppedPaths(paths, insertIndex: insertIndex, playNow: playNow);
          }
          return true;

        case 'add_to_playlist':
          final args = call.arguments as Map?;
          if (args != null) {
            final playlistId = args['playlistId'] as String;
            final paths = List<String>.from(args['paths'] ?? []);
            await addPathsToPlaylist(playlistId, paths);
          }
          return true;

        case 'create_playlist':
          final args = call.arguments as Map?;
          final name = args?['name'] as String?;
          if (name != null && name.trim().isNotEmpty) {
            await ref.read(playlistServiceProvider).createPlaylist(name.trim());
            _syncFullStateToSubWindow();
          }
          return true;

        case 'play_playlist':
          final args = call.arguments as Map?;
          if (args != null) {
            final playlistId = args['playlistId'] as String;
            final initialIndex = args['initialIndex'] as int? ?? 0;
            final playlist = ref
                .read(playlistServiceProvider)
                .playlists
                .firstWhereOrNull((p) => p.id == playlistId);
            if (playlist != null && playlist.songs.isNotEmpty) {
              await audio.playPlaylist(
                playlist.songs,
                initialIndex: initialIndex,
                source: PlaybackSource(
                  type: PlaybackSourceType.playlist,
                  id: playlist.id,
                  name: playlist.name,
                ),
              );
            }
          }
          return true;

        case 'append_playlist_to_queue':
          final args = call.arguments as Map?;
          if (args != null) {
            final playlistId = args['playlistId'] as String;
            final playlist = ref
                .read(playlistServiceProvider)
                .playlists
                .firstWhereOrNull((p) => p.id == playlistId);
            if (playlist != null && playlist.songs.isNotEmpty) {
              await audio.appendToQueue(playlist.songs);
            }
          }
          return true;

        case 'remove_from_playlist':
          final args = call.arguments as Map?;
          if (args != null) {
            final playlistId = args['playlistId'] as String;
            final index = args['index'] as int?;
            final indices = (args['indices'] as List?)?.cast<int>() ??
                (index != null ? [index] : <int>[]);
            final validIndices = indices.where((i) => i >= 0).toList();
            if (validIndices.isNotEmpty) {
              await ref
                  .read(playlistServiceProvider)
                  .removeSongsFromPlaylist(playlistId, validIndices);
              _syncFullStateToSubWindow();
            }
          }
          return true;

        case 'reorder_playlist_songs':
          final args = call.arguments as Map?;
          if (args != null) {
            final playlistId = args['playlistId'] as String;
            final oldIndex = args['oldIndex'] as int;
            final newIndex = args['newIndex'] as int;
            await ref
                .read(playlistServiceProvider)
                .reorderSongsInPlaylist(playlistId, oldIndex, newIndex);
            _syncFullStateToSubWindow();
          }
          return true;

        case 'clear_playlist':
          final args = call.arguments as Map?;
          if (args != null) {
            final playlistId = args['playlistId'] as String;
            await ref.read(playlistServiceProvider).clearPlaylist(playlistId);
            _syncFullStateToSubWindow();
          }
          return true;

        case 'rename_playlist':
          final args = call.arguments as Map?;
          if (args != null) {
            final playlistId = args['playlistId'] as String;
            final name = args['name'] as String?;
            if (name != null && name.trim().isNotEmpty) {
              await ref
                  .read(playlistServiceProvider)
                  .renamePlaylist(playlistId, name.trim());
              _syncFullStateToSubWindow();
            }
          }
          return true;

        case 'delete_playlist':
          final args = call.arguments as Map?;
          if (args != null) {
            final playlistId = args['playlistId'] as String;
            await ref.read(playlistServiceProvider).deletePlaylist(playlistId);
            _syncFullStateToSubWindow();
          }
          return true;

        case 'enqueue_next':
          final songJson = call.arguments as Map?;
          if (songJson != null) {
            final song = _musicFileFromJson(Map<String, dynamic>.from(songJson));
            audio.enqueueNext([song]);
          }
          return true;

        case 'append_to_queue':
          final songJson = call.arguments as Map?;
          if (songJson != null) {
            final song = _musicFileFromJson(Map<String, dynamic>.from(songJson));
            audio.appendToQueue([song]);
          }
          return true;

        case 'dock_to_main':
          await closeQueueWindow();
          ref.read(rightQueueDrawerProvider.notifier).open();
          return true;

        case 'set_always_on_top':
          final isAlwaysOnTop = call.arguments as bool?;
          if (isAlwaysOnTop != null) {
            ref.read(settingsServiceProvider).isStandaloneQueueAlwaysOnTop =
                isAlwaysOnTop;
          }
          return true;

        case 'shortcut_action':
          final actionKey = call.arguments as String?;
          if (actionKey != null) {
            final action = AppShortcutActionX.fromStorageKey(actionKey);
            unawaited(_handleShortcutAction(action));
          }
          return true;

        case 'window_closed':
          _onSubWindowClosed();
          return true;

        default:
          return null;
      }
    });
  }

  Future<void> _handleShortcutAction(AppShortcutAction action) async {
    final audio = ref.read(audioServiceProvider);
    switch (action) {
      case AppShortcutAction.playPause:
        audio.togglePlay();
        break;
      case AppShortcutAction.next:
        audio.next();
        break;
      case AppShortcutAction.previous:
        audio.previous();
        break;
      case AppShortcutAction.volumeUp:
        ref
            .read(mainLayoutUiControllerProvider.notifier)
            .setVolumeHudVisible(true);
        audio.setVolume((audio.volume + 5).roundToDouble());
        break;
      case AppShortcutAction.volumeDown:
        ref
            .read(mainLayoutUiControllerProvider.notifier)
            .setVolumeHudVisible(true);
        audio.setVolume((audio.volume - 5).roundToDouble());
        break;
      case AppShortcutAction.mute:
        audio.toggleMute();
        break;
      case AppShortcutAction.seekForward:
        audio.seekRelative(const Duration(seconds: 5));
        break;
      case AppShortcutAction.seekBackward:
        audio.seekRelative(const Duration(seconds: -5));
        break;
      case AppShortcutAction.toggleFullScreen:
        if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
          final isFullScreen = await windowManager.isFullScreen();
          final next = !isFullScreen;
          await windowManager.setFullScreen(next);
          ref.read(isWindowFullScreenProvider.notifier).state = next;
        }
        break;
      case AppShortcutAction.toggleWasapiExclusive:
        if (Platform.isWindows) {
          final settings = ref.read(settingsServiceProvider);
          if (settings.hasUsedWasapiExclusive) {
            final isProUnlocked = ref.read(isProUnlockedProvider);
            final isCurrentlyExclusive =
                settings.windowsAudioOutputMode == 'wasapi_exclusive' &&
                    isProUnlocked;
            if (!isCurrentlyExclusive && isProUnlocked) {
              await audio.updateWindowsAudioOutput(mode: 'wasapi_exclusive');
            } else if (isCurrentlyExclusive) {
              await audio.updateWindowsAudioOutput(mode: 'shared');
            }
          }
        }
        break;
    }
  }

  Future<void> addPathsToPlaylist(String playlistId, List<String> paths) async {
    final songs = await ref
        .read(mediaDropImportServiceProvider)
        .addPathsToPlaylist(playlistId, paths);
    if (songs.isNotEmpty) {
      _syncFullStateToSubWindow();
    }
  }

  Future<List<MusicFile>> resolvePathsToMusicFiles(List<String> paths) async {
    return ref.read(mediaDropImportServiceProvider).resolvePathsToMusicFiles(paths);
  }

  Future<void> handleDroppedPaths(
    List<String> paths, {
    int? insertIndex,
    bool playNow = false,
  }) async {
    final songs = await ref.read(mediaDropImportServiceProvider).handleDroppedPaths(
          paths,
          insertIndex: insertIndex,
          playNow: playNow,
        );
    if (songs.isNotEmpty) {
      AppLog.log(
        '[StandaloneQueue] Successfully added ${songs.length} songs to queue, forcing sub-window sync',
        mirrorToConsole: true,
      );
      debugPrint('[StandaloneQueue] Successfully added ${songs.length} songs to queue, forcing sub-window sync');
      _syncFullStateToSubWindow();
    }
  }

  void _preloadQueueThumbnails(List<MusicFile> queue) {
    if (queue.isEmpty) return;
    final scanner = ref.read(scannerServiceProvider);
    for (final song in queue) {
      final meta = scanner.metadataMap[song.path];
      final hasThumbnail = (song.thumbnailPath != null && song.thumbnailPath!.isNotEmpty) ||
          (meta?.thumbnailPath != null && meta!.thumbnailPath!.isNotEmpty) ||
          (song.artworkPath != null && song.artworkPath!.isNotEmpty) ||
          (meta?.artworkPath != null && meta!.artworkPath!.isNotEmpty);
      if (!hasThumbnail) {
        unawaited(scanner.loadThumbnailForPath(song.path));
      }
    }
  }

  Map<String, dynamic> _buildStatePayload() {
    final queue = ref.read(audioPlaybackQueueProvider);
    final currentMusic = ref.read(audioCurrentMusicProvider);
    final currentIndex = ref.read(audioCurrentIndexProvider);
    final isPlaying = ref.read(audioIsPlayingProvider);
    final settings = ref.read(settingsServiceProvider);
    final playlistService = ref.read(playlistServiceProvider);

    _preloadQueueThumbnails(queue);

    return {
      'type': 'standalone_queue',
      'title': currentAppL10n.standaloneQueueManagerTitle,
      'appLocale': settings.appLocale,
      'queue': queue.map(_musicFileToJson).toList(),
      'playlists': playlistService.playlists.map((p) => {
        'id': p.id,
        'name': p.name,
        'songCount': p.songs.length,
        'isFavorite': p.id == PlaylistService.favoritePlaylistId,
        'isDefault': p.id == 'default',
        'songs': p.songs.map(_musicFileToJson).toList(),
      }).toList(),
      'currentPlaylistId': playlistService.currentPlaylist?.id,
      'currentMusic': currentMusic != null ? _musicFileToJson(currentMusic) : null,
      'currentIndex': currentIndex,
      'isPlaying': isPlaying,
      'themeMode': settings.themeMode.index,
      'accentColor': settings.themeColor.toARGB32(),
      'isAlwaysOnTop': settings.isStandaloneQueueAlwaysOnTop,
      'isPlayingIndicatorAnimationEnabled':
          settings.isPlayingIndicatorAnimationEnabled,
      'shortcutBindings': {
        for (final entry in settings.shortcutBindings.entries)
          entry.key.storageKey: entry.value.toJson(),
      },
    };
  }

  Future<void> openOrFocusQueueWindow() async {
    // If the right queue drawer is currently open in the main window, close it.
    unawaited(ref.read(rightQueueDrawerProvider.notifier).close(restoreWindowSize: false));

    if (_subWindowController != null) {
      try {
        await _subWindowController!.show();
        ref.read(isStandaloneQueueWindowOpenProvider.notifier).state = true;
        _startStateListening();
        _syncFullStateToSubWindow();
        return;
      } catch (e) {
        AppLog.log('[StandaloneQueue] Failed to focus existing window: $e, recreating...');
        _subWindowController = null;
        _subWindowId = null;
      }
    }

    try {
      final configPayload = jsonEncode(_buildStatePayload());

      final controller = await WindowController.create(
        WindowConfiguration(
          arguments: configPayload,
        ),
      );
      _subWindowController = controller;
      _subWindowId = controller.windowId;

      final settings = ref.read(settingsServiceProvider);
      final isDark = settings.themeMode == ThemeMode.dark ||
          (settings.themeMode == ThemeMode.system &&
              WidgetsBinding.instance.platformDispatcher.platformBrightness ==
                  Brightness.dark);
      if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
        try {
          await controller.setDarkMode(isDark);
        } catch (_) {}
        if (!Platform.isLinux && settings.isStandaloneQueueAlwaysOnTop) {
          try {
            await controller.setAlwaysOnTop(true);
          } catch (_) {}
        }
      }

      await controller.show();

      ref.read(isStandaloneQueueWindowOpenProvider.notifier).state = true;
      _startStateListening();
      _syncFullStateToSubWindow();
    } catch (e, stack) {
      AppLog.log('[StandaloneQueue] Failed to create standalone queue window: $e', stackTrace: stack);
      _subWindowController = null;
      _subWindowId = null;
      ref.read(isStandaloneQueueWindowOpenProvider.notifier).state = false;
    }
  }

  Future<void> closeQueueWindow() async {
    if (_subWindowId != null) {
      try {
        final subChannel = WindowMethodChannel(
          'vynody/standalone_queue_sub_$_subWindowId',
          mode: ChannelMode.unidirectional,
        );
        unawaited(subChannel.invokeMethod('close_window'));
      } catch (e) {
        AppLog.log('[StandaloneQueue] Error sending close_window IPC: $e');
      }
    }
    if (_subWindowController != null) {
      try {
        await _subWindowController!.hide();
      } catch (e) {
        AppLog.log('[StandaloneQueue] Error closing window: $e');
      }
    }
    _onSubWindowClosed();
  }

  void _onSubWindowHidden() {
    _stopStateListening();
    ref.read(isStandaloneQueueWindowOpenProvider.notifier).state = false;
  }

  void _onSubWindowClosed() {
    _stopStateListening();
    _subWindowController = null;
    _subWindowId = null;
    ref.read(isStandaloneQueueWindowOpenProvider.notifier).state = false;
  }

  void _startStateListening() {
    _stopStateListening();

    _queueSub = ref.listen<List<MusicFile>>(
      audioPlaybackQueueProvider,
      (prev, next) => _syncFullStateToSubWindow(),
    );

    _musicSub = ref.listen<MusicFile?>(
      audioCurrentMusicProvider,
      (prev, next) => _syncFullStateToSubWindow(),
    );

    _isPlayingSub = ref.listen<bool>(
      audioIsPlayingProvider,
      (prev, next) => _syncPlaybackStateOnly(),
    );

    _currentIndexSub = ref.listen<int>(
      audioCurrentIndexProvider,
      (prev, next) => _syncFullStateToSubWindow(),
    );

    _scannerSub = ref.listen<ScannerService>(
      scannerServiceProvider,
      (prev, next) => _debouncedSyncFullState(),
    );

    _playlistSub = ref.listen<PlaylistService>(
      playlistServiceProvider,
      (prev, next) => _debouncedSyncFullState(),
    );

    _settingsSub = ref.listen<SettingsService>(
      settingsServiceProvider,
      (prev, next) {
        final settings = next;
        final isDark = settings.themeMode == ThemeMode.dark ||
            (settings.themeMode == ThemeMode.system &&
                WidgetsBinding.instance.platformDispatcher.platformBrightness ==
                    Brightness.dark);
        if ((Platform.isWindows || Platform.isLinux || Platform.isMacOS) &&
            _subWindowController != null) {
          try {
            _subWindowController!.setDarkMode(isDark);
          } catch (_) {}
        }
        _syncFullStateToSubWindow();
      },
    );
  }

  void _debouncedSyncFullState() {
    _debounceSyncTimer?.cancel();
    _debounceSyncTimer = Timer(const Duration(milliseconds: 150), () {
      _syncFullStateToSubWindow();
    });
  }

  void _stopStateListening() {
    _debounceSyncTimer?.cancel();
    _debounceSyncTimer = null;
    _queueSub?.close();
    _queueSub = null;
    _musicSub?.close();
    _musicSub = null;
    _isPlayingSub?.close();
    _isPlayingSub = null;
    _currentIndexSub?.close();
    _currentIndexSub = null;
    _scannerSub?.close();
    _scannerSub = null;
    _playlistSub?.close();
    _playlistSub = null;
    _settingsSub?.close();
    _settingsSub = null;
  }

  void _syncFullStateToSubWindow() {
    if (_subWindowId == null) return;
    try {
      final payload = _buildStatePayload();
      final subChannel = WindowMethodChannel(
        'vynody/standalone_queue_sub_$_subWindowId',
        mode: ChannelMode.unidirectional,
      );
      subChannel.invokeMethod('sync_state', payload);
    } catch (e) {
      AppLog.log('[StandaloneQueue] Failed to sync state to sub window: $e');
    }
  }

  void _syncPlaybackStateOnly() {
    if (_subWindowId == null) return;
    try {
      final isPlaying = ref.read(audioIsPlayingProvider);
      final subChannel = WindowMethodChannel(
        'vynody/standalone_queue_sub_$_subWindowId',
        mode: ChannelMode.unidirectional,
      );
      subChannel.invokeMethod('sync_playback_state', {
        'isPlaying': isPlaying,
      });
    } catch (e) {
      AppLog.log('[StandaloneQueue] Failed to sync playback state: $e');
    }
  }

  Map<String, dynamic> _musicFileToJson(MusicFile file) {
    final scanner = ref.read(scannerServiceProvider);
    final meta = scanner.metadataMap[file.path];
    final thumbnailPath = (file.thumbnailPath != null && file.thumbnailPath!.isNotEmpty)
        ? file.thumbnailPath
        : meta?.thumbnailPath;
    final artworkPath = (file.artworkPath != null && file.artworkPath!.isNotEmpty)
        ? file.artworkPath
        : meta?.artworkPath;

    return {
      'path': file.path,
      'name': file.name,
      'title': file.title ?? meta?.title,
      'artist': file.artist ?? meta?.artist,
      'albumArtist': file.albumArtist ?? meta?.albumArtist,
      'album': file.album ?? meta?.album,
      'trackNumber': file.trackNumber ?? meta?.trackNumber,
      'durationMillis': file.durationMillis ?? meta?.duration,
      'thumbnailPath': thumbnailPath,
      'artworkPath': artworkPath,
      'mediaUri': file.mediaUri,
      'isMissing': file.isMissing,
    };
  }

  MusicFile _musicFileFromJson(Map<String, dynamic> json) {
    return MusicFile(
      path: json['path'] as String,
      name: json['name'] as String? ?? '',
      title: json['title'] as String?,
      artist: json['artist'] as String?,
      albumArtist: json['albumArtist'] as String?,
      album: json['album'] as String?,
      trackNumber: json['trackNumber'] as int?,
      durationMillis: json['durationMillis'] as int?,
      thumbnailPath: json['thumbnailPath'] as String?,
      artworkPath: json['artworkPath'] as String?,
      mediaUri: json['mediaUri'] as String?,
      isMissing: json['isMissing'] as bool? ?? false,
    );
  }

  void dispose() {
    _windowsChangedSub?.cancel();
    _windowsChangedSub = null;
    _windowHiddenSub?.cancel();
    _windowHiddenSub = null;
    _debounceSyncTimer?.cancel();
    _debounceSyncTimer = null;
    _stopStateListening();
    _mainChannel.setMethodCallHandler(null);
  }

  static bool isStandaloneQueueWindow(List<String> args) {
    if (args.length >= 3 && args.first == 'multi_window') {
      try {
        final json = jsonDecode(args[2]);
        if (json is Map && json['type'] == 'standalone_queue') {
          return true;
        }
      } catch (_) {}
    }
    return false;
  }
}
