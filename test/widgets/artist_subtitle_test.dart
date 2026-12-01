import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/models/artist_summary.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/pages/remote/widgets/remote_library_artists_tab.dart';
import 'package:vynody/widgets/artist_zoom_item.dart';

void main() {
  testWidgets('buildLocalArtistSubtitle includes albumCount and songCount', (tester) async {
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

    const songs = [
      MusicFile(
        path: '/music/1.mp3',
        name: '1.mp3',
        title: 'Track 1',
        artist: 'Artist A',
        album: 'Album One',
      ),
      MusicFile(
        path: '/music/2.mp3',
        name: '2.mp3',
        title: 'Track 2',
        artist: 'Artist A',
        album: 'Album Two',
      ),
      MusicFile(
        path: '/music/3.mp3',
        name: '3.mp3',
        title: 'Track 3',
        artist: 'Artist A',
        album: 'Album Two',
      ),
    ];

    final artist = ArtistSummary(
      queryKey: 'artist a',
      name: 'Artist A',
      canonicalName: 'Canonical A',
      country: 'JP',
      songs: songs,
      representativeSong: songs.first,
      songCount: songs.length,
    );

    expect(
      buildLocalArtistSubtitle(l10n, artist),
      '2 张专辑 · 3 首歌曲 · Canonical A · JP',
    );
  });

  testWidgets('buildRemoteArtistSubtitle adapts to available counts', (tester) async {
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

    // Jellyfin / Emby: both albumCount and songCount
    expect(
      buildRemoteArtistSubtitle(l10n, {'albumCount': 4, 'songCount': 32}),
      '4 张专辑 · 32 首歌曲',
    );

    // Subsonic / Navidrome: only albumCount
    expect(
      buildRemoteArtistSubtitle(l10n, {'albumCount': 4}),
      '4 张专辑',
    );

    // Zero / missing counts: returns null
    expect(
      buildRemoteArtistSubtitle(l10n, {'albumCount': 0, 'songCount': 0}),
      isNull,
    );
  });
}
