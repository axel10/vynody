import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/player/update/app_update_service.dart';
import 'package:vynody/player/update/windows_release.dart';
import 'package:vynody/player/update/windows_update_service.dart';

const _update = AppUpdateInfo(
  version: '3.12.2',
  releaseUrl: 'https://github.com/axel10/vynody/releases/tag/v3.12.2',
);
const _bytes = [11, 22, 33, 44];

Map<String, Object> _asset(String name, [String tag = 'v3.12.2']) => {
  'name': name,
  'browser_download_url':
      'https://github.com/axel10/vynody/releases/download/$tag/$name',
  'size': _bytes.length,
  'state': 'uploaded',
  'digest': 'sha256:${sha256.convert(_bytes)}',
};

Map<String, Object> _release(List<Object> assets) => {
  'tag_name': 'v3.12.2',
  'draft': false,
  'prerelease': false,
  'body':
      "## What's New / 更新日志\n### 🇬🇧 English\n#### Added:\n- A\n### 🇨🇳 中文\n#### 新增：\n- 甲\n---\n## 📦 Downloads / 下载\nfile",
  'assets': assets,
};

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
    return respond(options);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  const zip = 'vynody-windows-3.12.2.zip';
  const exe = 'vynody-windows-3.12.2-setup.exe';
  final payload = _release([
    _asset('vynody-windows-3.12.0.zip'),
    _asset('vynody-android-3.12.2.apk'),
    _asset(zip),
    _asset(exe),
  ]);

  WindowsRelease parse(
    Object data, [
    WindowsInstallKind? kind = WindowsInstallKind.portable,
  ]) => WindowsRelease.parse(jsonEncode(data), _update, kind);

  test('selects the exact version, deployment format and localized notes', () {
    expect(
      WindowsRelease.apiUri(_update).toString(),
      'https://api.github.com/repos/axel10/vynody/releases/tags/v3.12.2',
    );
    final portable = parse(payload);
    expect(portable.asset!.url.pathSegments.last, zip);
    expect(
      parse(payload, WindowsInstallKind.setup).asset!.url.pathSegments.last,
      exe,
    );
    expect(portable.displayNotes(chinese: true), '新增：\n• 甲');
    expect(portable.displayNotes(chinese: false), 'Added:\n• A');
    expect(parse(payload, null).asset, isNull);
  });

  test(
    'reads the previous bilingual format and falls back to available notes',
    () {
      const legacy = WindowsRelease(
        notes:
            '# Release Notes\r\n\r\n#### Fixes:\r\n- Audio\r\n\r\n#### 修复：\r\n- 音频',
        asset: null,
      );
      expect(legacy.displayNotes(chinese: true), '修复：\r\n• 音频');
      expect(legacy.displayNotes(chinese: false), 'Fixes:\r\n• Audio');
      const single = WindowsRelease(
        notes: "## What's New / 更新日志\n### 🇨🇳 中文\n#### 新增：\n- 甲\n---",
        asset: null,
      );
      expect(single.displayNotes(chinese: false), '新增：\n• 甲');
    },
  );

  test(
    'rejects foreign sources, mismatched tags, drafts and unexpected beta releases',
    () {
      for (final url in [
        'https://example.org/axel10/vynody/releases/tag/v3.12.2',
        'https://github.com/other/vynody/releases/tag/v3.12.2',
        '${_update.releaseUrl}?query=1',
        '${_update.releaseUrl}-beta.1',
      ]) {
        expect(
          () => WindowsRelease.apiUri(
            AppUpdateInfo(version: '3.12.2', releaseUrl: url),
          ),
          throwsFormatException,
        );
      }
      for (final changes in [
        {'tag_name': 'v3.12.0'},
        {'draft': true},
        {'prerelease': true},
      ]) {
        expect(() => parse({...payload, ...changes}), throwsFormatException);
      }
    },
  );

  test(
    'a beta tag with build metadata still uses the platform version in the filename',
    () {
      const tag = '3.13.0-beta.2+7';
      const update = AppUpdateInfo(
        version: '3.13.0-beta.2',
        isPrerelease: true,
        releaseUrl: 'https://github.com/axel10/vynody/releases/tag/$tag',
      );
      final info = WindowsRelease.parse(
        jsonEncode({
          ...payload,
          'prerelease': true,
          'tag_name': tag,
          'assets': [_asset('vynody-windows-3.13.0-beta.2.zip', tag)],
        }),
        update,
        WindowsInstallKind.portable,
      );
      expect(info.asset, isNotNull);
    },
  );

  test(
    'missing, ambiguous, truncated or untrusted asset metadata stays manual',
    () {
      for (final assets in <List<Object>>[
        [],
        [_asset(exe)],
        [_asset(zip), _asset(zip)],
        [_asset(zip)..remove('digest')],
        [_asset(zip)..['size'] = 0],
        [_asset(zip)..['digest'] = 'sha256:123'],
        [_asset(zip)..['state'] = 'pending'],
        [_asset(zip)..['browser_download_url'] = 'https://example.org/$zip'],
      ]) {
        expect(parse(_release(assets)).asset, isNull);
      }
    },
  );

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
        for (final kind in WindowsInstallKind.values) {
          final asset = parse(payload, kind).asset!;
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
            service.download(parse(payload).asset!, CancelToken(), (_) {}),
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
        service.download(parse(payload).asset!, token, (_) => token.cancel()),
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
