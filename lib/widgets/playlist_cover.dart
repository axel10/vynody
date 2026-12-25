import 'package:flutter/material.dart';
import '../player/library/playlist_service.dart';
import 'default_cover_art.dart';
import 'song_thumbnail.dart';

import 'package:vynody/utils/app_icons.dart';
/// 统一的本地播放列表封面组件
class PlaylistCover extends StatelessWidget {
  const PlaylistCover({
    super.key,
    required this.playlist,
    this.size = 250,
    this.width,
    this.height,
    this.borderRadius = 8.0,
    this.enableHero = false,
    this.iconSize,
  });

  final Playlist playlist;
  final double size;
  final double? width;
  final double? height;
  final double borderRadius;
  final bool enableHero;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isFavorite = playlist.id == PlaylistService.favoritePlaylistId;
    final hasSongs = playlist.songs.isNotEmpty;

    Widget buildEmptyFavorite() {
      final iconData =
          AppIcons.pick(AppIcons.favoriteActive, Icons.favorite_rounded);
      final iconColor = isDark ? Colors.red.shade300 : Colors.red.shade400;
      return Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [
                    Colors.red.shade900.withValues(alpha: 0.6),
                    Colors.pink.shade900.withValues(alpha: 0.4),
                  ]
                : [
                    Colors.red.shade100,
                    Colors.pink.shade50,
                  ],
          ),
        ),
        child: Center(
          child: iconSize != null
              ? Icon(
                  iconData,
                  color: iconColor,
                  size: iconSize,
                )
              : FractionallySizedBox(
                  widthFactor: 0.4,
                  heightFactor: 0.4,
                  child: Align(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 72.0,
                        maxHeight: 72.0,
                      ),
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: Icon(
                          iconData,
                          color: iconColor,
                          size: 72.0,
                        ),
                      ),
                    ),
                  ),
                ),
        ),
      );
    }

    Widget buildEmptyPlaylist() {
      return DefaultCoverArt(
        type: CoverArtType.folder,
        customIcon: AppIcons.pick(AppIcons.queue, Icons.queue_music_rounded),
        iconSize: iconSize,
      );
    }

    Widget content;

    if (isFavorite) {
      if (hasSongs) {
        content = Stack(
          fit: StackFit.expand,
          children: [
            SongThumbnail.fromSong(
              playlist.songs.first,
              size: size,
              width: double.infinity,
              height: double.infinity,
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [
                    Colors.redAccent.withValues(alpha: 0.4),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            Positioned(
              top: (width != null && width! < 60) ? 4 : 8,
              right: (width != null && width! < 60) ? 4 : 8,
              child: Container(
                padding: EdgeInsets.all((width != null && width! < 60) ? 2.5 : 4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.45),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  AppIcons.pick(AppIcons.favoriteActive, Icons.favorite_rounded),
                  color: Colors.redAccent,
                  size: (width != null && width! < 60) ? 10 : 14,
                ),
              ),
            ),
          ],
        );
      } else {
        content = buildEmptyFavorite();
      }
    } else {
      if (hasSongs) {
        content = SongThumbnail.fromSong(
          playlist.songs.first,
          size: size,
          width: double.infinity,
          height: double.infinity,
        );
      } else {
        content = buildEmptyPlaylist();
      }
    }

    final clipped = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        width: width ?? size,
        height: height ?? size,
        child: content,
      ),
    );

    return clipped;
  }
}
