import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/pages/remote/widgets/remote_library_albums_tab.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/remote/clients/jellyfin_client.dart';
import 'package:vynody/player/remote/remote_server_models.dart';

import '../../widgets/helpers/mobile_screenshot_harness.dart';

class _StubHttpClientAdapter implements HttpClientAdapter {
  final Future<ResponseBody> Function(RequestOptions options) handler;

  _StubHttpClientAdapter(this.handler);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) =>
      handler(options);

  @override
  void close({bool force = false}) {}
}

ResponseBody _jsonResponse(Object data, {int statusCode = 200}) {
  return ResponseBody.fromString(
    jsonEncode(data),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('JellyfinClient album genres', () {
    test('normalizeAlbumItem extracts Genres and GenreItems with dedup', () {
      final fromGenres = JellyfinClient.normalizeAlbumItem({
        'Id': 'alb-1',
        'Name': 'Album One',
        'AlbumArtist': 'Artist A',
        'ProductionYear': 2022,
        'ChildCount': 10,
        'Genres': ['Pop', 'pop', 'Rock', 'Electronic'],
      });
      expect(fromGenres['genre'], 'Pop');
      expect(fromGenres['genres'], ['Pop', 'Rock', 'Electronic']);

      final fromGenreItems = JellyfinClient.normalizeAlbumItem({
        'Id': 'alb-2',
        'Name': 'Album Two',
        'AlbumArtist': 'Artist B',
        'GenreItems': [
          {'Id': 'g1', 'Name': 'Jazz'},
          {'Id': 'g2', 'Name': 'Soul'},
        ],
      });
      expect(fromGenreItems['genre'], 'Jazz');
      expect(fromGenreItems['genres'], ['Jazz', 'Soul']);
    });

    test('getAlbumList requests Genres in Fields and normalizes genres', () async {
      final server = RemoteServer(
        id: 'test-jf-album-genres',
        name: 'Jellyfin',
        type: RemoteServerType.jellyfin,
        url: 'http://127.0.0.1:8097',
        username: 'alice',
        createdAt: DateTime(2026, 1, 1),
      );

      String? capturedFields;
      final dio = Dio();
      dio.httpClientAdapter = _StubHttpClientAdapter((options) async {
        final path = options.uri.path;
        if (path.endsWith('/Users/AuthenticateByName')) {
          return _jsonResponse({
            'AccessToken': 'tok-1',
            'User': {'Id': 'u-1'},
          });
        }
        if (path.endsWith('/Users/u-1/Items')) {
          capturedFields = options.queryParameters['Fields'] as String?;
          return _jsonResponse({
            'Items': [
              {
                'Id': 'alb-1',
                'Name': 'Test Album',
                'AlbumArtist': 'Test Artist',
                'ProductionYear': 2023,
                'ChildCount': 12,
                'Genres': ['Indie', 'Dream Pop'],
              },
            ],
          });
        }
        return _jsonResponse({});
      });

      final client = JellyfinClient(
        server: server,
        password: 'secret',
        customDio: dio,
      );
      final albums = await client.getAlbumList();

      expect(capturedFields, contains('Genres'));
      expect(albums, hasLength(1));
      expect(albums.first['genres'], ['Indie', 'Dream Pop']);
      expect(albums.first['genre'], 'Indie');
      expect(albums.first['year'], 2023);
      expect(albums.first['songCount'], 12);
    });
  });

  group('formatRemoteAlbumGenresText', () {
    test('formats string list, map list, and string fallback up to 3 items', () {
      expect(
        formatRemoteAlbumGenresText({
          'genres': ['Pop', 'Rock', 'Jazz', 'Classical'],
        }),
        'Pop / Rock / Jazz',
      );
      expect(
        formatRemoteAlbumGenresText({
          'genres': [
            {'name': 'Electronic'},
            {'Name': 'Ambient'},
          ],
        }),
        'Electronic / Ambient',
      );
      expect(
        formatRemoteAlbumGenresText({'genre': 'Folk'}),
        'Folk',
      );
      expect(formatRemoteAlbumGenresText({}), isNull);
    });
  });

  group('RemoteLibraryAlbumsView list mode layout', () {
    late TestSettingsService settingsService;
    final server = RemoteServer(
      id: 'remote-test',
      name: 'Navidrome',
      type: RemoteServerType.subsonic,
      url: 'http://127.0.0.1:4533',
      username: 'alice',
      createdAt: DateTime(2026, 1, 1),
    );
    final albums = [
      {
        'id': 'a1',
        'title': 'Midnight Echoes',
        'artist': 'The Echoes',
        'year': 2023,
        'songCount': 12,
        'genres': ['Indie', 'Dream Pop'],
      },
    ];

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      settingsService = TestSettingsService(prefs);
      settingsService.remoteAlbumZoomScale = 0.0; // list mode
    });

    Widget buildTestApp({required Size size}) {
      return ProviderScope(
        overrides: [
          settingsServiceProvider.overrideWith((ref) => settingsService),
        ],
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MediaQuery(
            data: MediaQueryData(size: size),
            child: Scaffold(
              body: RemoteLibraryAlbumsView(
                server: server,
                password: 'pw',
                albums: albums,
                isLoading: false,
                error: null,
                onRefresh: () async {},
                searchQuery: '',
                bottomOffset: 0,
                isSelectionMode: false,
                selectedAlbumIds: const {},
                lastAlbumAnchorIndex: null,
                onSetSelection: (_) {},
                onToggleSelection: (_) {},
                onUpdateAnchor: (_) {},
                onPlayAlbumDirectly: (_, _) {},
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('portrait list mode shows songCount, year, and genres',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestApp(size: const Size(390, 844)));
      await tester.pump();

      expect(find.text('Midnight Echoes'), findsOneWidget);
      expect(find.text('The Echoes'), findsOneWidget);
      expect(find.text('12 首歌曲 | 2023 | Indie / Dream Pop'), findsOneWidget);
    });

    testWidgets('landscape list mode splits genres, year, and songCount columns',
        (tester) async {
      tester.view.physicalSize = const Size(1000, 600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestApp(size: const Size(1000, 600)));
      await tester.pump();

      expect(find.text('Midnight Echoes'), findsOneWidget);
      expect(find.text('The Echoes'), findsOneWidget);
      expect(find.text('Indie / Dream Pop'), findsOneWidget);
      expect(find.text('2023'), findsOneWidget);
      expect(find.text('12 首歌曲'), findsOneWidget);

      // Verify the three metadata columns are laid out horizontally in distinct X positions.
      final genreCenter = tester.getCenter(find.text('Indie / Dream Pop'));
      final yearCenter = tester.getCenter(find.text('2023'));
      final countCenter = tester.getCenter(find.text('12 首歌曲'));
      expect(genreCenter.dx, lessThan(yearCenter.dx));
      expect(yearCenter.dx, lessThan(countCenter.dx));
    });
  });
}
