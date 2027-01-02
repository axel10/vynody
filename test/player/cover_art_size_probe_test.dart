import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/dialogs/song_tag_completion_widgets.dart';
import 'package:vynody/player/metadata/cover_art_size_probe.dart';

void main() {
  group('CoverArtSizeProbe', () {
    test('caches resolved file size for subsequent calls', () async {
      var callCount = 0;
      final probe = CoverArtSizeProbe(
        fetcher: (url, cancelToken) async {
          callCount++;
          return 256 * 1024;
        },
      );

      final first = await probe.probe('https://example.com/front');
      final second = await probe.probe('https://example.com/front');

      expect(first, 256 * 1024);
      expect(second, 256 * 1024);
      expect(callCount, 1);
      expect(probe.hasCached('https://example.com/front'), isTrue);
      expect(probe.getCached('https://example.com/front'), 256 * 1024);
    });

    test('deduplicates concurrent probes for the same URL', () async {
      var callCount = 0;
      final completer = Completer<int?>();
      final probe = CoverArtSizeProbe(
        fetcher: (url, cancelToken) {
          callCount++;
          return completer.future;
        },
      );

      final f1 = probe.probe('https://example.com/same');
      final f2 = probe.probe('https://example.com/same');
      completer.complete(512 * 1024);

      expect(await f1, 512 * 1024);
      expect(await f2, 512 * 1024);
      expect(callCount, 1);
    });

    test('enforces maxConcurrentRequests limit', () async {
      var active = 0;
      var peak = 0;
      final completers = <Completer<int?>>[];

      final probe = CoverArtSizeProbe(
        maxConcurrentRequests: 2,
        fetcher: (url, cancelToken) {
          active++;
          if (active > peak) peak = active;
          final c = Completer<int?>();
          completers.add(c);
          return c.future.whenComplete(() {
            active--;
          });
        },
      );

      final futures = [
        for (var i = 0; i < 5; i++) probe.probe('https://example.com/$i'),
      ];

      await Future<void>.delayed(Duration.zero);
      expect(peak, 2);
      expect(completers.length, 2);

      for (var i = 0; i < 5; i++) {
        completers[i].complete((i + 1) * 1024);
        await Future<void>.delayed(Duration.zero);
      }

      final results = await Future.wait(futures);
      expect(results, [1024, 2048, 3072, 4096, 5120]);
      expect(peak, 2);
    });

    test('caches 404 negative result and skips repeat fetches', () async {
      var callCount = 0;
      final probe = CoverArtSizeProbe(
        fetcher: (url, cancelToken) async {
          callCount++;
          throw DioException(
            requestOptions: RequestOptions(path: url),
            response: Response<void>(
              requestOptions: RequestOptions(path: url),
              statusCode: 404,
            ),
            type: DioExceptionType.badResponse,
          );
        },
      );

      expect(await probe.probe('https://example.com/missing'), isNull);
      expect(await probe.probe('https://example.com/missing'), isNull);
      expect(callCount, 1);
      expect(probe.hasCached('https://example.com/missing'), isTrue);
    });

    test('does not negative-cache transient network errors', () async {
      var callCount = 0;
      final probe = CoverArtSizeProbe(
        fetcher: (url, cancelToken) async {
          callCount++;
          if (callCount == 1) {
            throw DioException(
              requestOptions: RequestOptions(path: url),
              type: DioExceptionType.connectionTimeout,
            );
          }
          return 1024 * 1024;
        },
      );

      expect(await probe.probe('https://example.com/flaky'), isNull);
      expect(probe.hasCached('https://example.com/flaky'), isFalse);
      expect(await probe.probe('https://example.com/flaky'), 1024 * 1024);
      expect(callCount, 2);
    });

    test('skips queued request if cancelled before execution', () async {
      final firstCompleter = Completer<int?>();
      final requestedUrls = <String>[];

      final probe = CoverArtSizeProbe(
        maxConcurrentRequests: 1,
        fetcher: (url, cancelToken) {
          requestedUrls.add(url);
          if (url.endsWith('/1')) return firstCompleter.future;
          return Future<int?>.value(4096);
        },
      );

      final f1 = probe.probe('https://example.com/1');
      final cancelToken = CancelToken();
      final f2 = probe.probe(
        'https://example.com/2',
        cancelToken: cancelToken,
      );
      cancelToken.cancel('dismissed');

      firstCompleter.complete(2048);
      expect(await f1, 2048);
      expect(await f2, isNull);
      expect(requestedUrls, ['https://example.com/1']);
      expect(probe.hasCached('https://example.com/2'), isFalse);
    });
  });

  group('SongTagCoverSizeBadge', () {
    testWidgets('renders formatted size when probe succeeds', (tester) async {
      final probe = CoverArtSizeProbe(
        fetcher: (url, cancelToken) async => (1.5 * 1024 * 1024).round(),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SongTagCoverSizeBadge(
              url: 'https://example.com/cover',
              probe: probe,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('1.5 MB'), findsOneWidget);
    });

    testWidgets('renders nothing when url is null or cover missing', (
      tester,
    ) async {
      final probe = CoverArtSizeProbe(
        fetcher: (url, cancelToken) async => null,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                SongTagCoverSizeBadge(url: null, probe: probe),
                SongTagCoverSizeBadge(
                  url: 'https://example.com/none',
                  probe: probe,
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byType(Text), findsNothing);
    });

    testWidgets('cancels pending probe on dispose', (tester) async {
      CancelToken? capturedToken;
      final completer = Completer<int?>();
      final probe = CoverArtSizeProbe(
        fetcher: (url, cancelToken) {
          capturedToken = cancelToken;
          return completer.future;
        },
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SongTagCoverSizeBadge(
              url: 'https://example.com/slow',
              probe: probe,
            ),
          ),
        ),
      );

      expect(capturedToken, isNotNull);
      expect(capturedToken!.isCancelled, isFalse);

      await tester.pumpWidget(const MaterialApp(home: Scaffold()));
      expect(capturedToken!.isCancelled, isTrue);

      completer.complete(null);
    });
  });
}
