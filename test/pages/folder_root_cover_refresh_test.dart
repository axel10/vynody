import 'dart:typed_data';

import 'package:audio_core/audio_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/models/music_folder.dart';
import 'package:vynody/pages/folder_root_view.dart';
import 'package:vynody/player/audio/app_playback_mode.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/audio/audio_service.dart';
import 'package:vynody/player/audio/audio_snapshot.dart';
import 'package:vynody/player/pro/pro_license_service.dart';
import 'package:vynody/player/remote/remote_server_models.dart';
import 'package:vynody/player/remote/remote_server_riverpod.dart';
import 'package:vynody/player/scanner/scanner_service.dart';
import 'package:vynody/player/settings/settings_service.dart';
import 'package:vynody/widgets/folder_zoom_item.dart';

AudioSnapshot _createTestSnapshot() {
  return AudioSnapshot(
    isPlaying: false,
    isTransitioning: false,
    isLastActionNext: null,
    currentMusic: null,
    position: Duration.zero,
    duration: Duration.zero,
    volume: 1.0,
    isMuted: false,
    currentIndex: 0,
    isRandomMode: false,
    isShuffleRandomMode: false,
    playbackMode: AppPlaybackMode.queue,
    equalizerConfig: EqualizerConfig(
      enabled: false,
      bandCount: 10,
      preampDb: 0.0,
      bassBoostDb: 0.0,
      bassBoostFrequencyHz: 80.0,
      bassBoostQ: 1.0,
      bandGainsDb: Float32List(10),
    ),
    currentVisualizerOptions: const VisualizerOptimizationOptions(
      frequencyGroups: 100,
    ),
    historyCursor: null,
    deckCursor: null,
    isVisualizerEnabled: false,
    dynamicStartColor: null,
    dynamicEndColor: null,
    isLyricsActive: false,
    sleepTimerRemaining: null,
    sleepTimerDuration: null,
    playbackSpeed: 1.0,
  );
}

class _FakeAudioService extends AudioService {
  @override
  AudioSnapshot build() => _createTestSnapshot();

  @override
  Uint8List? getCachedArtwork(String? path) => null;
}

class _EmptyRemoteServersNotifier extends RemoteServersNotifier {
  @override
  Future<List<RemoteServer>> build() async => const [];
}

class _CoverRefreshStubScannerService extends ScannerService {
  _CoverRefreshStubScannerService(this._roots) : super(autoInitialize: false);

  final List<MusicFolder> _roots;
  int _coverRev = 0;
  MusicFile? _repSong;

  @override
  List<MusicFolder> get rootFolders => _roots;

  @override
  int get structureRevision => 1;

  @override
  int get folderCoverRevision => _coverRev;

  @override
  int getSongCountForFolder(MusicFolder folder) => 10;

  @override
  int getSongDurationForFolder(MusicFolder folder) => 60000;

  @override
  MusicFile? getRepresentativeSongForFolder(MusicFolder folder) => _repSong;

  void completeBackgroundCoverComputation(MusicFile song) {
    _repSong = song;
    _coverRev++;
    notifyListeners();
  }
}

void main() {
  late SettingsService settingsService;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    settingsService = SettingsService(prefs);
  });

  testWidgets(
    'FolderRootView rebuilds with folder cover when folderCoverRevision increments',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final rootFolder = MusicFolder(
        path: r'D:\lib',
        name: 'lib',
        subFolders: [
          MusicFolder(
            path: r'D:\lib\album',
            name: 'album',
            files: const [
              MusicFile(path: r'D:\lib\album\01.mp3', name: '01.mp3'),
            ],
          ),
        ],
      );
      final scanner = _CoverRefreshStubScannerService(
        List<MusicFolder>.unmodifiable([rootFolder]),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            isProUnlockedProvider.overrideWithValue(true),
            settingsServiceProvider.overrideWith((ref) => settingsService),
            scannerServiceProvider.overrideWith((ref) => scanner),
            audioServiceProvider.overrideWith((ref) => _FakeAudioService()),
            audioCurrentMusicProvider.overrideWith((ref) => null),
            audioIsPlayingProvider.overrideWith((ref) => false),
            remoteServersProvider.overrideWith(_EmptyRemoteServersNotifier.new),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: FolderRootView(
                onOpenPlayback: () async {},
                isSelectionMode: false,
                selectedRootPaths: const {},
                isCloudServerSelectionMode: false,
                selectedServerIds: const {},
                onToggleServerSelection: (_) {},
                onExitCloudServerSelection: () {},
                onSelectAllCloudServers: (_) {},
                onPickFolder: () {},
                onToggleRootSelection: (_) {},
                onToggleRootSelectionMode: () {},
                onDeleteSelectedRootFolders: () async {},
                onNavigateTo: (_) {},
                onShowFolderBottomSheet: (_, {required isRoot}) {},
                onShowFolderContextMenu: (_, _, {required isRoot}) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final initialItem = tester.widget<FolderZoomItem>(
        find.byType(FolderZoomItem),
      );
      expect(initialItem.representativeSong, isNull);

      const resolvedSong = MusicFile(
        path: r'D:\lib\album\01.mp3',
        name: '01.mp3',
        hasArtwork: true,
      );
      scanner.completeBackgroundCoverComputation(resolvedSong);
      await tester.pumpAndSettle();

      final updatedItem = tester.widget<FolderZoomItem>(
        find.byType(FolderZoomItem),
      );
      expect(updatedItem.representativeSong, equals(resolvedSong));
    },
  );
}
