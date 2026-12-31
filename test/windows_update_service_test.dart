import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/player/update/app_update_service.dart';
import 'package:vynody/player/update/windows_release.dart';
import 'package:vynody/player/update/windows_update_service.dart';

const _base = 'https://github.com/axel10/vynody/releases';
const _bytes = [11, 22, 33, 44];
final _file = {
  'size': _bytes.length,
  'sha256': sha256.convert(_bytes).toString(),
};
final _entry = {
  'version': '3.12.2',
  'url': '$_base/tag/v3.12.2',
  'assets': {'portable': _file, 'setup': _file},
  'releaseNotes': {'zh': '更新', 'en': 'Update'},
};

AppUpdateInfo parse(Map<String, Object?> changes, {bool beta = false}) {
  final entry = {..._entry, ...changes};
  final manifest = {
    'channels': {
      beta ? 'beta' : 'stable': {'windows': entry},
    },
  };
  return AppUpdateService.parseManifestAndSelectUpdate(
    jsonEncode(manifest),
    platformKey: 'windows',
    includePrerelease: beta,
  )!;
}

class _Adapter implements HttpClientAdapter {
  _Adapter(this.respond);
  final ResponseBody Function(RequestOptions) respond;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? body,
    Future<void>? cancelFuture,
  ) async {
    expect(options.followRedirects, isFalse);
    expect(options.uri.host, isNot('api.github.com'));
    return respond(options);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  final release = parse({}).windows!;
  final zip = release.portable!;

  test('derives official links and reads both languages from the manifest', () {
    const url = '$_base/download/v3.12.2/vynody-windows-3.12.2';
    expect(zip.url.toString(), '$url.zip');
    expect(release.setup!.url.toString(), '$url-setup.exe');
    expect(release.zh, '更新');
    expect(release.en, 'Update');
    final zhOnly = {'zh': '甲'};
    expect(parse({'releaseNotes': zhOnly}).windows!.en, '甲');
  });

  test('preserves the full beta tag but normalizes the filename', () {
    const version = '3.13.0-beta.2';
    const tag = 'v$version+7';
    final entry = {'version': version, 'url': '$_base/tag/$tag'};
    final info = parse(entry, beta: true);
    expect(info.isPrerelease, isTrue);
    expect(
      info.windows!.portable!.url.toString(),
      '$_base/download/$tag/vynody-windows-$version.zip',
    );
  });

  test('foreign or mismatched tags can never supply an installer', () {
    for (final url in [
      'https://example.org/axel10/vynody/releases/tag/v3.12.2',
      'https://github.com/other/vynody/releases/tag/v3.12.2',
      '$_base/tag/v3.12.2?query=1',
      '$_base/tag/3.12.2-beta.1',
    ]) {
      expect(parse({'url': url}).windows, isNull);
    }
  });

  test('old or malformed metadata still allows a manual release', () {
    final legacy = parse({'assets': null, 'releaseNotes': null});
    expect(legacy.releaseUrl, _entry['url']);
    expect(legacy.windows, isNull);
    for (final file in [
      null,
      'bad',
      {},
      {..._file, 'size': 0},
      {..._file, 'size': 1 << 30},
      {..._file, 'sha256': 'abc'},
      {..._file, 'size': 1.5},
    ]) {
      final assets = {'portable': file, 'setup': _file};
      final info = parse({'assets': assets});
      expect(info.windows!.portable, isNull);
      expect(info.windows!.setup, isNotNull);
    }
  });

  test('only a changed digest invalidates an identical offer', () {
    final changed = {..._file, 'sha256': 'a' * 64};
    final assets = {'portable': changed, 'setup': _file};
    expect(parse({}), parse({}));
    expect(parse({'assets': assets}), isNot(parse({})));
  });

  group('verified download', () {
    late Directory cache;
    late Dio dio;
    late WindowsUpdateService service;

    setUp(() async {
      cache = await Directory.systemTemp.createTemp('vynody-test-');
      dio = Dio();
      service = WindowsUpdateService(dio: dio, cache: () async => cache);
    });
    tearDown(() async {
      dio.close();
      await cache.delete(recursive: true);
    });

    test(
      'follows a GitHub CDN redirect and verifies the on-disk bytes',
      () async {
        for (final asset in [zip, release.setup!]) {
          final kind = asset.kind;
          final progress = <double>[];
          dio.httpClientAdapter = _Adapter((options) {
            if (options.uri == asset.url) {
              return ResponseBody.fromString(
                '',
                302,
                headers: {
                  'location': [
                    'https://release-assets.githubusercontent.com/test',
                  ],
                },
              );
            }
            expect(options.uri.host, 'release-assets.githubusercontent.com');
            return ResponseBody.fromBytes(_bytes, 200);
          });
          final job = await service.download(
            asset,
            CancelToken(),
            progress.add,
          );
          final file = (await job.list().single) as File;
          expect(
            file.path.endsWith(
              kind == WindowsInstallKind.setup ? 'setup.exe' : 'update.zip',
            ),
            isTrue,
          );
          expect(await file.readAsBytes(), _bytes);
          expect(progress.last, 1);
          await WindowsUpdateService.discard(job);
        }
        expect(await cache.list().isEmpty, isTrue);
      },
    );

    test(
      'rejects off-site redirect, short, extra, and corrupted bytes without leftovers',
      () async {
        for (final response in [
          ResponseBody.fromString(
            '',
            302,
            headers: {
              'location': ['https://example.org/update'],
            },
          ),
          ResponseBody.fromBytes([1, 2], 200),
          ResponseBody.fromBytes([..._bytes, 55], 200),
          ResponseBody.fromBytes([1, 2, 3, 4], 200),
        ]) {
          dio.httpClientAdapter = _Adapter((options) {
            expect(options.uri.host, 'github.com');
            return response;
          });
          await expectLater(
            service.download(zip, CancelToken(), (_) {}),
            throwsFormatException,
          );
          expect(await cache.list().isEmpty, isTrue);
        }
      },
    );

    test('cancelling the transfer discards the incomplete file', () async {
      final token = CancelToken();
      dio.httpClientAdapter = _Adapter(
        (_) => ResponseBody.fromBytes(_bytes, 200),
      );
      await expectLater(
        service.download(zip, token, (_) => token.cancel()),
        throwsA(isA<DioException>()),
      );
      expect(await cache.list().isEmpty, isTrue);
    });

    test(
      'reports a failed handoff on launch and leaves unrelated cache files alone',
      () async {
        final job = await cache.createTemp('vynody-update-');
        await File.fromUri(job.uri.resolve('pending')).create();
        await File.fromUri(job.uri.resolve('setup.exe')).create();
        final unrelated = await File.fromUri(
          cache.uri.resolve('keep'),
        ).create();
        expect(await service.cleanUpPreviousJobs(), isTrue);
        expect(await job.exists(), isFalse);
        expect(await unrelated.exists(), isTrue);
        final next = WindowsUpdateService(dio: dio, cache: () async => cache);
        expect(await next.cleanUpPreviousJobs(), isFalse);
      },
    );
  });
}
