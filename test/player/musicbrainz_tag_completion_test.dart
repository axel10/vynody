import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/dialogs/song_tag_completion_riverpod.dart';
import 'package:vynody/player/metadata/acoustid_service.dart';
import 'package:vynody/player/metadata/metadata_database.dart';
import 'package:vynody/player/metadata/musicbrainz_tag_completion_service.dart';
import 'package:vynody/utils/network_client.dart';

class _MockNetworkClient implements NetworkClient {
  _MockNetworkClient(this._handler);

  final FutureOr<Response<dynamic>> Function(
    String path,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  )
  _handler;

  @override
  Future<Response<T>> get<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    void Function(int, int)? onReceiveProgress,
  }) async {
    final res = await _handler(path, queryParameters, cancelToken);
    return Response<T>(
      requestOptions: res.requestOptions,
      data: res.data as T?,
      statusCode: res.statusCode,
      headers: res.headers,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  @override
  Dio get dio => throw UnimplementedError();
}

class _FakeMetadataDatabase extends Fake implements MetadataDatabase {}

class _FakeAcoustIDService extends Fake implements AcoustIDService {
  _FakeAcoustIDService({this.onDownloadCover});

  final Future<Uint8List?> Function(
    List<String?> candidateUrls,
    CancelToken? cancelToken,
  )?
  onDownloadCover;

  @override
  Future<Uint8List?> downloadCoverBytes({
    required List<String?> candidateUrls,
    CancelToken? cancelToken,
  }) {
    final handler = onDownloadCover;
    if (handler != null) {
      return handler(candidateUrls, cancelToken);
    }
    throw UnimplementedError();
  }
}

MusicBrainzReleaseMatch _sampleRelease() => const MusicBrainzReleaseMatch(
  id: 'release-1',
  title: 'Sample Album',
  country: 'US',
  dateLabel: '2024',
  trackCount: 10,
  releaseGroupId: 'rg-1',
  raw: {},
);

MusicBrainzTrackMatch _sampleMatch(MusicBrainzReleaseMatch release) =>
    MusicBrainzTrackMatch(
      recordingId: 'rec-1',
      title: 'Sample Song',
      artist: 'Sample Artist',
      album: release.title,
      releaseId: release.id,
      releaseGroupId: release.releaseGroupId,
      releaseDate: release.dateLabel,
      country: release.country,
      durationMillis: 180000,
      trackNumber: 1,
      score: 100,
      disambiguation: null,
      releases: [release],
      raw: const {},
      resolvedCover: null,
    );

AcoustIDResult _sampleAcoustIDResult() => const AcoustIDResult(
  id: 'acoustid-1',
  score: 0.95,
  recordings: [
    AcoustIDRecording(
      id: 'rec-a1',
      title: 'AcoustID Song',
      artist: 'AcoustID Artist',
      durationMillis: 180000,
      releaseGroups: [],
      raw: {},
    ),
  ],
  raw: {},
);

void main() {
  setUp(() {
    MusicBrainzTagCompletionService.resetCacheForTest();
  });

  group('MusicBrainzTagCompletionService', () {
    test('skips network call and returns empty list when all terms are disabled or unknown', () async {
      var called = false;
      final service = MusicBrainzTagCompletionService(
        client: _MockNetworkClient((path, query, _) {
          called = true;
          return Response(requestOptions: RequestOptions(path: path), data: {});
        }),
      );

      final res1 = await service.searchMatches(
        songPath: '/music/test.mp3',
        title: 'Unknown',
        artist: 'Unknown Artist',
        album: 'Unknown Album',
        durationMillis: 0,
      );
      expect(res1, isEmpty);

      final res2 = await service.searchMatches(
        songPath: '/music/test.mp3',
        title: 'Real Title',
        artist: 'Real Artist',
        album: 'Real Album',
        durationMillis: 180000,
        enableTitleQuery: false,
        enableArtistQuery: false,
        enableAlbumQuery: false,
        enableDurationQuery: false,
      );
      expect(res2, isEmpty);
      expect(called, isFalse);
    });

    test('escapes Lucene special characters and constructs clamped duration range', () async {
      String? capturedQuery;
      final service = MusicBrainzTagCompletionService(
        client: _MockNetworkClient((path, query, _) {
          capturedQuery = query?['query'] as String?;
          return Response(
            requestOptions: RequestOptions(path: path),
            statusCode: 200,
            data: {'count': 0, 'recordings': []},
          );
        }),
      );

      await service.searchMatches(
        songPath: '/music/test.mp3',
        title: 'A+B (Live) [2024]: Remix?',
        artist: 'AC/DC & Friends!',
        album: 'Unknown Album',
        durationMillis: 2000,
      );

      expect(capturedQuery, isNotNull);
      expect(
        capturedQuery,
        contains(r'recording:"A\+B \(Live\) \[2024\]\: Remix\?"'),
      );
      expect(capturedQuery, contains(r'artistname:"AC\/DC \& Friends\!"'));
      expect(capturedQuery, isNot(contains('release:')));
      // 2000 - 5000 clamps at 0; 2000 + 5000 = 7000
      expect(capturedQuery, contains('dur:[0 TO 7000]'));
    });

    test('sorts searchMatches by releases count -> score -> duration diff -> title', () async {
      final service = MusicBrainzTagCompletionService(
        client: _MockNetworkClient((path, query, _) {
          return Response(
            requestOptions: RequestOptions(path: path),
            statusCode: 200,
            data: {
              'count': 5,
              'recordings': [
                {
                  'id': 'rec-1-rel-low-score',
                  'title': 'Song Beta',
                  'score': 90,
                  'length': 200000,
                  'artist-credit': [
                    {'artist': {'name': 'Artist'}}
                  ],
                  'releases': [
                    {'id': 'r1', 'title': 'Single Release'}
                  ],
                },
                {
                  'id': 'rec-2-rel',
                  'title': 'Song Multi Release',
                  'score': 70,
                  'length': 250000,
                  'artist-credit': [
                    {'artist': {'name': 'Artist'}}
                  ],
                  'releases': [
                    {'id': 'r2a', 'title': 'Rel A'},
                    {'id': 'r2b', 'title': 'Rel B'},
                  ],
                },
                {
                  'id': 'rec-1-rel-far-dur',
                  'title': 'Song Far Dur',
                  'score': 95,
                  'length': 220000,
                  'artist-credit': [
                    {'artist': {'name': 'Artist'}}
                  ],
                  'releases': [
                    {'id': 'r3', 'title': 'Rel C'}
                  ],
                },
                {
                  'id': 'rec-1-rel-close-dur',
                  'title': 'Song Close Dur',
                  'score': 95,
                  'length': 201000,
                  'artist-credit': [
                    {'artist': {'name': 'Artist'}}
                  ],
                  'releases': [
                    {'id': 'r4', 'title': 'Rel D'}
                  ],
                },
              ],
            },
          );
        }),
      );

      final matches = await service.searchMatches(
        songPath: '/music/test.mp3',
        title: 'Song',
        artist: 'Artist',
        album: null,
        durationMillis: 200000,
      );

      expect(
        matches.map((m) => m.recordingId).toList(),
        [
          'rec-2-rel', // most releases (2)
          'rec-1-rel-close-dur', // 1 release, score 95, closest duration (1s diff)
          'rec-1-rel-far-dur', // 1 release, score 95, 20s diff
          'rec-1-rel-low-score', // 1 release, score 90
        ],
      );
    });

    test('MusicBrainzTrackMatch.releaseGroups merges same-title releases case-insensitively', () {
      final match = MusicBrainzTrackMatch.fromJson({
        'id': 'rec-1',
        'title': 'Track',
        'score': 100,
        'artist-credit': [
          {'artist': {'name': 'A'}, 'joinphrase': ' & '},
          {'artist': {'name': 'B'}, 'joinphrase': ''},
        ],
        'releases': [
          {'id': 'r1', 'title': 'Greatest Hits', 'country': 'US'},
          {'id': 'r2', 'title': 'Single EP', 'country': 'JP'},
          {'id': 'r3', 'title': '  greatest hits ', 'country': 'UK'},
        ],
      });

      expect(match.artist, 'A & B');
      final groups = match.releaseGroups;
      expect(groups, hasLength(2));
      expect(groups[0].title, 'Greatest Hits');
      expect(groups[0].releases.map((r) => r.id), ['r1', 'r3']);
      expect(groups[1].title, 'Single EP');
      expect(groups[1].releases.map((r) => r.id), ['r2']);
    });
    test('retries on HTTP 503 using Retry-After header and succeeds', () async {
      var attempts = 0;
      final recordedDelays = <Duration>[];
      final service = MusicBrainzTagCompletionService(
        client: _MockNetworkClient((path, query, _) {
          attempts++;
          if (attempts < 3) {
            final req = RequestOptions(path: path);
            throw DioException.badResponse(
              statusCode: 503,
              requestOptions: req,
              response: Response(
                requestOptions: req,
                statusCode: 503,
                headers: Headers.fromMap({
                  'retry-after': [attempts == 1 ? '2' : 'invalid'],
                }),
              ),
            );
          }
          return Response(
            requestOptions: RequestOptions(path: path),
            statusCode: 200,
            data: {
              'count': 1,
              'recordings': [
                {'id': 'ok-after-retry', 'title': 'Grenade', 'score': 100},
              ],
            },
          );
        }),
        sleep: (duration) async {
          recordedDelays.add(duration);
        },
      );

      final matches = await service.searchMatches(
        songPath: '/music/test.flac',
        title: 'Grenade',
        artist: 'Bruno Mars',
        album: null,
        durationMillis: null,
      );

      expect(attempts, 3);
      expect(recordedDelays, [
        const Duration(seconds: 2),
        const Duration(milliseconds: 3000),
      ]);
      expect(matches.single.recordingId, 'ok-after-retry');
    });

    test('retries on HTTP 429 up to max attempts and then rethrows', () async {
      var attempts = 0;
      final service = MusicBrainzTagCompletionService(
        client: _MockNetworkClient((path, query, _) {
          attempts++;
          final req = RequestOptions(path: path);
          throw DioException.badResponse(
            statusCode: 429,
            requestOptions: req,
            response: Response(requestOptions: req, statusCode: 429),
          );
        }),
        sleep: (_) async {},
      );

      await expectLater(
        service.searchMatches(
          songPath: '/music/test.flac',
          title: 'TooMany',
          artist: null,
          album: null,
          durationMillis: null,
        ),
        throwsA(isA<DioException>()),
      );
      expect(attempts, 4);
    });

    test('does not retry on non-retryable HTTP 404', () async {
      var attempts = 0;
      final service = MusicBrainzTagCompletionService(
        client: _MockNetworkClient((path, query, _) {
          attempts++;
          final req = RequestOptions(path: path);
          throw DioException.badResponse(
            statusCode: 404,
            requestOptions: req,
            response: Response(requestOptions: req, statusCode: 404),
          );
        }),
        sleep: (_) async {},
      );

      await expectLater(
        service.searchMatches(
          songPath: '/music/test.flac',
          title: 'Missing',
          artist: null,
          album: null,
          durationMillis: null,
        ),
        throwsA(isA<DioException>()),
      );
      expect(attempts, 1);
    });

    test('stops retrying when CancelToken is cancelled during backoff', () async {
      var attempts = 0;
      final cancelToken = CancelToken();
      final sleepStarted = Completer<void>();

      final service = MusicBrainzTagCompletionService(
        client: _MockNetworkClient((path, query, _) {
          attempts++;
          final req = RequestOptions(path: path);
          throw DioException.badResponse(
            statusCode: 503,
            requestOptions: req,
            response: Response(requestOptions: req, statusCode: 503),
          );
        }),
        sleep: (_) {
          sleepStarted.complete();
          return Completer<void>().future;
        },
      );

      final future = service.searchMatches(
        songPath: '/music/test.flac',
        title: 'Cancelled',
        artist: null,
        album: null,
        durationMillis: null,
        cancelToken: cancelToken,
      );

      await sleepStarted.future;
      cancelToken.cancel('user switched query');

      await expectLater(
        future,
        throwsA(
          isA<DioException>().having(
            (e) => e.type,
            'type',
            DioExceptionType.cancel,
          ),
        ),
      );
      expect(attempts, 1);
    });
  });

  group('SongTagCompletionController', () {
    test('discards stale MusicBrainz query responses when a newer request starts', () async {
      final firstCompleter = Completer<Response<dynamic>>();
      final secondCompleter = Completer<Response<dynamic>>();
      final firstStarted = Completer<void>();
      final capturedTokens = <CancelToken?>[];
      var callCount = 0;

      final service = MusicBrainzTagCompletionService(
        client: _MockNetworkClient((path, query, cancelToken) {
          callCount++;
          capturedTokens.add(cancelToken);
          if (callCount == 1) {
            firstStarted.complete();
            return firstCompleter.future;
          }
          return secondCompleter.future;
        }),
      );

      final controller = SongTagCompletionController(
        songPath: '/music/test.mp3',
        acoustidService: _FakeAcoustIDService(),
        service: service,
      );

      final firstFuture = controller.loadMusicBrainzMatches(
        title: 'Old Query',
        artist: null,
        album: null,
        durationMillis: null,
        enableTitleQuery: true,
        enableArtistQuery: false,
        enableAlbumQuery: false,
        enableDurationQuery: false,
      );

      // Ensure the first request has entered the client before superseding it.
      await firstStarted.future;

      final secondFuture = controller.loadMusicBrainzMatches(
        title: 'New Query',
        artist: null,
        album: null,
        durationMillis: null,
        enableTitleQuery: true,
        enableArtistQuery: false,
        enableAlbumQuery: false,
        enableDurationQuery: false,
      );

      // Complete newer query first with "New Result".
      secondCompleter.complete(
        Response(
          requestOptions: RequestOptions(path: ''),
          statusCode: 200,
          data: {
            'recordings': [
              {'id': 'new-id', 'title': 'New Result', 'score': 100},
            ],
          },
        ),
      );
      await secondFuture;

      expect(controller.isMusicBrainzLoading, isFalse);
      expect(controller.musicBrainzMatches.single.recordingId, 'new-id');

      // Now complete stale first query with "Old Result" — must be ignored.
      firstCompleter.complete(
        Response(
          requestOptions: RequestOptions(path: ''),
          statusCode: 200,
          data: {
            'recordings': [
              {'id': 'old-id', 'title': 'Old Result', 'score': 100},
            ],
          },
        ),
      );
      await firstFuture;

      expect(controller.musicBrainzMatches.single.recordingId, 'new-id');
      expect(capturedTokens, hasLength(2));
      expect(capturedTokens[0]?.isCancelled, isTrue);
      expect(capturedTokens[1]?.isCancelled, isFalse);
      controller.dispose();
    });

    test('sets musicBrainzErrorMessage and clears loading on search error', () async {
      final service = MusicBrainzTagCompletionService(
        client: _MockNetworkClient((path, query, _) {
          throw DioException(requestOptions: RequestOptions(path: path));
        }),
      );

      final controller = SongTagCompletionController(
        songPath: '/music/test.mp3',
        acoustidService: _FakeAcoustIDService(),
        service: service,
      );

      await controller.loadMusicBrainzMatches(
        title: 'Failing Query',
        artist: null,
        album: null,
        durationMillis: null,
        enableTitleQuery: true,
        enableArtistQuery: false,
        enableAlbumQuery: false,
        enableDurationQuery: false,
      );

      expect(controller.isMusicBrainzLoading, isFalse);
      expect(controller.musicBrainzErrorMessage, isNotNull);
      expect(controller.musicBrainzErrorMessage, isNotEmpty);
      controller.dispose();
    });

    test('applySelection cancels in-flight cover download without falling back', () async {
      final requestedUrls = <String>[];
      final started = Completer<void>();
      final cancelToken = CancelToken();

      final service = MusicBrainzTagCompletionService(
        client: _MockNetworkClient((path, query, token) {
          requestedUrls.add(path);
          if (!started.isCompleted) started.complete();
          final completer = Completer<Response<dynamic>>();
          token?.whenCancel.then((err) {
            if (!completer.isCompleted) {
              completer.completeError(err);
            }
          });
          return completer.future;
        }),
      );

      final release = _sampleRelease();
      final future = service.applySelection(
        songPath: '/music/test.mp3',
        match: _sampleMatch(release),
        selectedRelease: release,
        cancelToken: cancelToken,
      );

      await started.future;
      cancelToken.cancel('dismissed');

      await expectLater(
        future,
        throwsA(
          isA<DioException>().having(
            (e) => e.type,
            'type',
            DioExceptionType.cancel,
          ),
        ),
      );
      expect(requestedUrls, [release.largeUrl]);
    });

    test('applyMusicBrainzRelease cancels pending apply cleanly', () async {
      final started = Completer<void>();
      CancelToken? capturedToken;

      final service = MusicBrainzTagCompletionService(
        client: _MockNetworkClient((path, query, token) {
          capturedToken = token;
          if (!started.isCompleted) started.complete();
          final completer = Completer<Response<dynamic>>();
          token?.whenCancel.then((err) {
            if (!completer.isCompleted) {
              completer.completeError(err);
            }
          });
          return completer.future;
        }),
      );

      final controller = SongTagCompletionController(
        songPath: '/music/test.mp3',
        acoustidService: _FakeAcoustIDService(),
        service: service,
      );

      final release = _sampleRelease();
      final future = controller.applyMusicBrainzRelease(
        match: _sampleMatch(release),
        release: release,
        fallbackDurationMillis: 180000,
      );

      await started.future;
      expect(controller.isApplying, isTrue);

      controller.cancelPendingApply();
      final result = await future;

      expect(capturedToken?.isCancelled, isTrue);
      expect(result, isNull);
      expect(controller.errorMessage, isNull);
      expect(controller.isApplying, isFalse);
      controller.dispose();
    });

    test('applyMusicBrainzRelease cancels on dispose without throwing', () async {
      final started = Completer<void>();
      CancelToken? capturedToken;

      final service = MusicBrainzTagCompletionService(
        client: _MockNetworkClient((path, query, token) {
          capturedToken = token;
          if (!started.isCompleted) started.complete();
          final completer = Completer<Response<dynamic>>();
          token?.whenCancel.then((err) {
            if (!completer.isCompleted) {
              completer.completeError(err);
            }
          });
          return completer.future;
        }),
      );

      final controller = SongTagCompletionController(
        songPath: '/music/test.mp3',
        acoustidService: _FakeAcoustIDService(),
        service: service,
      );

      final release = _sampleRelease();
      final future = controller.applyMusicBrainzRelease(
        match: _sampleMatch(release),
        release: release,
        fallbackDurationMillis: 180000,
      );

      await started.future;
      controller.dispose();
      final result = await future;

      expect(capturedToken?.isCancelled, isTrue);
      expect(result, isNull);
      expect(controller.errorMessage, isNull);
    });

    test('applyAcoustIDSelection cancels in-flight cover download cleanly', () async {
      final started = Completer<void>();
      CancelToken? capturedToken;

      final acoustidService = _FakeAcoustIDService(
        onDownloadCover: (urls, token) {
          capturedToken = token;
          if (!started.isCompleted) started.complete();
          final completer = Completer<Uint8List?>();
          token?.whenCancel.then((err) {
            if (!completer.isCompleted) {
              completer.completeError(err);
            }
          });
          return completer.future;
        },
      );

      final controller = SongTagCompletionController(
        songPath: '/music/test.mp3',
        acoustidService: acoustidService,
      );

      final acoustidResult = _sampleAcoustIDResult();
      final future = controller.applyAcoustIDSelection(
        trackResult: acoustidResult,
        recording: acoustidResult.recordings.single,
        albumTitle: 'AcoustID Album',
        sourceLabel: 'AcoustID',
        fallbackTitle: 'Fallback',
        fallbackDurationMillis: 180000,
        coverLargeUrl: 'https://coverartarchive.org/release/r1/front',
        coverThumbnailUrl: 'https://coverartarchive.org/release/r1/front-250',
      );

      await started.future;
      expect(controller.isApplying, isTrue);

      controller.cancelPendingApply();
      final result = await future;

      expect(capturedToken?.isCancelled, isTrue);
      expect(result, isNull);
      expect(controller.errorMessage, isNull);
      expect(controller.isApplying, isFalse);
      controller.dispose();
    });
  });

  group('AcoustIDService.downloadCoverBytes', () {
    test('cancels in-flight download without trying fallback URL', () async {
      final requestedUrls = <String>[];
      final started = Completer<void>();
      final cancelToken = CancelToken();

      final service = AcoustIDService(
        apiKey: 'test-key',
        db: _FakeMetadataDatabase(),
        client: _MockNetworkClient((path, query, token) {
          requestedUrls.add(path);
          if (!started.isCompleted) started.complete();
          final completer = Completer<Response<dynamic>>();
          token?.whenCancel.then((err) {
            if (!completer.isCompleted) {
              completer.completeError(err);
            }
          });
          return completer.future;
        }),
      );

      final future = service.downloadCoverBytes(
        candidateUrls: const [
          'https://coverartarchive.org/release/r1/front',
          'https://coverartarchive.org/release/r1/front-250',
        ],
        cancelToken: cancelToken,
      );

      await started.future;
      cancelToken.cancel('dismissed');

      await expectLater(
        future,
        throwsA(
          isA<DioException>().having(
            (e) => e.type,
            'type',
            DioExceptionType.cancel,
          ),
        ),
      );
      expect(requestedUrls, ['https://coverartarchive.org/release/r1/front']);
    });
  });
}
