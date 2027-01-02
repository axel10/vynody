import 'package:vynody/models/music_file.dart';

class LyricsTaskQueueSummary {
  const LyricsTaskQueueSummary({
    required this.taskCount,
    this.activeSong,
    this.activeStatusLabel = '',
    this.queuePillLabel,
    this.isPreheat = false,
  });

  final int taskCount;
  final MusicFile? activeSong;
  final String activeStatusLabel;
  final String? queuePillLabel;
  final bool isPreheat;

  bool get isBusy => taskCount > 0;
  bool get showQueueCount => taskCount > 1;
}
