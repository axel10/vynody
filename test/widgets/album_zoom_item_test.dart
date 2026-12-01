import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/models/album_summary.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/settings/settings_service.dart';
import 'package:vynody/widgets/album_zoom_item.dart';
import 'package:vynody/widgets/folder_layout_utils.dart';

void main() {
  late SharedPreferences prefs;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  group('LibraryZoomScope album & insightAlbum', () {
    test('album scope allows all 7 tiers and insightAlbum persists independently',
        () async {
      await prefs.clear();
      final settings = SettingsService(prefs);

      expect(
        LibraryZoomScope.album.allowedZoomTiers.length,
        kFolderZoomTierValues.length,
      );
      expect(
        LibraryZoomScope.insightAlbum.allowedZoomTiers.length,
        kFolderZoomTierValues.length,
      );

      settings.setZoomScale(LibraryZoomScope.album, kFolderZoomTierStandardList);
      settings.setZoomScale(
        LibraryZoomScope.insightAlbum,
        kFolderZoomTierCompactList,
      );
      settings.setZoomScale(LibraryZoomScope.song, kFolderZoomTierLargeGrid);

      expect(
        settings.zoomScaleFor(LibraryZoomScope.album),
        kFolderZoomTierStandardList,
      );
      expect(
        settings.zoomScaleFor(LibraryZoomScope.insightAlbum),
        kFolderZoomTierCompactList,
      );
      expect(
        settings.zoomScaleFor(LibraryZoomScope.song),
        kFolderZoomTierLargeGrid,
      );

      // Verify persistence across SettingsService re-instantiation.
      final reloaded = SettingsService(prefs);
      expect(reloaded.albumZoomScale, kFolderZoomTierStandardList);
      expect(reloaded.insightAlbumZoomScale, kFolderZoomTierCompactList);
    });
  });

  group('AlbumZoomItem layout', () {
    const songs = [
      MusicFile(
        name: 'track1.flac',
        path: '/music/album/track1.flac',
        title: 'Track 1',
        artist: 'Shania Twain',
        album: 'Come On Over',
        year: 1997,
        genres: ['Country', 'Pop'],
      ),
      MusicFile(
        name: 'track2.flac',
        path: '/music/album/track2.flac',
        title: 'Track 2',
        artist: 'Shania Twain',
        album: 'Come On Over',
        year: 1998,
        genres: ['Country'],
      ),
    ];

    final album = AlbumSummary(
      id: 'come on over::shania twain',
      title: 'Come On Over',
      artist: 'Shania Twain',
      songs: songs,
      representativeSong: songs.first,
      totalDurationMillis: 420000,
      genres: const ['Country', 'Pop'],
      minYear: 1997,
      maxYear: 1998,
    );

    Widget wrapItem({
      required FolderZoomLayoutMetrics metrics,
      required double width,
      required double height,
    }) {
      return ProviderScope(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('zh'),
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: width,
                height: height,
                child: AlbumZoomItem(
                  album: album,
                  metrics: metrics,
                  enableHero: false,
                  customCover: const ColoredBox(color: Colors.grey),
                ),
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('portrait list shows title, artist, and combined stats line',
        (tester) async {
      final metrics = FolderZoomLayoutMetrics(
        targetZoomScale: kFolderZoomTierStandardList,
        animatedZoomScale: kFolderZoomTierStandardList,
        gridMorph: 0.0,
        compactMorph: 0.0,
        animatedGridCols: 1.0,
        animatedGridTextHeight: 0.0,
        animatedListExtent: getFolderListTileExtent(kFolderZoomTierStandardList),
        targetCardWidth: 360.0,
        isPortrait: true,
      );

      await tester.pumpWidget(
        wrapItem(
          metrics: metrics,
          width: 360.0,
          height: getFolderListTileExtent(kFolderZoomTierStandardList),
        ),
      );

      expect(find.text('Come On Over'), findsOneWidget);
      expect(find.text('Shania Twain'), findsOneWidget);
      expect(find.text('2 首歌曲 | 1997 - 1998 | Country / Pop'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('landscape list shows multi-column album metadata',
        (tester) async {
      final metrics = FolderZoomLayoutMetrics(
        targetZoomScale: kFolderZoomTierStandardList,
        animatedZoomScale: kFolderZoomTierStandardList,
        gridMorph: 0.0,
        compactMorph: 0.0,
        animatedGridCols: 1.0,
        animatedGridTextHeight: 0.0,
        animatedListExtent: getFolderListTileExtent(kFolderZoomTierStandardList),
        targetCardWidth: 800.0,
        isPortrait: false,
      );

      await tester.pumpWidget(
        wrapItem(
          metrics: metrics,
          width: 800.0,
          height: getFolderListTileExtent(kFolderZoomTierStandardList),
        ),
      );

      expect(find.text('Come On Over'), findsOneWidget);
      expect(find.text('Shania Twain'), findsOneWidget);
      expect(find.text('Country / Pop'), findsOneWidget);
      expect(find.text('1997 - 1998'), findsOneWidget);
      expect(find.text('2 首歌曲'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders without overflow across all zoom tiers',
        (tester) async {
      for (final scale in kFolderZoomTierValues) {
        final isGrid = isFolderZoomGrid(scale);
        final metrics = FolderZoomLayoutMetrics(
          targetZoomScale: scale,
          animatedZoomScale: scale,
          gridMorph: isGrid ? 1.0 : 0.0,
          compactMorph: isFolderZoomCompactList(scale) ? 1.0 : 0.0,
          animatedGridCols: 3.0,
          animatedGridTextHeight: 58.0,
          animatedListExtent: getFolderListTileExtent(scale),
          targetCardWidth: 150.0,
          isPortrait: true,
        );

        await tester.pumpWidget(
          wrapItem(
            metrics: metrics,
            width: isGrid ? 150.0 : 360.0,
            height: isGrid ? 210.0 : getFolderListTileExtent(scale),
          ),
        );

        expect(find.text('Come On Over'), findsOneWidget);
        expect(find.text('Shania Twain'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });
  });
}
