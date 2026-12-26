import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/remote/proxy/local_stream_proxy.dart';
import 'package:vynody/player/remote/proxy/remote_media_resolver.dart';
import 'package:vynody/player/remote/services/remote_payload_guard.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LocalStreamProxy session token & path safety', () {
    tearDown(() async {
      await LocalStreamProxy.instance.stop();
    });

    test('rejects missing or invalid token with 403 and path traversal with 400',
        () async {
      final previousOverrides = HttpOverrides.current;
      HttpOverrides.global = null;
      addTearDown(() => HttpOverrides.global = previousOverrides);

      final url = await LocalStreamProxy.instance.buildSmbStreamUrl(
        serverId: 's1',
        share: 'music',
        relativePath: '/a/b.flac',
      );
      final uri = Uri.parse(url);
      final token = uri.queryParameters['token'];
      expect(token, isNotNull);
      expect(token, isNotEmpty);

      final client = HttpClient();
      addTearDown(() => client.close(force: true));

      // Missing token -> 403
      final noTokenReq = await client.getUrl(
        uri.replace(queryParameters: {
          'serverId': 's1',
          'share': 'music',
          'path': '/a/b.flac',
        }),
      );
      final noTokenRes = await noTokenReq.close();
      await noTokenRes.drain<void>();
      expect(noTokenRes.statusCode, HttpStatus.forbidden);

      // Wrong token -> 403
      final badTokenReq = await client.getUrl(
        uri.replace(queryParameters: {
          'serverId': 's1',
          'share': 'music',
          'path': '/a/b.flac',
          'token': 'wrong',
        }),
      );
      final badTokenRes = await badTokenReq.close();
      await badTokenRes.drain<void>();
      expect(badTokenRes.statusCode, HttpStatus.forbidden);

      // Valid token with '..' traversal -> 400
      final traversalReq = await client.getUrl(
        uri.replace(queryParameters: {
          'serverId': 's1',
          'share': 'music',
          'path': '/../../etc/passwd',
          'token': token!,
        }),
      );
      final traversalRes = await traversalReq.close();
      await traversalRes.drain<void>();
      expect(traversalRes.statusCode, HttpStatus.badRequest);
    });
  });

  group('RemotePayloadGuard UTF-16LE BOM', () {
    test('does not mistake UTF-16LE BOM for MPEG audio frame sync', () async {
      final dir = await Directory.systemTemp.createTemp('payload_guard_p2_');
      addTearDown(() async {
        if (await dir.exists()) await dir.delete(recursive: true);
      });
      final file = File('${dir.path}/error.txt');
      // UTF-16LE BOM followed by '<html>' in UTF-16LE
      await file.writeAsBytes([
        0xFF, 0xFE,
        0x3C, 0x00, 0x68, 0x00, 0x74, 0x00, 0x6D, 0x00, 0x6C, 0x00, 0x3E, 0x00,
      ]);

      final err = RemotePayloadGuard.inspect(file, contentType: 'text/html');
      expect(err, isNotNull);
    });
  });

  group('RemoteMediaResolver.extractCoverArtId', () {
    test('does not treat local absolute paths as remote cover art IDs', () {
      const song = MusicFile(
        id: 1,
        path: 'subsonic://srv1/track42',
        name: 'track42.flac',
        artworkPath: '/Users/demo/Library/cover.jpg',
      );
      expect(RemoteMediaResolver.extractCoverArtId(song), 'track42');
    });
  });
}
