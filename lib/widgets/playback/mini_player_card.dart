import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vynody/utils/app_icons.dart';
import 'package:vynody/utils/blur_constants.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/widgets/animated_play_pause_button.dart';
import 'package:vynody/widgets/mini_player_widgets.dart';
import 'playback_progress_section.dart';
import '../../l10n/app_localizations.dart';

class MiniPlayerCard extends ConsumerWidget {
  final bool showMiniVolumeSlider;
  final VoidCallback? onMiniTap;
  final VoidCallback? onPrevious;
  final VoidCallback? onPlayPause;
  final VoidCallback? onNext;
  final ValueChanged<double>? onScrubbing;
  final ValueChanged<double>? onSeek;
  final VoidCallback? onVolumeTap;
  final ValueChanged<double>? onVolumeChanged;
  final ValueChanged<double>? onVolumeScroll;
  final VoidCallback? onMiniMouseExit;

  const MiniPlayerCard({
    super.key,
    this.showMiniVolumeSlider = false,
    this.onMiniTap,
    this.onPrevious,
    this.onPlayPause,
    this.onNext,
    this.onScrubbing,
    this.onSeek,
    this.onVolumeTap,
    this.onVolumeChanged,
    this.onVolumeScroll,
    this.onMiniMouseExit,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentMusic = ref.watch(audioCurrentMusicProvider);
    final isPlaying = ref.watch(audioIsPlayingProvider);
    final isBuffering = ref.watch(audioIsBufferingProvider);
    final progress = ref.watch(audioProgressProvider);
    final playlistService = ref.watch(playlistServiceProvider);
    final isFavorite =
        currentMusic != null && playlistService.isFavoriteSong(currentMusic);
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final windowWidth = MediaQuery.sizeOf(context).width;
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    final isDesktop = AppIcons.isDesktopPlatform;
    final showVolume = windowWidth >= 568.0 || isLandscape;
    final double infoMaxWidth =
        isLandscape || windowWidth >= 568.0 ? (windowWidth >= 800 ? 380.0 : 320.0) : 220.0;

    final double prevNextIconSize =
        isDesktop ? 20.0 : (isLandscape ? 28.0 : 20.0);
    final double playPauseIconSize =
        isDesktop ? (isLandscape ? 24.0 : 26.0) : (isLandscape ? 34.0 : 28.0);
    final double secondaryIconSize =
        isDesktop ? 18.0 : (isLandscape ? 21.0 : 18.0);
    final double controlsSpacing =
        isDesktop ? (isLandscape ? 4.0 : 1.0) : (isLandscape ? 2.0 : 1.0);

    final playControls = Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          MiniControlButton(
            icon: isDesktop
                ? AppIcons.skipPrevious
                : Icons.skip_previous_rounded,
            onPressed: onPrevious,
            tooltip: l10n.previous,
            iconSize: prevNextIconSize,
            padding: const EdgeInsets.all(4.0),
          ),
          SizedBox(width: controlsSpacing),
          AnimatedPlayPauseButton(
            isPlaying: isPlaying,
            isLoading: isBuffering,
            onPressed: onPlayPause,
            color: isDark ? Colors.white : Colors.black87,
            size: playPauseIconSize,
            padding: const EdgeInsets.all(4.0),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            tooltip: isPlaying ? l10n.pause : l10n.play,
            useModernIcon: isDesktop,
          ),
          SizedBox(width: controlsSpacing),
          MiniControlButton(
            icon: isDesktop ? AppIcons.skipNext : Icons.skip_next_rounded,
            onPressed: onNext,
            tooltip: l10n.next,
            iconSize: prevNextIconSize,
            padding: const EdgeInsets.all(4.0),
          ),
        ],
      ),
    );

    final trackInfo = Flexible(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: infoMaxWidth),
        child: MiniPlayerProgressInfo(
          currentMusic: currentMusic,
          progress: progress,
          onMiniTap: onMiniTap,
          onScrubbing: onScrubbing,
          onSeek: onSeek,
        ),
      ),
    );

    final rightControls = Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          MiniInlineVolumeControl(
            volume: ref.watch(audioVolumeProvider),
            isMuted: ref.watch(audioIsMutedProvider),
            showSlider: showMiniVolumeSlider,
            onTap: onVolumeTap,
            onChanged: onVolumeChanged,
            onScroll: onVolumeScroll,
            tooltip: l10n.volume,
            iconSize: secondaryIconSize,
            useModernIcon: isDesktop,
          ),
          if (currentMusic != null) ...[
            SizedBox(width: controlsSpacing),
            MiniControlButton(
              icon: isDesktop
                  ? (isFavorite ? AppIcons.favoriteActive : AppIcons.favorite)
                  : (isFavorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded),
              onPressed: () async {
                await playlistService.toggleFavoriteSong(currentMusic);
              },
              tooltip: isFavorite
                  ? l10n.removeFromFavorites
                  : l10n.addToFavorites,
              iconSize: secondaryIconSize,
              padding: const EdgeInsets.all(6.0),
              color: isFavorite ? Colors.redAccent : null,
            ),
          ],
        ],
      ),
    );

    return MouseRegion(
      onExit: (_) => onMiniMouseExit?.call(),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(100),
          boxShadow: AppBlur.glassShadow(context),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(100),
          child: AppBackdropFilter(
            filter: AppBlur.heavyFilter,
            child: Container(
              decoration: AppBlur.heavyDecoration(
                context,
                borderRadius: BorderRadius.circular(100),
                showShadow: false,
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: MiniSpectrumBackground(
                      audio: ref.read(audioServiceProvider),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(
                      left: 16,
                      right: 16,
                      top: 10,
                      bottom: 0,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: showVolume
                          ? [
                              playControls,
                              const SizedBox(width: 12),
                              trackInfo,
                              const SizedBox(width: 12),
                              rightControls,
                            ]
                          : [
                              trackInfo,
                              const SizedBox(width: 12),
                              playControls,
                            ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

