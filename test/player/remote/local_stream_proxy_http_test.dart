import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/player/remote/proxy/local_stream_proxy.dart';
import 'package:vynody/player/remote/remote_server_models.dart';
import 'package:vynody/player/remote/remote_server_storage.dart';
import 'package:vynody/utils/secure_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final testServer = RemoteServer(
    id: 'smb_proxy_srv',
    name: 'Test SMB',
    type: RemoteServerType.smb,
    url: '192.168.1.10',
    username: 'tester',
    createdAt: DateTime(2026, 1, 1),
  );

  // Deterministic 2.5MB payload so >2MB chunked Range branch is exercised.
  final largePayload = Uint8List.fromList(
    List<int>.generate(2560 * 1024, (i) => i % 251),
  );

  late RemoteServerStorage storage;
  late _InMemorySecureStorage secureStorage;

  setUp(() async {
    HttpOverrides.global = null;
    await LocalStreamProxy.instance.stop();
    LocalStreamProxy.instance.resetDebugOverrides();
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    secureStorage = _InMemorySecureStorage();
    storage = RemoteServerStorage(prefs: prefs, secureStorage: secureStorage);
    await storage.saveServers([testServer]);
    await storage.savePassword(testServer.id, 'initial_pwd');
    LocalStreamProxy.instance.debugStorageOverride = storage;
  });

  tearDown(() async {
    await LocalStreamProxy.instance.stop();
    LocalStreamProxy.instance.resetDebugOverrides();
  });

  Future<({int statusCode, HttpHeaders headers, Uint8List bytes})> sendRequest(
    String method,
    String url, {
    Map<String, String>? headers,
  }) async {
    final client = HttpClient();
    try {
      final req = await client.openUrl(method, Uri.parse(url));
      headers?.forEach(req.headers.set);
      final resp = await req.close();
      final bytes = method == 'HEAD'
          ? Uint8List(0)
          : await consolidateHttpClientResponseBytes(resp);
      if (method == 'HEAD') {
        await resp.drain<void>();
      }
      return (statusCode: resp.statusCode, headers: resp.headers, bytes: bytes);
    } finally {
      client.close(force: true);
    }
  }

  void mountBytes(
    Uint8List payload, {
    void Function(String password)? onPasswordSeen,
  }) {
    LocalStreamProxy.instance.debugByteSourceOverride =
        (server, password, share, relativePath) async {
      onPasswordSeen?.call(password);
      return (
        totalSize: payload.length,
        readRange: (int offset, int length) async {
          final end = (offset + length).clamp(0, payload.length);
          if (offset >= payload.length) return Uint8List(0);
          return Uint8List.sublistView(payload, offset, end);
        },
      );
    };
  }

  group('LocalStreamProxy HTTP responses', () {
    test('HEAD returns 200 with Content-Length, Accept-Ranges, and Content-Type', () async {
      mountBytes(Uint8List(4096));

      final flacUrl = await LocalStreamProxy.instance.buildSmbStreamUrl(
        serverId: testServer.id,
        share: 'music',
        relativePath: 'album/track.flac',
      );
      final flacResp = await sendRequest('HEAD', flacUrl);
      expect(flacResp.statusCode, HttpStatus.ok);
      expect(flacResp.headers.value(HttpHeaders.contentLengthHeader), '4096');
      expect(flacResp.headers.value('accept-ranges'), 'bytes');
      expect(flacResp.headers.contentType?.mimeType, 'audio/flac');

      final mp3Url = await LocalStreamProxy.instance.buildSmbStreamUrl(
        serverId: testServer.id,
        share: 'music',
        relativePath: 'album/track.mp3',
      );
      final mp3Resp = await sendRequest('HEAD', mp3Url);
      expect(mp3Resp.headers.contentType?.mimeType, 'audio/mpeg');

      final jpgUrl = await LocalStreamProxy.instance.buildSmbStreamUrl(
        serverId: testServer.id,
        share: 'music',
        relativePath: 'album/cover.jpg',
      );
      final jpgResp = await sendRequest('HEAD', jpgUrl);
      expect(jpgResp.headers.contentType?.mimeType, 'image/jpeg');
    });

    test('full GET returns 200 with exact streamed bytes', () async {
      final payload = Uint8List.fromList(List<int>.generate(1280 * 1024, (i) => i % 199));
      mountBytes(payload);

      final url = await LocalStreamProxy.instance.buildSmbStreamUrl(
        serverId: testServer.id,
        share: 'music',
        relativePath: 'full.flac',
      );
      final resp = await sendRequest('GET', url);
      expect(resp.statusCode, HttpStatus.ok);
      expect(resp.headers.value(HttpHeaders.contentLengthHeader), '${payload.length}');
      expect(resp.bytes, equals(payload));
    });

    test('small Range request returns 206 with exact slice', () async {
      final payload = Uint8List.fromList(List<int>.generate(1024, (i) => i & 0xFF));
      mountBytes(payload);

      final url = await LocalStreamProxy.instance.buildSmbStreamUrl(
        serverId: testServer.id,
        share: 'music',
        relativePath: 'small.flac',
      );
      final resp = await sendRequest('GET', url, headers: {'Range': 'bytes=10-99'});
      expect(resp.statusCode, HttpStatus.partialContent);
      expect(resp.headers.value(HttpHeaders.contentRangeHeader), 'bytes 10-99/1024');
      expect(resp.headers.value(HttpHeaders.contentLengthHeader), '90');
      expect(resp.bytes, equals(payload.sublist(10, 100)));
    });

    test('suffix Range request returns 206 with tail bytes', () async {
      final payload = Uint8List.fromList(List<int>.generate(1024, (i) => i & 0xFF));
      mountBytes(payload);

      final url = await LocalStreamProxy.instance.buildSmbStreamUrl(
        serverId: testServer.id,
        share: 'music',
        relativePath: 'suffix.flac',
      );
      final resp = await sendRequest('GET', url, headers: {'Range': 'bytes=-64'});
      expect(resp.statusCode, HttpStatus.partialContent);
      expect(resp.headers.value(HttpHeaders.contentRangeHeader), 'bytes 960-1023/1024');
      expect(resp.bytes, equals(payload.sublist(960)));
    });

    test('large Range request (>2MB) streams in 1MB chunks with exact bytes', () async {
      final rangeCalls = <int>[];
      LocalStreamProxy.instance.debugByteSourceOverride =
          (server, password, share, relativePath) async {
        return (
          totalSize: largePayload.length,
          readRange: (int offset, int length) async {
            rangeCalls.add(length);
            return Uint8List.sublistView(largePayload, offset, offset + length);
          },
        );
      };

      final url = await LocalStreamProxy.instance.buildSmbStreamUrl(
        serverId: testServer.id,
        share: 'music',
        relativePath: 'large.flac',
      );
      final resp = await sendRequest(
        'GET',
        url,
        headers: {'Range': 'bytes=0-${largePayload.length - 1}'},
      );
      expect(resp.statusCode, HttpStatus.partialContent);
      expect(
        resp.headers.value(HttpHeaders.contentRangeHeader),
        'bytes 0-${largePayload.length - 1}/${largePayload.length}',
      );
      expect(resp.bytes.length, equals(largePayload.length));
      expect(resp.bytes, equals(largePayload));
      expect(rangeCalls.length, equals(3)); // 1MB + 1MB + 512KB
    });

    test('unsatisfiable Range returns 416 with bytes */totalSize', () async {
      mountBytes(Uint8List(1000));

      final url = await LocalStreamProxy.instance.buildSmbStreamUrl(
        serverId: testServer.id,
        share: 'music',
        relativePath: 'track.flac',
      );
      final resp = await sendRequest('GET', url, headers: {'Range': 'bytes=9999999-'});
      expect(resp.statusCode, HttpStatus.requestedRangeNotSatisfiable);
      expect(resp.headers.value(HttpHeaders.contentRangeHeader), 'bytes */1000');
    });

    test('unknown serverId and non-stream paths return 404', () async {
      mountBytes(Uint8List(100));

      final missingSrvUrl = await LocalStreamProxy.instance.buildSmbStreamUrl(
        serverId: 'does_not_exist',
        share: 'music',
        relativePath: 'track.flac',
      );
      final missingResp = await sendRequest('GET', missingSrvUrl);
      expect(missingResp.statusCode, HttpStatus.notFound);

      final parsed = Uri.parse(missingSrvUrl);
      final wrongPathUrl = parsed.replace(path: '/other/endpoint').toString();
      final wrongPathResp = await sendRequest('GET', wrongPathUrl);
      expect(wrongPathResp.statusCode, HttpStatus.notFound);
    });

    test('upstream error before headers returns 500', () async {
      LocalStreamProxy.instance.debugByteSourceOverride =
          (server, password, share, relativePath) async {
        throw StateError('SMB share unreachable');
      };

      final url = await LocalStreamProxy.instance.buildSmbStreamUrl(
        serverId: testServer.id,
        share: 'music',
        relativePath: 'broken.flac',
      );
      final resp = await sendRequest('GET', url);
      expect(resp.statusCode, HttpStatus.internalServerError);
    });

    test('invalidateStorageCache forces LocalStreamProxy to read updated password', () async {
      final seenPasswords = <String>[];
      mountBytes(Uint8List(128), onPasswordSeen: seenPasswords.add);

      final url = await LocalStreamProxy.instance.buildSmbStreamUrl(
        serverId: testServer.id,
        share: 'music',
        relativePath: 'auth.flac',
      );
      expect((await sendRequest('HEAD', url)).statusCode, HttpStatus.ok);
      expect(seenPasswords.last, 'initial_pwd');

      // Simulate another RemoteServerStorage instance updating secure storage directly.
      await secureStorage.write(
        key: 'vynody_server_pwd_${testServer.id}',
        value: 'updated_pwd',
      );

      // Without invalidation, the cached password would remain stale.
      expect((await sendRequest('HEAD', url)).statusCode, HttpStatus.ok);
      expect(seenPasswords.last, 'initial_pwd');

      // After invalidating proxy cache for the server, the fresh password is read.
      LocalStreamProxy.instance.invalidateStorageCache(testServer.id);
      expect((await sendRequest('HEAD', url)).statusCode, HttpStatus.ok);
      expect(seenPasswords.last, 'updated_pwd');
    });
  });
}

class _InMemorySecureStorage extends AppSecureStorage {
  final Map<String, String> _values = {};

  _InMemorySecureStorage() : super(null);

  @override
  Future<void> write({required String key, required String? value}) async {
    if (value == null) {
      _values.remove(key);
    } else {
      _values[key] = value;
    }
  }

  @override
  Future<String?> read({required String key}) async => _values[key];

  @override
  Future<void> delete({required String key}) async {
    _values.remove(key);
  }
}
