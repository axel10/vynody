import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/music_file.dart';
import '../clients/remote_media_library_client.dart';
import '../proxy/remote_media_resolver.dart';
import '../remote_server_models.dart';
import '../remote_server_riverpod.dart';

/// 负责在播放远程媒体库曲目时，向所属服务端（Subsonic / Jellyfin / Emby）上报播放记录。
class RemotePlaybackReporter {
  const RemotePlaybackReporter._();

  /// 解析 [song.path]，若为支持媒体库上报的远程曲目，则异步向服务端提交播放记录。
  static Future<bool> reportFromRef(
    Ref ref, {
    required MusicFile song,
    required int positionMillis,
    required int playedAtMillis,
    RemoteMediaLibraryClient Function(RemoteServer server, String password)?
        clientFactory,
  }) async {
    final uriInfo = RemoteMediaResolver.parseUri(song.path);
    if (uriInfo == null || !uriInfo.type.isMediaLibrary) {
      return false;
    }
    if (uriInfo.trackIdOrPath.trim().isEmpty) {
      return false;
    }

    try {
      final storage = await ref.read(remoteServerStorageProvider.future);
      RemoteServer? targetServer;
      for (final s in storage.loadServers()) {
        if (s.id == uriInfo.serverId) {
          targetServer = s;
          break;
        }
      }
      if (targetServer == null || !targetServer.type.isMediaLibrary) {
        return false;
      }

      final password = await storage.getPassword(targetServer.id) ?? '';
      final client = (clientFactory ??
          (server, pwd) => RemoteMediaLibraryClient.create(
                server: server,
                password: pwd,
              ))(targetServer, password);
      return await client.reportPlayback(
        trackId: uriInfo.trackIdOrPath,
        submission: true,
        positionMillis: positionMillis,
        playedAtMillis: playedAtMillis,
      );
    } catch (e) {
      debugPrint('RemotePlaybackReporter: failed to report ${song.path}: $e');
      return false;
    }
  }
}
