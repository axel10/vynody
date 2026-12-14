import 'package:vynody/player/audio/app_playback_mode.dart';
import 'package:flutter/material.dart';
import 'package:vynody/utils/app_icons.dart';
import '../l10n/app_localizations.dart';

String formatDuration(Duration d) {
  final minutes = d.inMinutes;
  final seconds = d.inSeconds % 60;
  return '$minutes:${seconds.toString().padLeft(2, "0")}';
}

IconData getPlaylistModeIcon(AppPlaybackMode mode) {
  switch (mode) {
    case AppPlaybackMode.single:
      return AppIcons.pick(AppIcons.numberCircleOne, Icons.looks_one_outlined);
    case AppPlaybackMode.singleLoop:
      return AppIcons.pick(AppIcons.repeatOne, Icons.repeat_one_rounded);
    case AppPlaybackMode.queue:
      return AppIcons.pick(AppIcons.list, Icons.reorder_rounded);
    case AppPlaybackMode.queueLoop:
      return AppIcons.pick(AppIcons.repeat, Icons.repeat_rounded);
    case AppPlaybackMode.autoQueueLoop:
      return AppIcons.pick(AppIcons.infinity, Icons.all_inclusive_rounded);
  }
}

String getPlaylistModeName(AppPlaybackMode mode, AppLocalizations l10n) {
  switch (mode) {
    case AppPlaybackMode.single:
      return l10n.playlistModeSingle;
    case AppPlaybackMode.singleLoop:
      return l10n.playlistModeSingleLoop;
    case AppPlaybackMode.queue:
      return l10n.playlistModeQueue;
    case AppPlaybackMode.queueLoop:
      return l10n.playlistModeQueueLoop;
    case AppPlaybackMode.autoQueueLoop:
      return l10n.playlistModeAutoQueueLoop;
  }
}

IconData getVolumeIcon(double volume, {bool isMuted = false}) {
  if (isMuted) return AppIcons.pick(AppIcons.volumeMute, Icons.volume_off);
  if (volume <= 0) return AppIcons.pick(AppIcons.volumeNone, Icons.volume_mute);
  if (volume < 75) return AppIcons.pick(AppIcons.volumeLow, Icons.volume_down);
  return AppIcons.pick(AppIcons.volumeHigh, Icons.volume_up);
}

IconData getModernVolumeIcon(double volume, {bool isMuted = false}) {
  if (isMuted) return AppIcons.volumeMute;
  if (volume <= 0) return AppIcons.volumeNone;
  if (volume < 75) return AppIcons.volumeLow;
  return AppIcons.volumeHigh;
}
