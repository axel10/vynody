import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/pages/remote/remote_library_dashboard_view.dart';
import 'package:vynody/pages/remote/widgets/remote_library_artists_tab.dart';
import 'package:vynody/player/remote/remote_server_models.dart';

void main() {
  final server = RemoteServer(
    id: 'stats-srv-1',
    name: 'Stats Test Server',
    type: RemoteServerType.jellyfin,
    url: 'http://127.0.0.1:8096',
    username: 'admin',
    createdAt: DateTime(2026, 1, 1),
  );

  testWidgets(
      'RemoteLibraryDashboardView hides badges when counts are 0 or null',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: RemoteLibraryDashboardView(
          server: server,
          password: '123',
          albumCount: 0,
          artistCount: 0,
          songCount: 0,
          playlistCount: 0,
          genreCount: null,
          recentAlbums: const [],
          onNavigateToTab: (_) {},
          onOpenAlbum: (_, _) {},
          onRefresh: () async {},
          onDisconnect: () {},
        ),
      ),
    );

    expect(find.text('0'), findsNothing);
    expect(find.text('专辑'), findsOneWidget);
    expect(find.text('艺术家'), findsOneWidget);
    expect(find.text('流派'), findsOneWidget);
    expect(find.text('歌曲'), findsOneWidget);
    expect(find.text('歌单'), findsOneWidget);
  });

  testWidgets(
      'RemoteLibraryDashboardView displays playlist songCount and quick-access counts',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: RemoteLibraryDashboardView(
          server: server,
          password: '123',
          albumCount: 76,
          artistCount: 18,
          songCount: 1453,
          playlistCount: 2,
          genreCount: 9,
          recentAlbums: const [],
          playlists: const [
            {'id': 'pl-1', 'name': '2026-11-25', 'songCount': 6},
          ],
          onNavigateToTab: (_) {},
          onOpenAlbum: (_, _) {},
          onRefresh: () async {},
          onDisconnect: () {},
        ),
      ),
    );

    expect(find.text('76'), findsOneWidget);
    expect(find.text('18'), findsOneWidget);
    expect(find.text('1453'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('9'), findsOneWidget);
    expect(find.text('2026-11-25'), findsOneWidget);
    expect(find.text('6 歌曲'), findsOneWidget);
  });

  testWidgets('buildRemoteArtistSubtitle formats Jellyfin/Emby vs Subsonic counts',
      (tester) async {
    late AppLocalizations l10n;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            l10n = AppLocalizations.of(context)!;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    // Jellyfin / Emby: albumCount + songCount
    expect(
      buildRemoteArtistSubtitle(l10n, {'albumCount': 3, 'songCount': 24}),
      '3 张专辑 · 24 首歌曲',
    );

    // Subsonic / Navidrome: albumCount only
    expect(
      buildRemoteArtistSubtitle(l10n, {'albumCount': 2}),
      '2 张专辑',
    );

    // Missing or zero counts
    expect(
      buildRemoteArtistSubtitle(l10n, {'albumCount': 0, 'songCount': 0}),
      isNull,
    );
  });
}
