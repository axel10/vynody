import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/audio/audio_service.dart';
import 'package:vynody/player/library/library_overview_providers.dart';
import 'package:vynody/player/settings/settings_service.dart';
import 'package:vynody/utils/app_icons.dart';
import 'package:vynody/widgets/library_insight_list.dart';
import 'package:vynody/widgets/library_selection_scope.dart';
import 'package:vynody/widgets/section_type_toggle.dart';

class _FakeAudioService implements AudioService {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  const albums = <TimeMachineAlbumEntry>[
    TimeMachineAlbumEntry(
      album: 'Kind of Blue',
      artist: 'Miles Davis',
      songs: [],
      totalPlayCount: 5,
    ),
    TimeMachineAlbumEntry(
      album: 'In Rainbows',
      artist: 'Radiohead',
      songs: [],
      totalPlayCount: 3,
    ),
  ];

  late SharedPreferences prefs;
  late SettingsService settingsService;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    settingsService = SettingsService(prefs);
  });

  Widget wrap(Widget child) {
    return ProviderScope(
      overrides: [
        settingsServiceProvider.overrideWith((ref) => settingsService),
        audioServiceProvider.overrideWith((ref) => _FakeAudioService()),
        audioCurrentMusicProvider.overrideWithValue(null),
        audioIsPlayingProvider.overrideWithValue(false),
      ],
      child: MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: child),
      ),
    );
  }

  testWidgets('专辑模式下 songs 为空且无 override 时播放按钮置灰', (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      wrap(
        const LibraryInsightList(
          type: SectionItemType.albums,
          title: '最近播放',
          emptyText: '暂无',
          selectionScope: LibrarySelectionScope.recentlyPlayed,
          songs: [],
          albums: albums,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final playButton = tester.widget<IconButton>(
      find.widgetWithIcon(
        IconButton,
        AppIcons.pick(AppIcons.play, Icons.play_arrow_rounded),
      ),
    );
    final shuffleButton = tester.widget<IconButton>(
      find.widgetWithIcon(
        IconButton,
        AppIcons.pick(AppIcons.shuffle, Icons.shuffle_rounded),
      ),
    );

    expect(playButton.onPressed, isNull);
    expect(shuffleButton.onPressed, isNull);
  });

  testWidgets('专辑模式下传入 override 后播放按钮可点并透传筛选后的可见专辑', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    List<TimeMachineAlbumEntry>? playedAlbums;
    List<TimeMachineAlbumEntry>? shuffledAlbums;

    await tester.pumpWidget(
      wrap(
        LibraryInsightList(
          type: SectionItemType.albums,
          title: '最近播放',
          emptyText: '暂无',
          selectionScope: LibrarySelectionScope.recentlyPlayed,
          songs: const [],
          albums: albums,
          onPlayAllOverride: (_, visibleAlbums) {
            playedAlbums = visibleAlbums;
          },
          onShufflePlayOverride: (_, visibleAlbums) {
            shuffledAlbums = visibleAlbums;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Radiohead');
    await tester.pumpAndSettle();

    await tester.tap(
      find.widgetWithIcon(
        IconButton,
        AppIcons.pick(AppIcons.play, Icons.play_arrow_rounded),
      ),
    );
    await tester.pump();
    expect(playedAlbums?.map((e) => e.album).toList(), ['In Rainbows']);

    await tester.tap(
      find.widgetWithIcon(
        IconButton,
        AppIcons.pick(AppIcons.shuffle, Icons.shuffle_rounded),
      ),
    );
    await tester.pump();
    expect(shuffledAlbums?.map((e) => e.album).toList(), ['In Rainbows']);
  });
}
