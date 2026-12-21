import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/widgets/album_sections.dart';

MusicFile _song({
  required String path,
  required String title,
  String? album,
  String? artist,
  String? albumArtist,
  int? trackNumber,
  int? discNumber,
  int? discTotal,
  int? durationMillis,
}) {
  return MusicFile(
    path: path,
    name: '$title.mp3',
    title: title,
    album: album,
    artist: artist,
    albumArtist: albumArtist,
    trackNumber: trackNumber,
    discNumber: discNumber,
    discTotal: discTotal,
    durationMillis: durationMillis,
  );
}

void main() {
  test('buildAlbumSections sorts shuffled multi-disc songs by disc before track', () {
    final songs = [
      _song(
        path: '/music/CD2/01.flac',
        title: 'Disc 2 Track 1',
        album: 'Double Album',
        artist: 'Artist A',
        albumArtist: 'Artist A',
        trackNumber: 1,
        discNumber: 2,
        discTotal: 2,
      ),
      _song(
        path: '/music/CD1/02.flac',
        title: 'Disc 1 Track 2',
        album: 'Double Album',
        artist: 'Artist A',
        albumArtist: 'Artist A',
        trackNumber: 2,
        discNumber: 1,
        discTotal: 2,
      ),
      _song(
        path: '/music/CD2/02.flac',
        title: 'Disc 2 Track 2',
        album: 'Double Album',
        artist: 'Artist A',
        albumArtist: 'Artist A',
        trackNumber: 2,
        discNumber: 2,
        discTotal: 2,
      ),
      _song(
        path: '/music/CD1/01.flac',
        title: 'Disc 1 Track 1',
        album: 'Double Album',
        artist: 'Artist A',
        albumArtist: 'Artist A',
        trackNumber: 1,
        discNumber: 1,
        discTotal: 2,
      ),
    ];

    final sections = buildAlbumSections(songs, 'Unknown Album');

    expect(sections, hasLength(1));
    expect(
      sections.single.songs.map((s) => s.title),
      [
        'Disc 1 Track 1',
        'Disc 1 Track 2',
        'Disc 2 Track 1',
        'Disc 2 Track 2',
      ],
    );
  });

  test('filterAlbumSections keeps filtered songs ordered by disc and track', () {
    final sections = buildAlbumSections([
      _song(
        path: '/music/CD2/01.flac',
        title: 'Encore',
        album: 'Double Album',
        artist: 'Artist A',
        albumArtist: 'Artist A',
        trackNumber: 1,
        discNumber: 2,
        discTotal: 2,
      ),
      _song(
        path: '/music/CD1/01.flac',
        title: 'Encore Intro',
        album: 'Double Album',
        artist: 'Artist A',
        albumArtist: 'Artist A',
        trackNumber: 1,
        discNumber: 1,
        discTotal: 2,
      ),
    ], 'Unknown Album');

    final filtered = filterAlbumSections(sections, 'encore');

    expect(
      filtered.single.songs.map((s) => s.title),
      ['Encore Intro', 'Encore'],
    );
    expect(filtered.single.startIndex, 0);
  });

  testWidgets('AlbumSectionSliver renders localized disc headers and per-disc track numbers', (tester) async {
    // 每碟各一首且都不带 trackNumber：排序后两首都应回退到所在碟的碟内序号 1。
    final songs = [
      _song(
        path: '/music/CD2/01.flac',
        title: 'Encore One',
        album: 'Double Album',
        artist: 'Artist A',
        albumArtist: 'Artist A',
        discNumber: 2,
        discTotal: 2,
        durationMillis: 3000,
      ),
      _song(
        path: '/music/CD1/01.flac',
        title: 'First Song',
        album: 'Double Album',
        artist: 'Artist A',
        albumArtist: 'Artist A',
        discNumber: 1,
        discTotal: 2,
        durationMillis: 1000,
      ),
    ];
    final section = buildAlbumSections(songs, 'Unknown Album').single;

    await tester.pumpWidget(
      ProviderScope(
        child: MediaQuery(
          data: const MediaQueryData(size: Size(900, 800)),
          child: MaterialApp(
            locale: const Locale('zh'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: CustomScrollView(
                slivers: [
                  AlbumSectionSliver(
                    section: section,
                    currentMusicPath: null,
                    onSongTap: (_, _) {},
                    onSongLongPress: (_, _) {},
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('第 1 碟 / 共 2 碟'), findsOneWidget);
    expect(find.text('第 2 碟 / 共 2 碟'), findsOneWidget);

    // AlbumSongTile 不补零，两首缺 trackNumber 的曲目都应显示碟内序号 1。
    expect(find.text('1'), findsNWidgets(2));

    final disc1HeaderY = tester.getTopLeft(find.text('第 1 碟 / 共 2 碟')).dy;
    final disc1FirstY = tester.getTopLeft(find.text('First Song')).dy;
    final disc2HeaderY = tester.getTopLeft(find.text('第 2 碟 / 共 2 碟')).dy;
    final disc2FirstY = tester.getTopLeft(find.text('Encore One')).dy;
    expect(disc1HeaderY, lessThan(disc1FirstY));
    expect(disc1FirstY, lessThan(disc2HeaderY));
    expect(disc2HeaderY, lessThan(disc2FirstY));
  });
}
