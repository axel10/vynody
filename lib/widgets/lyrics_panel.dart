import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' as rpod;
import 'package:oktoast/oktoast.dart';

import 'package:vynody/models/lyric_line.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/models/music_lyric.dart';
import 'package:vynody/models/music_lyric_translation.dart';
import '../l10n/app_localizations.dart';
import '../dialogs/ai_guide_dialog.dart';
import '../dialogs/copy_translation_dialog.dart';
import '../dialogs/lyrics_model_recommendation_dialog.dart';
import '../dialogs/manual_lyrics_dialog.dart';
import '../dialogs/online_lyrics_search_dialog.dart';
import '../dialogs/timeline_adjustment_dialog.dart';
import '../dialogs/lyrics_font_scale_dialog.dart';
import '../dialogs/lyrics_font_picker_dialog.dart';
import '../dialogs/lyrics_options_sheet.dart';
import '../utils/app_snack_bar.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/lyrics/lyrics_controller.dart';
import 'package:vynody/player/lyrics/lyrics_controller_state.dart';
import 'package:vynody/player/lyrics/lyrics_riverpod.dart';
import 'package:vynody/player/lyrics/lyrics_song_task_state.dart';
import 'package:vynody/player/lyrics/sources/lyrics_source_preference.dart';
import 'package:vynody/player/lyrics/timeline/lyrics_timeline.dart';
import 'package:vynody/utils/lrc_utils.dart';
import 'package:vynody/utils/language_code_utils.dart';
import 'lyrics_interlude_indicator.dart';
import 'lyrics_panel_views.dart';
import 'playback_ui_tuning.dart';
import 'app_context_menu.dart';
import 'package:vynody/player/metadata/metadata_helper.dart';
import 'package:vynody/player/metadata/metadata_database.dart';
import 'package:vynody/player/pro/app_channel.dart';
import 'package:vynody/player/pro/pro_license_service.dart';
import 'package:vynody/player/pro/pro_models.dart';
import 'package:vynody/player/settings/settings_service.dart';

import 'package:vynody/utils/app_icons.dart';
bool shouldShowGenerateLyricsButton({required bool hasCurrentSong}) {
  return AppFeatures.enableAi && hasCurrentSong;
}

double? calculateLyricTopOffsetFromPanelTop({
  required List<double> lineHeights,
  required List<double> lineCenters,
  required int lineIndex,
  required double scrollOffset,
  double scale = 1.0,
}) {
  if (lineIndex < 0 ||
      lineIndex >= lineHeights.length ||
      lineIndex >= lineCenters.length) {
    return null;
  }

  final lineHeight = lineHeights[lineIndex];
  final contentTop = lineCenters[lineIndex] - lineHeight / 2;
  final scaledTopAdjustment = (lineHeight * scale - lineHeight) / 2;
  return contentTop - scrollOffset - scaledTopAdjustment;
}

class LyricsPanel extends rpod.ConsumerStatefulWidget {
  const LyricsPanel({
    super.key,
    required this.lyrics,
    required this.position,
    this.accentColor,
    this.textColor,
    this.secondaryTextColor,
    this.bottomSpacerHeight = 0.0,
    this.bottomTabBarHeight = 0.0,
    this.bottomReserveBase,
    this.bottomReserveProgress,
    this.bottomReserveDelta = 0.0,
    this.onActiveLyricTopChanged,
    this.isTransitioning = false,
  });

  final MusicLyric? lyrics;
  final Duration position;
  final Color? accentColor;
  final Color? textColor;
  final Color? secondaryTextColor;
  final double bottomSpacerHeight;
  final double bottomTabBarHeight;

  /// 底部淡出的基准留白；只驱动淡出位置，不参与布局计算。
  final double? bottomReserveBase;
  final Animation<double>? bottomReserveProgress;
  final double bottomReserveDelta;
  final ValueChanged<double?>? onActiveLyricTopChanged;
  final bool isTransitioning;

  @override
  rpod.ConsumerState<LyricsPanel> createState() => _LyricsPanelState();
}

class _LyricsPanelState extends rpod.ConsumerState<LyricsPanel> {
  final ScrollController _scrollController = ScrollController();
  int _lastActiveIndex = -1;
  double _timelineOffsetSeconds = 0.0;
  int _lastDebugActiveIndex = -1;
  int _lastDebugPositionMs = -1;
  DateTime _lastDebugLogAt = DateTime.fromMillisecondsSinceEpoch(0);
  double? _lastReportedActiveLyricTopOffset;
  ScrollPosition? _attachedScrollPosition;
  int _lastLayoutRevision = 0;
  List<double>? _oldItemCenters;
  List<double>? _oldLineHeights;
  bool _isFocusMode = true;
  int _activePointers = 0;
  int? _overrideActiveIndex;
  Duration? _seekTargetTimestamp;
  DateTime _seekSetTime = DateTime.fromMillisecondsSinceEpoch(0);
  List<double> _currentItemCenters = const [];
  List<double> _currentLineHeights = const [];
  bool? _lastBuiltIsFocusMode;
  double _lastScrollDelta = 0.0;
  int _scrollTriggerTime = 0;
  int _scrollAnchorIndex = -1;
  int? _lastBuiltScrollTriggerTime;
  int? _lastBuiltScrollAnchorIndex;
  bool _enteringFocusModeTriggered = false;
  bool _isEnteringFocusMode = false;
  int _firstVisibleIndex = 0;
  int? _lastBuiltFirstVisibleIndex;
  bool? _lastBuiltIsEnteringFocusMode;
  bool? _lastBuiltIsSmallWin;
  bool? _lastBuiltIsGenerating;
  bool? _lastBuiltIsTranslating;
  bool? _lastBuiltIsTransitioning;
  bool? _lastBuiltIsLowMidEnd;
  bool? _lastBuiltIsBlurEnabled;

  List<LyricLine>? _lastEntriesSourceLines;
  bool? _lastEntriesHasTimed;
  List<LyricsDisplayEntry> _cachedDisplayEntries = const [];

  List<LyricsDisplayEntry>? _lastMeasuredEntries;
  MusicLyric? _lastMeasuredLyrics;
  double? _lastMeasuredMaxWidth;
  double? _lastMeasuredFontScale;
  bool? _lastMeasuredHasTimedLyrics;
  String? _lastMeasuredLang;
  String? _lastMeasuredLyricsFont;
  String? _lastMeasuredLatinFont;
  String? _lastMeasuredCjkFont;
  bool? _lastMeasuredShowTranslation;
  ({List<double> heights, List<double> itemCenters, List<double> anchorCenters})? _cachedLineMetrics;

  Widget? _cachedLyricsView;
  int? _lastBuiltActiveIndex;
  List<LyricLine>? _lastBuiltDisplayLines;
  double? _lastBuiltMaxWidth;
  double? _lastBuiltMaxHeight;
  double? _lastBuiltFontScale;
  Color? _lastBuiltTextColor;
  Color? _lastBuiltSecondaryTextColor;
  LyricsControllerState? _lastBuiltLyricsState;
  String? _lastBuiltEffectiveTranslationLanguage;
  MusicFile? _lastBuiltCurrentSong;
  String? _lastBuiltLyricsFont;
  String? _lastBuiltLatinFont;
  String? _lastBuiltCjkFont;
  double? _lastBuiltBottomSpacerHeight;
  double? _lastBuiltBottomTabBarHeight;
  double? _lastBuiltBottomReserveBase;
  Animation<double>? _lastBuiltBottomReserveProgress;
  double? _lastBuiltBottomReserveDelta;
  bool? _lastBuiltShowTranslation;
  bool? _lastBuiltShowWordByWord;
  int? _lastBuiltTimelineOffsetMs;
  int? _lastBuiltLayoutRevision;
  MusicLyric? _lastBuiltLyrics;
  String? _lastLoggedContentDigest;

  void _logLyricsContentChangeIfNeeded({
    required MusicFile? currentSong,
    required MusicLyric? displayLyrics,
    required List<LyricLine> displayLines,
    required String displayPlainLyrics,
    required bool hasRenderableLyrics,
  }) {
    final firstLine = displayLines.isNotEmpty
        ? displayLines.first.text.trim()
        : (displayPlainLyrics.trim().split(RegExp(r'\r?\n')).firstOrNull ?? '');
    final digest =
        '${currentSong?.path}|hasLyrics=$hasRenderableLyrics|lines=${displayLines.length}|plainLen=${displayPlainLyrics.trim().length}|$firstLine';
    if (digest == _lastLoggedContentDigest) {
      return;
    }
    _lastLoggedContentDigest = digest;
    final snippet = firstLine.length > 60
        ? '${firstLine.substring(0, 60)}...'
        : firstLine;
    debugPrint(
      '[LyricsPanel][ContentChange] song="${currentSong?.displayName}" '
      'path="${currentSong?.path}" '
      'hasRenderableLyrics=$hasRenderableLyrics '
      'lines=${displayLines.length} '
      'plainLen=${displayPlainLyrics.length} '
      'snippet="$snippet"',
    );
  }

  LyricsController get _lyricsControllerActions =>
      ref.read(lyricsControllerProvider.notifier);

  MusicLyric? _lyricsForDisplay() {
    return _lyricsControllerActions.displayLyricsForCurrentSong() ??
        widget.lyrics;
  }

  LyricsSongTaskState _taskStateForSongPath(String? songPath) {
    if (songPath == null || songPath.isEmpty) {
      return const LyricsSongTaskState();
    }
    return _lyricsControllerActions.taskStateForSong(songPath);
  }

  List<LyricLine> _plainLyricsLines(String plainLyrics) {
    final normalized = plainLyrics.trim();
    if (normalized.isEmpty) {
      return const [];
    }

    final lines = normalized.split(RegExp(r'\r?\n'));
    return lines
        .map(
          (line) =>
              LyricLine(timestamp: Duration.zero, text: line, isTimed: false),
        )
        .toList(growable: false);
  }

  List<LyricsDisplayEntry> _displayEntriesFor(
    List<LyricLine> renderedLines, {
    required bool hasTimedLyrics,
  }) {
    if (identical(_lastEntriesSourceLines, renderedLines) &&
        _lastEntriesHasTimed == hasTimedLyrics) {
      return _cachedDisplayEntries;
    }
    final entries = hasTimedLyrics
        ? buildLyricsDisplayEntries(
            renderedLines,
            minDurationMs: kLyricsInterludeMinDurationMs,
          )
        : List<LyricsDisplayEntry>.generate(
            renderedLines.length,
            (i) => LyricsDisplayEntry.lyric(
              line: renderedLines[i],
              originalIndex: i,
            ),
            growable: false,
          );
    _lastEntriesSourceLines = renderedLines;
    _lastEntriesHasTimed = hasTimedLyrics;
    _cachedDisplayEntries = entries;
    return entries;
  }

  ({List<double> heights, List<double> itemCenters, List<double> anchorCenters})
  _measureLineMetrics({
    required List<LyricsDisplayEntry> entries,
    required MusicLyric? lyrics,
    required double maxWidth,
    required double lyricsFontScale,
    required bool hasTimedLyrics,
    required BuildContext context,
  }) {
    final effectiveLang = ref
        .read(lyricsControllerProvider.notifier)
        .effectiveTranslationLanguageFor(lyrics);
    final settings = ref.read(settingsServiceProvider);
    final lyricsFont = settings.lyricsFontFamily;
    final latinFont = settings.lyricsLatinFontFamily;
    final cjkFont = settings.lyricsCjkFontFamily;
    final showTranslation = settings.showLyricsTranslation;

    if (listEquals(_lastMeasuredEntries, entries) &&
        _lastMeasuredLyrics == lyrics &&
        _lastMeasuredMaxWidth == maxWidth &&
        _lastMeasuredFontScale == lyricsFontScale &&
        _lastMeasuredHasTimedLyrics == hasTimedLyrics &&
        _lastMeasuredLang == effectiveLang &&
        _lastMeasuredLyricsFont == lyricsFont &&
        _lastMeasuredLatinFont == latinFont &&
        _lastMeasuredCjkFont == cjkFont &&
        _lastMeasuredShowTranslation == showTranslation &&
        _cachedLineMetrics != null) {
      return _cachedLineMetrics!;
    }

    final isSmallWin = PlaybackPageUiTuning.isSmallWindowModeActive(
      isSmallWindowMode: ref.read(settingsServiceProvider).isSmallWindowMode,
    );
    final isPortrait = (MediaQuery.orientationOf(context) == Orientation.portrait) || isSmallWin;
    final timedLyricFontSize = 16 * lyricsFontScale;
    final plainLyricFontSize = 18 * lyricsFontScale;
    final translationFontSize = (isPortrait
            ? PlaybackPageUiTuning.appleLyricsTranslationFontSizePortrait
            : PlaybackPageUiTuning.appleLyricsTranslationFontSizeLandscape) *
        lyricsFontScale;
    final basePadding = PlaybackPageUiTuning.appleLyricsVerticalPadding;
    final verticalItemPadding = basePadding * lyricsFontScale;
    final translatedSpacing = 3 * lyricsFontScale;

    final fontToUse = lyricsFont.trim();
    final effectiveFontFamily = fontToUse.isNotEmpty ? fontToUse : null;
    final defaultFallback = (!kIsWeb &&
            (defaultTargetPlatform == TargetPlatform.macOS ||
                defaultTargetPlatform == TargetPlatform.iOS))
        ? const [
            'PingFang SC',
            'PingFang TC',
            'Heiti SC',
            'sans-serif',
          ]
        : const [
            'Microsoft YaHei UI',
            'Microsoft YaHei',
            'PingFang SC',
            'Heiti SC',
            'Noto Sans CJK SC',
            'Noto Sans SC',
            'Source Han Sans SC',
            'sans-serif',
          ];
    final effectiveFontFamilyFallback = effectiveFontFamily != null
        ? [
            ...defaultFallback.where((f) => f != effectiveFontFamily),
          ]
        : null;

    final lineStyle = hasTimedLyrics
        ? Theme.of(context).textTheme.bodyLarge!.copyWith(
            fontFamily: effectiveFontFamily,
            fontFamilyFallback: effectiveFontFamilyFallback,
            fontSize: timedLyricFontSize,
            fontWeight: FontWeight.w700,
            height: 1.4,
            leadingDistribution: TextLeadingDistribution.even,
          )
        : Theme.of(context).textTheme.bodyLarge!.copyWith(
            fontFamily: effectiveFontFamily,
            fontFamilyFallback: effectiveFontFamilyFallback,
            fontSize: plainLyricFontSize,
            fontWeight: FontWeight.w700,
            height: 1.6,
            leadingDistribution: TextLeadingDistribution.even,
          );

    final translationStyle = Theme.of(context).textTheme.bodySmall!.copyWith(
      fontFamily: effectiveFontFamily,
      fontFamilyFallback: effectiveFontFamilyFallback,
      fontSize: translationFontSize,
      fontWeight: FontWeight.w700,
      height: 1.3,
      leadingDistribution: TextLeadingDistribution.even,
    );

    final textDirection = Directionality.of(context);
    final textScaler = MediaQuery.textScalerOf(context);

    final heights = <double>[];
    final itemCenters = <double>[];
    final anchorCenters = <double>[];
    double currentTop = 0.0;

    final isApplePortrait = isPortrait;
    final double layoutMaxWidth;
    final double translationLayoutMaxWidth;
    if (isApplePortrait) {
      final double effectiveLeftPadding = isSmallWin ? 16.0 : 0.0;
      layoutMaxWidth = maxWidth - (effectiveLeftPadding + 24.0);
      translationLayoutMaxWidth = layoutMaxWidth - 12.0;
    } else {
      layoutMaxWidth = maxWidth - 48.0;
      translationLayoutMaxWidth = layoutMaxWidth - 12.0;
    }

    for (int i = 0; i < entries.length; i++) {
      final entry = entries[i];
      if (entry.isInterlude) {
        final contentHeight =
            LyricsInterludeDotsWidget.containerHeightForFontScale(
              lyricsFontScale,
            );
        final itemHeight = contentHeight + verticalItemPadding * 2;
        heights.add(itemHeight);
        itemCenters.add(currentTop + itemHeight / 2);
        anchorCenters.add(currentTop + verticalItemPadding + contentHeight / 2);
        currentTop += itemHeight;
        continue;
      }

      final line = entry.line!;
      final originalIndex = entry.originalIndex!;
      final translated =
          lyrics
              ?.translatedLineAt(
                originalIndex,
                effectiveLang,
              )
              .trim() ??
          '';

      // 1. Calculate main text height
      final textPainter = TextPainter(
        text: TextSpan(text: line.text, style: lineStyle),
        textDirection: textDirection,
        textScaler: textScaler,
      )..layout(maxWidth: math.max(0.0, layoutMaxWidth));
      double itemHeight = textPainter.height;

      // 2. Calculate translation height if present
      if (hasTimedLyrics && translated.isNotEmpty && showTranslation) {
        final transPainter = TextPainter(
          text: TextSpan(text: translated, style: translationStyle),
          textDirection: textDirection,
          textScaler: textScaler,
        )..layout(maxWidth: math.max(0.0, translationLayoutMaxWidth));
        itemHeight += translatedSpacing + transPainter.height;
      }

      // 3. Add vertical padding
      itemHeight += verticalItemPadding * 2;

      heights.add(itemHeight);
      itemCenters.add(currentTop + itemHeight / 2);
      anchorCenters.add(
        currentTop + verticalItemPadding + textPainter.height / 2,
      );
      currentTop += itemHeight;
    }

    final result = (
      heights: heights,
      itemCenters: itemCenters,
      anchorCenters: anchorCenters,
    );

    _lastMeasuredEntries = entries;
    _lastMeasuredLyrics = lyrics;
    _lastMeasuredMaxWidth = maxWidth;
    _lastMeasuredFontScale = lyricsFontScale;
    _lastMeasuredHasTimedLyrics = hasTimedLyrics;
    _lastMeasuredLang = effectiveLang;
    _lastMeasuredLyricsFont = lyricsFont;
    _lastMeasuredLatinFont = latinFont;
    _lastMeasuredCjkFont = cjkFont;
    _lastMeasuredShowTranslation = showTranslation;
    _cachedLineMetrics = result;

    return result;
  }

  int _findClosestLineIndex(double targetCenter, List<double> centers) {
    if (centers.isEmpty) return 0;
    if (targetCenter <= centers.first) return 0;
    if (targetCenter >= centers.last) return centers.length - 1;

    int low = 0;
    int high = centers.length - 1;
    while (low < high) {
      int mid = (low + high) >> 1;
      if (centers[mid] < targetCenter) {
        low = mid + 1;
      } else {
        high = mid;
      }
    }
    if (low > 0) {
      final diffCurrent = (centers[low] - targetCenter).abs();
      final diffPrev = (centers[low - 1] - targetCenter).abs();
      if (diffPrev < diffCurrent) {
        return low - 1;
      }
    }
    return low;
  }

  ScrollBehavior _lyricsScrollBehavior(BuildContext context) {
    return ScrollConfiguration.of(context).copyWith(
      scrollbars: false,
      dragDevices: {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _timelineOffsetSeconds = _timelineOffsetToSeconds(
      widget.lyrics?.timelineOffset,
    );
  }

  @override
  void dispose() {
    _detachScrollActivityListener();
    _scrollController.dispose();
    super.dispose();
  }

  Duration _audioSeekPositionForLyricTimestamp(Duration timestamp) {
    final targetMs = timestamp.inMilliseconds + _timelineOffsetMilliseconds;
    return Duration(milliseconds: math.max(0, targetMs));
  }

  Future<bool> _ensureLyricsApiKey() async {
    return ensureLyricsGenerationApiKey(context, ref);
  }

  Future<bool> _ensureRecommendedGenerationModel() async {
    return ensureLyricsGenerationModelRecommendation(context, ref);
  }

  Future<bool> _ensureRecommendedKaraokeModel() async {
    return ensureLyricsKaraokeModelRecommendation(context, ref);
  }

  Future<bool> _ensureGeminiApiKey() async {
    return ensureGeminiApiKey(context, ref);
  }

  void _showGenerationErrorSnack(String message) {
    if (!mounted || message.trim().isEmpty) return;
    AppSnackBar.show(
      context,
      ref,
      SnackBar(content: Text(message.trim())),
    );
  }

  @override
  void didUpdateWidget(covariant LyricsPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lyrics != widget.lyrics) {
      final oldLyrics = oldWidget.lyrics;
      final newLyrics = widget.lyrics;
      final currentSong = ref.read(audioCurrentMusicProvider);
      final isGenerating =
          _taskStateForSongPath(currentSong?.path).isStreamingGeneration;
      final bool lyricsContentChanged = oldLyrics?.id != newLyrics?.id ||
          oldLyrics?.plainText != newLyrics?.plainText ||
          !listEquals(oldLyrics?.syncedLines, newLyrics?.syncedLines);
      if (lyricsContentChanged) {
        _overrideActiveIndex = null;
        _seekTargetTimestamp = null;
        _isFocusMode = true;
        if (!isGenerating) {
          _lastActiveIndex = -1;
          _lastScrollDelta = 0.0;
          _scrollTriggerTime = 0;
          _scrollAnchorIndex = -1;
        }
      }
    }
    final oldOffset = _timelineOffsetToSeconds(
      oldWidget.lyrics?.timelineOffset,
    );
    final newOffset = _timelineOffsetToSeconds(widget.lyrics?.timelineOffset);
    if (oldOffset != newOffset) {
      _timelineOffsetSeconds = newOffset;
    }
  }

  Future<void> _showContextMenu(
    BuildContext context,
    Offset globalPosition, {
    required LyricsControllerState lyricsState,
    required LyricsSongTaskState taskState,
    required List<LyricLine> displayLines,
    required String displayPlainLyrics,
    required bool hasCurrentSong,
    required double lyricsFontScale,
    bool requeryOnly = false,
  }) async {
    final l10n = AppLocalizations.of(context)!;

    final currentSong = ref.read(audioCurrentMusicProvider);
    final displayLyrics = _lyricsForDisplay();
    final effectiveLang = ref
        .read(lyricsControllerProvider.notifier)
        .effectiveTranslationLanguageFor(displayLyrics);
    final translation = displayLyrics?.translationFor(effectiveLang);
    final hasTranslation = translation != null && translation.hasContent;

    final settings = ref.read(settingsServiceProvider);
    final saveToLrc = settings.lyricsSaveMethod == LyricsSaveMethod.lrcFile ||
        (settings.lyricsSaveMethod == LyricsSaveMethod.original &&
            displayLyrics?.source == 'external');

    final isDesktop = Platform.isWindows || Platform.isMacOS || Platform.isLinux;
    final String? selected;

    if (isDesktop) {
      final items = <PopupMenuEntry<String>>[
        buildContextMenuItem<String>(
          value: 'fill_lyrics',
          enabled: hasCurrentSong,
          label: l10n.enterLyricsTitle,
          icon: AppIcons.pick(AppIcons.edit, Icons.edit_note_rounded),
          context: context,
        ),
        buildContextMenuItem<String>(
          value: 'lyrics_timeline',
          enabled: hasCurrentSong,
          label: l10n.lyricsTimelineTitle,
          icon: AppIcons.pick(AppIcons.recentlyPlayed, Icons.history_rounded),
          context: context,
        ),
        if (AppFeatures.enableAi && lyricsState.hasLyrics)
          buildContextMenuItem<String>(
            value: 'generate',
            enabled: hasCurrentSong && !taskState.isGenerationBusy,
            label: l10n.generateLyrics,
            icon: AppIcons.pick(AppIcons.sparkle, Icons.auto_awesome_rounded),
            context: context,
          ),
        if (AppFeatures.enableAi && lyricsState.hasLyrics)
          buildContextMenuItem<String>(
            value: 'generate_timeline',
            enabled: hasCurrentSong && !taskState.isGenerationBusy,
            label: l10n.generateTimeline,
            icon: AppIcons.pick(AppIcons.timer, Icons.timer_rounded),
            context: context,
          ),
        if (AppFeatures.enableAi &&
            lyricsState.hasLyrics &&
            _hasTimedLyrics(displayLines))
          buildContextMenuItem<String>(
            value: 'convert_to_karaoke',
            enabled: hasCurrentSong && !taskState.isGenerationBusy,
            label: l10n.convertToKaraoke,
            icon: AppIcons.pick(AppIcons.microphone, Icons.mic_external_on_rounded),
            context: context,
          ),
        if (!requeryOnly &&
            _hasTimedLyrics(displayLines) &&
            lyricsState.hasLyrics)
          const PopupMenuDivider(),
        if (!requeryOnly &&
            _hasTimedLyrics(displayLines) &&
            lyricsState.hasLyrics)
          buildContextMenuItem<String>(
            value: 'adjust_timeline',
            enabled: hasCurrentSong,
            label: l10n.timelineAdjustmentTitle,
            icon: AppIcons.pick(AppIcons.clockCountdown, Icons.more_time_rounded),
            context: context,
          ),
        if (!requeryOnly && _hasTimedLyrics(displayLines))
          buildContextMenuItem<String>(
            value: 'return_to_current_line',
            enabled: hasCurrentSong,
            label: l10n.returnToCurrentLine,
            icon: AppIcons.pick(AppIcons.locate, Icons.filter_center_focus_rounded),
            context: context,
          ),
        if (AppFeatures.enableAi && !requeryOnly)
          buildContextMenuItem<String>(
            value: 'translate',
            enabled: hasCurrentSong && !taskState.isTranslationBusy,
            label: l10n.translateLyrics,
            icon: AppIcons.pick(AppIcons.translate, Icons.translate_rounded),
            context: context,
          ),
        if (!requeryOnly && (AppFeatures.enableAi || hasTranslation))
          buildContextMenuItem<String>(
            value: 'select_translation_language',
            enabled: hasCurrentSong &&
                lyricsState.hasLyrics &&
                !taskState.isTranslationBusy,
            label: l10n.switchTranslationLanguage,
            icon: AppIcons.pick(AppIcons.globe, Icons.language_rounded),
            context: context,
          ),
        if (!requeryOnly && hasTranslation)
          buildContextMenuItem<String>(
            value: 'copy_translation_results',
            label: l10n.copyTranslationResults,
            icon: AppIcons.pick(AppIcons.copy, Icons.copy_rounded),
            context: context,
          ),
        buildContextMenuItem<String>(
          value: 'search_online_lyrics',
          enabled: hasCurrentSong,
          label: l10n.selectOnlineLyrics,
          icon: AppIcons.pick(AppIcons.cloudDownload, Icons.cloud_download_rounded),
          context: context,
        ),
        if (!requeryOnly)
          buildContextMenuItem<String>(
            value: 'clear_lyrics_cache',
            enabled: hasCurrentSong && lyricsState.hasLyrics,
            label: l10n.clearLyricsCache,
            icon: AppIcons.pick(AppIcons.broom, Icons.delete_sweep_rounded),
            context: context,
          ),
        if (!requeryOnly)
          buildContextMenuItem<String>(
            value: 'clear_translation_cache',
            enabled: hasCurrentSong && lyricsState.hasLyrics,
            label: l10n.clearTranslationCache,
            icon: AppIcons.pick(AppIcons.delete, Icons.delete_outline_rounded),
            context: context,
          ),
        if (!requeryOnly)
          buildContextMenuItem<String>(
            value: 'save_lyrics_to_file',
            enabled: hasCurrentSong &&
                (lyricsState.hasLyrics ||
                    (lyricsState.currentLyricsText.isEmpty &&
                        lyricsState.lyricsSearchAttempted)) &&
                ref.read(audioCurrentMusicProvider) != null &&
                (saveToLrc || isMetadataWritable(ref.read(audioCurrentMusicProvider)!.path)),
            label: l10n.writeLyricsToFile,
            icon: AppIcons.pick(AppIcons.download, Icons.save_alt_rounded),
            context: context,
          ),
        if (!requeryOnly)
          buildContextMenuItem<String>(
            value: 'select_lyrics_source',
            enabled: hasCurrentSong,
            label: l10n.selectLyricSource,
            icon: AppIcons.pick(AppIcons.folder, Icons.source_rounded),
            context: context,
          ),
        buildContextMenuItem<String>(
          value: 'requery',
          enabled:
              hasCurrentSong &&
              !lyricsState.isLyricsLoading &&
              !taskState.isGenerationBusy,
          label: l10n.requery,
          icon: AppIcons.pick(AppIcons.refresh, Icons.refresh_rounded),
          context: context,
        ),
        const PopupMenuDivider(),
        buildContextMenuItem<String>(
          value: 'adjust_lyrics_font',
          enabled: true,
          label: l10n.adjustLyricsFont,
          icon: AppIcons.pick(AppIcons.textAa, Icons.format_size_rounded),
          context: context,
        ),
        buildContextMenuItem<String>(
          value: 'select_lyrics_font',
          enabled: true,
          label: l10n.selectLyricsFont,
          icon: AppIcons.pick(AppIcons.textAa, Icons.font_download_outlined),
          context: context,
        ),
      ];

      selected = await AppContextMenu.show<String>(
        context: context,
        position: globalPosition,
        items: items,
      );
    } else {
      final groups = <LyricsOptionGroup>[
        LyricsOptionGroup(
          items: [
            if (!requeryOnly && _hasTimedLyrics(displayLines))
              LyricsOptionItem(
                value: 'return_to_current_line',
                enabled: hasCurrentSong,
                label: l10n.returnToCurrentLine,
                icon: AppIcons.pick(AppIcons.locate, Icons.filter_center_focus_rounded),
              ),
            if (!requeryOnly &&
                _hasTimedLyrics(displayLines) &&
                lyricsState.hasLyrics)
              LyricsOptionItem(
                value: 'adjust_timeline',
                enabled: hasCurrentSong,
                label: l10n.timelineAdjustmentTitle,
                icon: AppIcons.pick(AppIcons.clockCountdown, Icons.more_time_rounded),
              ),
            LyricsOptionItem(
              value: 'fill_lyrics',
              enabled: hasCurrentSong,
              label: l10n.enterLyricsTitle,
              icon: AppIcons.pick(AppIcons.edit, Icons.edit_note_rounded),
            ),
            LyricsOptionItem(
              value: 'lyrics_timeline',
              enabled: hasCurrentSong,
              label: l10n.lyricsTimelineTitle,
              icon: AppIcons.pick(AppIcons.recentlyPlayed, Icons.history_rounded),
            ),
            LyricsOptionItem(
              value: 'search_online_lyrics',
              enabled: hasCurrentSong,
              label: l10n.selectOnlineLyrics,
              icon: AppIcons.pick(AppIcons.cloudDownload, Icons.cloud_download_rounded),
            ),
            LyricsOptionItem(
              value: 'requery',
              enabled:
                  hasCurrentSong &&
                  !lyricsState.isLyricsLoading &&
                  !taskState.isGenerationBusy,
              label: l10n.requery,
              icon: AppIcons.pick(AppIcons.refresh, Icons.refresh_rounded),
            ),
            if (!requeryOnly)
              LyricsOptionItem(
                value: 'select_lyrics_source',
                enabled: hasCurrentSong,
                label: l10n.selectLyricSource,
                icon: AppIcons.pick(AppIcons.folder, Icons.source_rounded),
              ),
          ],
        ),
        if ((AppFeatures.enableAi && lyricsState.hasLyrics) ||
            (!requeryOnly && (AppFeatures.enableAi || hasTranslation)))
          LyricsOptionGroup(
            items: [
              if (AppFeatures.enableAi && lyricsState.hasLyrics) ...[
                LyricsOptionItem(
                  value: 'generate',
                  enabled: hasCurrentSong && !taskState.isGenerationBusy,
                  label: l10n.generateLyrics,
                  icon: AppIcons.pick(AppIcons.sparkle, Icons.auto_awesome_rounded),
                ),
                LyricsOptionItem(
                  value: 'generate_timeline',
                  enabled: hasCurrentSong && !taskState.isGenerationBusy,
                  label: l10n.generateTimeline,
                  icon: AppIcons.pick(AppIcons.timer, Icons.timer_rounded),
                ),
                if (_hasTimedLyrics(displayLines))
                  LyricsOptionItem(
                    value: 'convert_to_karaoke',
                    enabled: hasCurrentSong && !taskState.isGenerationBusy,
                    label: l10n.convertToKaraoke,
                    icon: AppIcons.pick(AppIcons.microphone, Icons.mic_external_on_rounded),
                  ),
              ],
              if (AppFeatures.enableAi && !requeryOnly)
                LyricsOptionItem(
                  value: 'translate',
                  enabled: hasCurrentSong && !taskState.isTranslationBusy,
                  label: l10n.translateLyrics,
                  icon: AppIcons.pick(AppIcons.translate, Icons.translate_rounded),
                ),
              if (!requeryOnly && (AppFeatures.enableAi || hasTranslation))
                LyricsOptionItem(
                  value: 'select_translation_language',
                  enabled: hasCurrentSong &&
                      lyricsState.hasLyrics &&
                      !taskState.isTranslationBusy,
                  label: l10n.switchTranslationLanguage,
                  icon: AppIcons.pick(AppIcons.globe, Icons.language_rounded),
                ),
              if (!requeryOnly && hasTranslation)
                LyricsOptionItem(
                  value: 'copy_translation_results',
                  label: l10n.copyTranslationResults,
                  icon: AppIcons.pick(AppIcons.copy, Icons.copy_rounded),
                ),
            ],
          ),
        if (!requeryOnly)
          LyricsOptionGroup(
            items: [
              LyricsOptionItem(
                value: 'save_lyrics_to_file',
                enabled: hasCurrentSong &&
                    (lyricsState.hasLyrics ||
                        (lyricsState.currentLyricsText.isEmpty &&
                            lyricsState.lyricsSearchAttempted)) &&
                    ref.read(audioCurrentMusicProvider) != null &&
                    (saveToLrc || isMetadataWritable(ref.read(audioCurrentMusicProvider)!.path)),
                label: l10n.writeLyricsToFile,
                icon: AppIcons.pick(AppIcons.download, Icons.save_alt_rounded),
              ),
              LyricsOptionItem(
                value: 'clear_lyrics_cache',
                enabled: hasCurrentSong && lyricsState.hasLyrics,
                label: l10n.clearLyricsCache,
                icon: AppIcons.pick(AppIcons.broom, Icons.delete_sweep_rounded),
                isDestructive: true,
              ),
              LyricsOptionItem(
                value: 'clear_translation_cache',
                enabled: hasCurrentSong && lyricsState.hasLyrics,
                label: l10n.clearTranslationCache,
                icon: AppIcons.pick(AppIcons.delete, Icons.delete_outline_rounded),
                isDestructive: true,
              ),
            ],
          ),
        LyricsOptionGroup(
          items: [
            LyricsOptionItem(
              value: 'adjust_lyrics_font',
              enabled: true,
              label: l10n.adjustLyricsFont,
              icon: AppIcons.pick(AppIcons.textAa, Icons.format_size_rounded),
            ),
            LyricsOptionItem(
              value: 'select_lyrics_font',
              enabled: true,
              label: l10n.selectLyricsFont,
              icon: AppIcons.pick(AppIcons.textAa, Icons.font_download_outlined),
            ),
          ],
        ),
      ];

      selected = await showLyricsOptionsSheet(
        context,
        groups: groups,
        title: l10n.lyricsSectionTitle,
        subtitle: currentSong?.displayName,
      );
    }

    if (!mounted || !context.mounted) return;

    if (selected == 'return_to_current_line') {
      setState(() {
        _overrideActiveIndex = null;
        _seekTargetTimestamp = null;
        _isFocusMode = true;
        _enteringFocusModeTriggered = true;
      });
      _scheduleScrollIfNeeded(force: true, itemCenters: _currentItemCenters);
    } else if (selected == 'generate') {
      if (!await checkProGate(context, ref, feature: ProFeature.aiLyrics)) return;
      if (!context.mounted || !mounted) return;
      if (await _ensureLyricsApiKey()) {
        if (!context.mounted) return;
        if (lyricsState.hasLyrics) {
          final confirm = await showDialog<bool>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: Text(l10n.regenerateLyrics),
              content: Text(l10n.regenerateLyricsConfirmation),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: Text(l10n.cancel),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: Text(l10n.confirm),
                ),
              ],
            ),
          );
          if (confirm != true) return;
        }

        if (!context.mounted || !mounted) return;
        if (!await _ensureRecommendedGenerationModel()) return;
        final errorMessage = await _lyricsControllerActions
            .regenerateLyricsForCurrentSong();
        if (errorMessage != null) {
          _showGenerationErrorSnack(errorMessage);
        }
      }
    } else if (selected == 'generate_timeline') {
      if (!await checkProGate(context, ref, feature: ProFeature.aiLyrics)) return;
      if (!context.mounted || !mounted) return;
      if (await _ensureLyricsApiKey()) {
        if (!context.mounted) return;
        if (lyricsState.hasLyrics) {
          final confirm = await showDialog<bool>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: Text(l10n.regenerateTimeline),
              content: Text(l10n.regenerateTimelineConfirmation),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: Text(l10n.cancel),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: Text(l10n.confirm),
                ),
              ],
            ),
          );
          if (confirm != true) return;
        }

        if (!context.mounted || !mounted) return;
        if (!await _ensureRecommendedGenerationModel()) return;
        final errorMessage = await _lyricsControllerActions
            .generateTimelineForCurrentSong();
        if (errorMessage != null) {
          _showGenerationErrorSnack(errorMessage);
        }
      }
    } else if (selected == 'convert_to_karaoke') {
      if (!_hasTimedLyrics(displayLines)) {
        showToast(l10n.karaokeRequiresSyncedLyrics);
        return;
      }
      if (!await checkProGate(context, ref, feature: ProFeature.aiLyrics)) return;
      if (!context.mounted || !mounted) return;
      if (await _ensureLyricsApiKey()) {
        if (!context.mounted) return;
        if (lyricsState.hasLyrics) {
          final confirm = await showDialog<bool>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: Text(l10n.convertToKaraoke),
              content: Text(l10n.convertToKaraokeConfirmation),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: Text(l10n.cancel),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: Text(l10n.confirm),
                ),
              ],
            ),
          );
          if (confirm != true) return;
        }

        if (!context.mounted || !mounted) return;
        if (!await _ensureRecommendedKaraokeModel()) return;
        final errorMessage = await _lyricsControllerActions
            .convertToKaraokeLyricsForCurrentSong();
        if (errorMessage != null) {
          _showGenerationErrorSnack(errorMessage);
        }
      }
    } else if (selected == 'translate') {
      if (!await checkProGate(context, ref, feature: ProFeature.aiTranslation)) return;
      if (!context.mounted || !mounted) return;
      if (await _ensureGeminiApiKey()) {
        if (!context.mounted) return;
        if (hasTranslation) {
          final confirm = await showDialog<bool>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: Text(l10n.retranslateLyrics),
              content: Text(l10n.retranslateLyricsConfirmation),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: Text(l10n.cancel),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: Text(l10n.confirm),
                ),
              ],
            ),
          );
          if (confirm != true) return;
          // 以前这里会先 clearTranslationCacheForCurrentSong()：它把这个 cacheKey 下
          // 所有语言的译文从库里和内存一起删掉，面板随即整段空白，翻译失败就彻底
          // 没有译文了。现在不清空，改由 force 绕过「已有译文就跳过」的短路，
          // 旧译文一直保留到新结果逐行产出。
        }

        if (!context.mounted || !mounted) return;
        final errorMessage = await _lyricsControllerActions
            .translateLyricsForCurrentSong(force: hasTranslation);
        if (errorMessage != null) {
          _showGenerationErrorSnack(errorMessage);
        }
      }
    } else if (selected == 'select_translation_language') {
      await _showSelectTranslationLanguageDialog();
    } else if (selected == 'copy_translation_results') {
      if (translation != null) {
        await _copyTranslationViaDialog(
          context,
          translation: translation,
          displayLines: displayLines,
        );
      }
    } else if (selected == 'search_online_lyrics') {
      await _searchOnlineLyrics();
    } else if (selected == 'clear_lyrics_cache') {
      await _lyricsControllerActions.clearLyricsCacheForCurrentSong();
    } else if (selected == 'clear_translation_cache') {
      await _lyricsControllerActions.clearTranslationCacheForCurrentSong();
    } else if (selected == 'save_lyrics_to_file') {
      final currentSong = ref.read(audioCurrentMusicProvider);
      if (currentSong != null) {
        final displayLyrics = _lyricsForDisplay();
        final rawText = lyricsState.currentLyricsText.trim().isNotEmpty
            ? lyricsState.currentLyricsText.trim()
            : (displayLyrics?.plainText.trim() ?? '');

        final String lyricsToSave;
        if (rawText.isNotEmpty &&
            LrcUtils.parseTimedLyrics(rawText).any((line) => line.isTimed)) {
          lyricsToSave = rawText;
        } else if (_hasTimedLyrics(displayLines)) {
          lyricsToSave = LrcUtils.formatLyrics(displayLines);
        } else {
          lyricsToSave = displayPlainLyrics;
        }

        showToast(l10n.writingLyrics);

        final settings = ref.read(settingsServiceProvider);
        final saveToLrc = settings.lyricsSaveMethod == LyricsSaveMethod.lrcFile ||
            (settings.lyricsSaveMethod == LyricsSaveMethod.original &&
                displayLyrics?.source == 'external');

        final bool success;
        final LyricsCacheSource newSource;
        if (saveToLrc) {
          success = await MetadataHelper.saveLyricsToExternalLrc(currentSong.path, lyricsToSave);
          newSource = LyricsCacheSource.external;
        } else {
          success = await MetadataHelper.saveLyricsToFile(currentSong.path, lyricsToSave);
          newSource = LyricsCacheSource.embedded;
        }

        if (success) {
          await _lyricsControllerActions.fillLyricsForCurrentSong(
            lyricsToSave,
            source: newSource,
          );
          showToast(l10n.lyricsWrittenToFile);
        } else {
          final errorMsg = MetadataHelper.lastWriteError ?? '';
          showToast(
            errorMsg.isNotEmpty
                ? '${l10n.writeLyricsFailed}: $errorMsg'
                : l10n.writeLyricsFailed,
          );
        }
      }
    } else if (selected == 'select_lyrics_source') {
      if (currentSong != null) {
        await _showSelectLyricsSourceDialog(currentSong);
      }
    } else if (selected == 'requery') {
      await _lyricsControllerActions.requeryLyricsForCurrentSong();
    } else if (selected == 'adjust_timeline') {
      await _showTimelineAdjustmentPanel(displayLines);
    } else if (selected == 'fill_lyrics') {
      await _showManualLyricsDialog(displayPlainLyrics);
    } else if (selected == 'lyrics_timeline') {
      await _showLyricsTimelineSheet(displayPlainLyrics);
    } else if (selected == 'adjust_lyrics_font') {
      if (context.mounted) {
        await showLyricsFontScaleDialog(context, ref);
      }
    } else if (selected == 'select_lyrics_font') {
      if (context.mounted) {
        await _showSelectLyricsFontDialog();
      }
    }
  }

  Future<void> _showSelectLyricsFontDialog() async {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.read(settingsServiceProvider);
    final originalFont = settings.lyricsFontFamily;

    final selected = await showLyricsFontPickerDialog(
      context,
      initialFont: originalFont,
      title: l10n.selectLyricsFont,
      onFontPreview: (previewFont) {
        settings.lyricsFontFamily = previewFont;
      },
    );
    if (selected != null) {
      if (mounted) {
        settings.lyricsFontFamily = selected;
      }
    } else {
      settings.lyricsFontFamily = originalFont;
    }
  }

  Future<void> _showManualLyricsDialog(String initialLyrics) async {
    final submittedLyrics = await showManualLyricsDialog(
      context,
      initialLyrics: initialLyrics,
    );

    if (!mounted || submittedLyrics == null) return;

    await _lyricsControllerActions.fillLyricsForCurrentSong(submittedLyrics);
  }

  Future<void> _showLyricsTimelineSheet(String displayPlainLyrics) async {
    final currentSong = ref.read(audioCurrentMusicProvider);
    if (currentSong == null) return;

    final l10n = AppLocalizations.of(context)!;
    final currentOffsetMillis = (_timelineOffsetSeconds * 1000).round();

    final currentSource = currentSong.lyrics?.source;
    if (displayPlainLyrics.trim().isNotEmpty &&
        (currentSource == 'embedded' || currentSource == 'local_lrc')) {
      await LyricsTimelineService.instance.ensureInitialSnapshot(
        cacheKey: currentSong.path,
        lyrics: displayPlainLyrics,
        timelineOffsetMillis: currentOffsetMillis,
        description: currentSource == 'embedded' ? 'Embedded' : 'Local LRC',
      );
      if (!mounted) return;
    }

    final selectedVersion = await showLyricsTimelineDialog(
      context,
      cacheKey: currentSong.path,
      currentLyrics: displayPlainLyrics,
      currentOffsetMillis: currentOffsetMillis,
    );

    if (!mounted || selectedVersion == null) return;

    await _lyricsControllerActions.fillLyricsForCurrentSong(
      selectedVersion.lyrics,
      source: LyricsCacheSource.manualAdjust,
      recordTimeline: false,
    );

    final restoredOffset = Duration(milliseconds: selectedVersion.timelineOffsetMillis);
    await _lyricsControllerActions.updateLyricsTimelineOffsetForCurrentSong(
      restoredOffset,
      recordTimeline: false,
    );

    if (mounted) {
      setState(() {
        _timelineOffsetSeconds = selectedVersion.timelineOffsetMillis / 1000.0;
      });
      showToast(l10n.lyricsRestoredSuccess);
    }
  }

  Future<void> _searchOnlineLyrics() async {
    final currentSong = ref.read(audioCurrentMusicProvider);
    final songTitle = currentSong?.displayName.trim() ?? '';
    if (currentSong == null || songTitle.isEmpty) {
      return;
    }
    final songArtist = currentSong.artist?.trim();
    final songAlbum = currentSong.album?.trim();

    final l10n = AppLocalizations.of(context)!;
    final service = ref.read(lyricsServiceProvider);

    final selectedTrack = await showOnlineLyricsSearchDialog(
      context: context,
      queryTitle: songTitle,
      lyricsService: service,
      queryArtist: songArtist?.isNotEmpty == true ? songArtist : null,
      queryAlbum: songAlbum?.isNotEmpty == true ? songAlbum : null,
      queryDuration: currentSong.durationMillis != null
          ? Duration(milliseconds: currentSong.durationMillis!)
          : null,
      searchTracks: ({
        required String title,
        String? artist,
        String? album,
        String? q,
        CancelToken? cancelToken,
      }) {
        return service.searchTracksByQuery(
          title: title,
          artist: artist,
          album: album,
          q: q,
          cancelToken: cancelToken,
        );
      },
    );

    if (!mounted || selectedTrack == null) return;

    final lyricsText = selectedTrack.syncedLyrics?.trim().isNotEmpty == true
        ? selectedTrack.syncedLyrics!.trim()
        : selectedTrack.plainLyrics?.trim() ?? '';
    if (lyricsText.isEmpty) {
      AppSnackBar.show(context, ref, SnackBar(content: Text(l10n.noMatchingResults)));
      return;
    }

    await _lyricsControllerActions.fillLyricsForCurrentSong(
      lyricsText,
      source: LyricsCacheSource.lrclib,
    );
  }

  String _buildGenerateButtonLabel(
    AppLocalizations l10n,
    LyricsSongTaskState taskState,
  ) {
    final activeLabel = taskState.activeStatusLabel.trim();
    if (activeLabel.isNotEmpty) {
      return activeLabel;
    }

    return taskState.isGenerationBusy
        ? l10n.queueGenerateLyrics
        : l10n.generateLyrics;
  }

  void _scheduleScrollIfNeeded({
    bool force = false,
    bool animate = true,
    List<LyricsDisplayEntry>? displayEntries,
    required List<double> itemCenters,
  }) {
    final currentSong = ref.read(audioCurrentMusicProvider);
    final isGenerating =
          _taskStateForSongPath(currentSong?.path).isStreamingGeneration;
    final List<LyricsDisplayEntry> entries;
    if (displayEntries != null) {
      entries = displayEntries;
    } else {
      final rawLines = _lyricsForDisplay()?.syncedLines ?? const [];
      entries = _displayEntriesFor(
        rawLines,
        hasTimedLyrics: _hasTimedLyrics(rawLines),
      );
    }
    if (entries.isEmpty ||
        !_hasTimedEntries(entries) ||
        (widget.isTransitioning && !force)) {
      return;
    }

    final activeIndex = _scrollTargetLineIndex(
      entries,
      isGenerating: isGenerating,
      allowPreScroll: !force,
    );
    if (activeIndex < 0 || (!force && activeIndex == _lastActiveIndex)) return;

    bool shouldScroll = true;

    final isInitialScroll = _lastActiveIndex == -1;
    if (!force) {
        if (_isFocusMode) {
          _lastActiveIndex = activeIndex;
        } else {
          if (_scrollController.hasClients) {
            final offset = _scrollController.offset;
            final viewportHeight = _scrollController.position.viewportDimension;
            if (activeIndex >= 0 && activeIndex < _currentItemCenters.length && activeIndex < _currentLineHeights.length) {
              final lineTop = _currentItemCenters[activeIndex] - _currentLineHeights[activeIndex] / 2;
              final lineBottom = _currentItemCenters[activeIndex] + _currentLineHeights[activeIndex] / 2;
              final isVisible = lineBottom >= offset - 20.0 && lineTop <= offset + viewportHeight + 20.0;
              final isPlaying = ref.read(audioIsPlayingProvider);
              if (isVisible && isPlaying) {
                if (_activePointers > 0) {
                  shouldScroll = false;
                } else {
                  _lastActiveIndex = activeIndex;
                  _isFocusMode = true;
                  _enteringFocusModeTriggered = true;
                  _lastScrollDelta = 0.0;
                  _scrollTriggerTime = 0;
                }
              } else {
                if (_activePointers == 0) {
                  _lastActiveIndex = activeIndex;
                }
                shouldScroll = false;
              }
            } else {
              if (_activePointers == 0) {
                _lastActiveIndex = activeIndex;
              }
              shouldScroll = false;
            }
          } else {
            if (_activePointers == 0) {
              _lastActiveIndex = activeIndex;
            }
            shouldScroll = false;
          }
        }
      } else {
        if (!_isFocusMode) {
          shouldScroll = false;
        } else {
          _lastActiveIndex = activeIndex;
        }
      }

    if (!shouldScroll) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      if (kDebugMode) {
        final currentOffset = _scrollController.offset;
        final viewportHeight = _scrollController.position.viewportDimension;
        final bottomPadding = MediaQuery.paddingOf(context).bottom;
        final bottomSpacers =
            widget.bottomSpacerHeight + widget.bottomTabBarHeight + bottomPadding;
        final isPortrait = MediaQuery.orientationOf(context) == Orientation.portrait;
        final fadeAsymmetryShift = isPortrait ? 15.0 : 0.0;
        final visibleCenter = (viewportHeight - bottomSpacers) / 2 - fadeAsymmetryShift;
        final targetCenter =
            activeIndex >= 0 && activeIndex < itemCenters.length
            ? itemCenters[activeIndex]
            : double.nan;
        debugPrint(
          '[LyricsPanel] scheduleScroll '
          'force=$force animate=$animate '
          'activeIndex=$activeIndex '
          'currentOffset=${currentOffset.toStringAsFixed(1)} '
          'viewport=${viewportHeight.toStringAsFixed(1)} '
          'visibleCenter=${visibleCenter.toStringAsFixed(1)} '
          'targetCenter=${targetCenter.toStringAsFixed(1)}',
        );
      }
      _scrollToLineIndex(
        activeIndex,
        animate: animate && !isInitialScroll,
        itemCenters: itemCenters,
        isInitialScroll: isInitialScroll,
      );
    });
  }

  void _attachScrollActivityListener() {
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;
    if (identical(_attachedScrollPosition, position)) {
      return;
    }

    _detachScrollActivityListener();
    _attachedScrollPosition = position;
    position.isScrollingNotifier.addListener(_handleScrollActivityChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !identical(_attachedScrollPosition, position)) return;
      _syncScrollAnimatingProvider(position.isScrollingNotifier.value);
      if (!position.isScrollingNotifier.value) {
        unawaited(
          _lyricsControllerActions.flushPendingLyricsTranslationUpdates(),
        );
      }
    });
  }

  void _detachScrollActivityListener() {
    final position = _attachedScrollPosition;
    if (position == null) return;
    position.isScrollingNotifier.removeListener(_handleScrollActivityChanged);
    _attachedScrollPosition = null;
    _syncScrollAnimatingProvider(false);
  }

  void _handleScrollActivityChanged() {
    final position = _attachedScrollPosition;
    if (position == null) return;

    final isScrolling = position.isScrollingNotifier.value;
    _syncScrollAnimatingProvider(isScrolling);
    if (!isScrolling) {
      unawaited(
        _lyricsControllerActions.flushPendingLyricsTranslationUpdates(),
      );
    }
  }

  void _syncScrollAnimatingProvider(bool isScrolling) {
    if (!mounted) return;
    Future.microtask(() {
      if (!mounted) return;
      ref
          .read(lyricsPanelScrollAnimatingProvider.notifier)
          .setScrolling(isScrolling);
    });
  }

  void _reportActiveLyricTopOffset({
    required int activeIndex,
    required bool hasTimedLyrics,
    required List<double> lineHeights,
    required List<double> itemCenters,
  }) {
    final callback = widget.onActiveLyricTopChanged;
    if (callback == null) return;
    if (!hasTimedLyrics || !_scrollController.hasClients) {
      if (_lastReportedActiveLyricTopOffset != null) {
        _lastReportedActiveLyricTopOffset = null;
        callback(null);
      }
      return;
    }

    final topOffset = calculateLyricTopOffsetFromPanelTop(
      lineHeights: lineHeights,
      lineCenters: itemCenters,
      lineIndex: activeIndex,
      scrollOffset: _scrollController.offset,
      scale: 1.0,
    );

    if (_lastReportedActiveLyricTopOffset == topOffset) {
      return;
    }

    _lastReportedActiveLyricTopOffset = topOffset;
    callback(topOffset);
  }

  void _handleLyricsLayoutRevisionChanged({
    required int layoutRevision,
    required bool hasTimedLyrics,
    required List<LyricsDisplayEntry> displayEntries,
    required List<double> itemCenters,
    bool isGenerating = false,
    bool isTranslating = false,
  }) {
    if (layoutRevision == _lastLayoutRevision) {
      return;
    }

    _lastLayoutRevision = layoutRevision;
    if (!hasTimedLyrics) return;

    if (isGenerating || isTranslating) {
      _scheduleScrollIfNeeded(
        force: false,
        animate: true,
        displayEntries: displayEntries,
        itemCenters: itemCenters,
      );
    } else {
      _scheduleScrollIfNeeded(
        force: true,
        animate: false,
        displayEntries: displayEntries,
        itemCenters: itemCenters,
      );
    }
  }

  void _scrollToLineIndex(
    int index, {
    required bool animate,
    required List<double> itemCenters,
    bool isInitialScroll = false,
  }) {
    if (!_scrollController.hasClients) return;
    if (index < 0 || index >= itemCenters.length) return;

    final viewportHeight = _scrollController.position.viewportDimension;
    if (!viewportHeight.isFinite || viewportHeight <= 0) return;

    final maxExtent = _scrollController.position.maxScrollExtent;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final bottomSpacers = widget.bottomSpacerHeight + widget.bottomTabBarHeight + bottomPadding;
    final isSmallWin = PlaybackPageUiTuning.isSmallWindowModeActive(
      isSmallWindowMode: ref.read(settingsServiceProvider).isSmallWindowMode,
    );
    final isPortrait = (MediaQuery.orientationOf(context) == Orientation.portrait) || isSmallWin;
    // 考虑上下渐变区域不对称带来的视觉中心偏移 (15.0) 以及安全区域遮挡
    final fadeAsymmetryShift = isPortrait ? 15.0 : 0.0;
    // 计算可见区域的中心（避开底部遮挡/渐变区/安全区）
    final visibleCenter = (viewportHeight - bottomSpacers) / 2 - fadeAsymmetryShift;

    final double target;
    if (index < _currentLineHeights.length) {
      final topOfLine = itemCenters[index] - _currentLineHeights[index] / 2;
      final fontScale = _lastMeasuredFontScale ?? _lastBuiltFontScale ?? 1.0;
      final offset = PlaybackPageUiTuning.appleLyricsScrollOffset(
        fontScale,
        isSmallWin: isSmallWin,
      );
      target = math.max(0.0, math.min(topOfLine - offset, maxExtent));
    } else {
      final targetCenter = itemCenters[index];
      target = math.max(
        0.0,
        math.min(targetCenter - visibleCenter, maxExtent),
      );
    }

    final currentOffset = _scrollController.offset;
    if ((target - currentOffset).abs() < 1.0) {
      return;
    }
    if (kDebugMode) {
      // debugPrint(
      //   '[LyricsPanel] scrollToLine '
      //   'index=$index '
      //   'targetCenter=${targetCenter.toStringAsFixed(1)} '
      //   'visibleCenter=${visibleCenter.toStringAsFixed(1)} '
      //   'currentOffset=${_scrollController.offset.toStringAsFixed(1)} '
      //   'targetOffset=${target.toStringAsFixed(1)} '
      //   'delta=${(target - _scrollController.offset).toStringAsFixed(1)}',
      // );
    }

    if (animate) {
      final currentSong = ref.read(audioCurrentMusicProvider);
      final isGenerating =
          _taskStateForSongPath(currentSong?.path).isStreamingGeneration;
      if (_isFocusMode && !isGenerating) {
        final delta = target - currentOffset;
        final isEntering = _enteringFocusModeTriggered;
        final maxDelta = isEntering
            ? math.max(1500.0, viewportHeight * 1.5)
            : math.max(800.0, viewportHeight * 0.9);
        final bool isBigJump = delta.abs() > maxDelta || isInitialScroll;
        final triggerTime = DateTime.now().millisecondsSinceEpoch;
        if (kDebugMode) {
          debugPrint(
            '[LyricJitter][scrollToLine] index=$index '
            'from=${currentOffset.toStringAsFixed(2)} '
            'to=${target.toStringAsFixed(2)} '
            'delta=${delta.toStringAsFixed(2)} '
            'isInitial=$isInitialScroll isBigJump=$isBigJump '
            'isEntering=$isEntering trigger=$triggerTime',
          );
        }
        _scrollController.jumpTo(target);
        _enteringFocusModeTriggered = false;
        final firstVisible = _findClosestLineIndex(target, itemCenters);
        if (mounted) {
          setState(() {
            if (widget.isTransitioning || isInitialScroll || isBigJump) {
              _lastScrollDelta = 0.0;
              _scrollTriggerTime = 0;
              _scrollAnchorIndex = index;
            } else {
              _lastScrollDelta = delta;
              _scrollTriggerTime = triggerTime;
              _scrollAnchorIndex = index;
            }
            _isEnteringFocusMode = isEntering;
            _firstVisibleIndex = firstVisible;
          });
        }
      } else {
        unawaited(
          _scrollController.animateTo(
            target,
            duration: Duration(milliseconds: isGenerating ? 400 : 260),
            curve: Curves.easeOutCubic,
          ),
        );
      }
    } else {
      if (mounted) {
        setState(() {
          _lastScrollDelta = 0.0;
          _scrollTriggerTime = 0;
        });
      }
      _scrollController.jumpTo(target);
    }
  }

  void _handleLineTapped(int index, List<LyricsDisplayEntry> displayEntries) {
    if (index < 0 || index >= displayEntries.length) return;
    final entry = displayEntries[index];
    if (entry.isInterlude) return;
    final line = entry.line!;
    if (line.isTimed) {
      final targetPosition = _audioSeekPositionForLyricTimestamp(line.timestamp);
      unawaited(ref.read(audioServiceProvider).seek(targetPosition));
      setState(() {
        _isFocusMode = true;
        _enteringFocusModeTriggered = true;
        _lastScrollDelta = 0.0;
        _scrollTriggerTime = 0;
        _overrideActiveIndex = index;
        _seekTargetTimestamp = targetPosition;
        _seekSetTime = DateTime.now();
      });
      _scheduleScrollIfNeeded(
        force: true,
        displayEntries: displayEntries,
        itemCenters: _currentItemCenters,
      );
    }
  }

  int _scrollTargetLineIndex(
    List<LyricsDisplayEntry> displayEntries, {
    bool isGenerating = false,
    bool allowPreScroll = false,
  }) {
    final baseIndex = _activeLineIndex(
      displayEntries,
      isGenerating: isGenerating,
    );
    if (baseIndex < 0 ||
        !allowPreScroll ||
        !_isFocusMode ||
        isGenerating ||
        _overrideActiveIndex != null) {
      return baseIndex;
    }
    if (!ref.read(audioIsPlayingProvider)) {
      return baseIndex;
    }

    final leadMs = math.max(
      0,
      _adjustedPositionMilliseconds +
          PlaybackPageUiTuning.appleLyricsPreScrollLeadMs,
    );
    int low = baseIndex;
    int high = displayEntries.length - 1;
    int leadIndex = baseIndex;
    while (low <= high) {
      final mid = (low + high) >> 1;
      if (displayEntries[mid].timestampMs <= leadMs) {
        leadIndex = mid;
        low = mid + 1;
      } else {
        high = mid - 1;
      }
    }
    return leadIndex;
  }

  int _activeLineIndex(
    List<LyricsDisplayEntry> displayEntries, {
    bool isGenerating = false,
  }) {
    if (displayEntries.isEmpty || !_hasTimedEntries(displayEntries)) return -1;

    final current = math.max(
      0,
      _adjustedPositionMilliseconds,
    );

    if (isGenerating) {
      final lastTimedEntry = displayEntries.lastWhere(
        (e) => e.isInterlude || (e.line?.isTimed ?? false),
        orElse: () => displayEntries.last,
      );
      if (lastTimedEntry.timestampMs < current) {
        return -1;
      }
    }

    int calculateNormal() {
      int low = 0;
      int high = displayEntries.length - 1;
      int answer = 0;

      while (low <= high) {
        final mid = (low + high) >> 1;
        final midMs = displayEntries[mid].timestampMs;
        if (midMs <= current) {
          answer = mid;
          low = mid + 1;
        } else {
          high = mid - 1;
        }
      }
      return answer;
    }

    final normalIndex = calculateNormal();
    final overrideIdx = _overrideActiveIndex;
    final targetTs = _seekTargetTimestamp;

    if (overrideIdx != null && targetTs != null) {
      final timeSinceSeek = DateTime.now().difference(_seekSetTime);
      final isBeforeTarget = widget.position < targetTs;
      final diff = (widget.position - targetTs).abs();
      // If audio position landed slightly before targetTs (common decoder seek jitter, e.g. -50ms),
      // keep the seek target line active until position reaches targetTs or moves past.
      if (isBeforeTarget &&
          diff < const Duration(milliseconds: 400) &&
          timeSinceSeek < const Duration(seconds: 2)) {
        return overrideIdx;
      }
      if (diff < const Duration(milliseconds: 800) ||
          timeSinceSeek > const Duration(seconds: 2)) {
        _overrideActiveIndex = null;
        _seekTargetTimestamp = null;
        return normalIndex;
      } else {
        return overrideIdx;
      }
    }

    return normalIndex;
  }

  bool _hasTimedEntries(List<LyricsDisplayEntry> displayEntries) {
    return displayEntries.any(
      (entry) => entry.isInterlude || (entry.line?.isTimed ?? false),
    );
  }

  bool _hasTimedLyrics(List<LyricLine> displayLines) {
    return displayLines.any((line) => line.isTimed);
  }

  /// 复制译文对话框：普通复制与带时间戳复制。
  /// 译文行与主歌词行按索引对齐，空译文行保留占位以对齐时间轴。
  Future<void> _copyTranslationViaDialog(
    BuildContext context, {
    required MusicLyricTranslation translation,
    required List<LyricLine> displayLines,
  }) async {
    if (!context.mounted) return;
    final mode = await showCopyTranslationDialog(
      context,
      hasTimedLyrics: _hasTimedLyrics(displayLines),
    );
    if (!context.mounted || mode == null) return;

    final l10n = AppLocalizations.of(context)!;
    final translatedLines = translation.translatedLines;
    final copyText = translatedLines.isNotEmpty
        ? (mode == CopyTranslationMode.withTimestamps
              ? List<String>.generate(translatedLines.length, (i) {
                  final line = i < displayLines.length ? displayLines[i] : null;
                  if (line == null || !line.isTimed) return translatedLines[i];
                  return '[${LrcUtils.formatLrcTimestamp(line.timestamp)}]${translatedLines[i]}';
                }).join('\n').trim()
              : translatedLines.join('\n').trim())
        : translation.translatedText.trim();
    await Clipboard.setData(ClipboardData(text: copyText));
    showToast(l10n.translationCopiedToClipboard);
  }

  int get _adjustedPositionMilliseconds {
    return widget.position.inMilliseconds - _timelineOffsetMilliseconds;
  }

  int get _timelineOffsetMilliseconds {
    return (_timelineOffsetSeconds * 1000).round();
  }

  double _timelineOffsetToSeconds(Duration? offset) {
    final seconds = (offset?.inMilliseconds ?? 0) / 1000.0;
    return normalizeTimelineOffsetSeconds(seconds);
  }


  Future<void> _showTimelineAdjustmentPanel(
    List<LyricLine> displayLines,
  ) async {
    if (!_hasTimedLyrics(displayLines)) return;

    Future<void> commitOffset(double value) async {
      final normalized = normalizeTimelineOffsetSeconds(value);
      if (!mounted) return;
      if (_timelineOffsetSeconds != normalized) {
        setState(() {
          _timelineOffsetSeconds = normalized;
        });
      }
      await _lyricsControllerActions.updateLyricsTimelineOffsetForCurrentSong(
        Duration(milliseconds: (normalized * 1000).round()),
      );
    }

    await showTimelineAdjustmentDialog(
      context,
      initialTimelineOffsetSeconds: _timelineOffsetSeconds,
      onPreviewChanged: (timelineOffsetSeconds) {
        if (!mounted) return;
        if (_timelineOffsetSeconds == timelineOffsetSeconds) {
          return;
        }
        setState(() {
          _timelineOffsetSeconds = timelineOffsetSeconds;
        });
      },
      onCommit: (timelineOffset) async {
        await commitOffset(timelineOffset.inMilliseconds / 1000.0);
      },
      onApplyToLyrics: (timelineOffset) async {
        final applied = await _lyricsControllerActions
            .applyTimelineOffsetToLyricsForCurrentSong(timelineOffset);
        if (!applied || !mounted) return;
        setState(() {
          _timelineOffsetSeconds = 0.0;
        });
        showToast(AppLocalizations.of(context)!.timelineAppliedToLyrics);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final lyricsState = ref.watch(lyricsControllerProvider);
    final currentSong = ref.watch(audioCurrentMusicProvider);
    final currentSongTaskState = _taskStateForSongPath(currentSong?.path);
    ref.watch(
      settingsServiceProvider.select((settings) => settings.lyricsStyle),
    );
    final isSmallWin = ref.watch(
      settingsServiceProvider.select((settings) => settings.isSmallWindowMode),
    );
    final displayLyrics = _lyricsForDisplay();
    final displayLines = displayLyrics?.syncedLines ?? const [];
    final displayPlainLyrics = displayLyrics?.plainText ?? '';
    final layoutRevision = ref.watch(lyricsLayoutRevisionProvider);
    final bool isLowMidEnd = ref.watch(isLowMidEndDeviceProvider);
    final hasRenderableLyrics =
        lyricsState.hasLyrics &&
        displayLyrics != null &&
        (displayLyrics.syncedLines.isNotEmpty ||
            displayLyrics.plainText.trim().isNotEmpty);
    final hasCurrentSong = currentSong != null;
    _logLyricsContentChangeIfNeeded(
      currentSong: currentSong,
      displayLyrics: displayLyrics,
      displayLines: displayLines,
      displayPlainLyrics: displayPlainLyrics,
      hasRenderableLyrics: hasRenderableLyrics,
    );
    final accent = widget.accentColor ?? Theme.of(context).colorScheme.primary;
    final lyrics = displayLyrics;
    // 行内译文与行高测量必须用同一个判定：这里就地按唯一入口算好再传下去，
    // 视图层不允许自己从 `state.lyricsTranslationLanguageCode` 重新推导。
    final effectiveTranslationLanguage = ref
        .read(lyricsControllerProvider.notifier)
        .effectiveTranslationLanguageFor(lyrics);
    final hasTimedLyrics = _hasTimedLyrics(displayLines);
    final isGenerating = currentSongTaskState.isStreamingGeneration;
    final isTranslating = currentSongTaskState.isTranslationBusy;
    final userFontScale = ref.watch(
      settingsServiceProvider.select((settings) => settings.lyricsFontScale),
    );
    final lyricsFont = ref.watch(
      settingsServiceProvider.select((settings) => settings.lyricsFontFamily),
    );
    final lyricsLatinFont = ref.watch(
      settingsServiceProvider.select((settings) => settings.lyricsLatinFontFamily),
    );
    final lyricsCjkFont = ref.watch(
      settingsServiceProvider.select((settings) => settings.lyricsCjkFontFamily),
    );
    final showLyricsTranslation = ref.watch(
      settingsServiceProvider.select((settings) => settings.showLyricsTranslation),
    );
    final showLyricsWordByWord = ref.watch(
      settingsServiceProvider.select((settings) => settings.showLyricsWordByWord),
    );
    final isBlurEffectEnabled = ref.watch(isBlurEffectEnabledProvider);
    final isLyricsBlurEffectEnabled = ref.watch(
      isLyricsBlurEffectEnabledProvider,
    );
    final isLyricsBlurEnabled =
        isBlurEffectEnabled && isLyricsBlurEffectEnabled;
    final textColor = widget.textColor ?? Colors.white;
    final secondaryTextColor =
        widget.secondaryTextColor ?? textColor.withValues(alpha: PlaybackPageUiTuning.appleLyricsInactiveOpacity);

    if (!hasRenderableLyrics) {
      final canGenerateLyrics = shouldShowGenerateLyricsButton(
        hasCurrentSong: hasCurrentSong,
      );
      return LyricsPanelEmptyState(
        accentColor: accent,
        textColor: textColor,
        isLoading: lyricsState.isLyricsLoading,
        isGenerating: currentSongTaskState.isGenerationBusy,
        canGenerateLyrics: canGenerateLyrics,
        generateButtonLabel: _buildGenerateButtonLabel(
          l10n,
          currentSongTaskState,
        ),
        bottomSpacerHeight: widget.bottomSpacerHeight,
        bottomTabBarHeight: widget.bottomTabBarHeight,
        onGeneratePressed: () async {
          if (!await checkProGate(context, ref, feature: ProFeature.aiLyrics)) {
            return;
          }
          if (!context.mounted || !mounted) return;
          if (await _ensureLyricsApiKey()) {
            if (!mounted || !context.mounted) return;
            if (!await _ensureRecommendedGenerationModel()) return;
            final errorMessage = await _lyricsControllerActions
                .generateLyricsForCurrentSong();
            if (errorMessage != null) {
              _showGenerationErrorSnack(errorMessage);
            }
          }
        },
        onContextMenu: (position) {
          _showContextMenu(
            context,
            position,
            lyricsState: lyricsState,
            taskState: currentSongTaskState,
            displayLines: displayLines,
            displayPlainLyrics: displayPlainLyrics,
            hasCurrentSong: hasCurrentSong,
            lyricsFontScale: userFontScale,
            requeryOnly: true,
          );
        },
      );
    }

    final renderedLines = hasTimedLyrics
        ? displayLines
        : _plainLyricsLines(displayPlainLyrics);

    return LayoutBuilder(
      builder: (context, constraints) {
        final double screenWidth = MediaQuery.sizeOf(context).width;
        final isPortrait = (MediaQuery.orientationOf(context) == Orientation.portrait) || isSmallWin;
        final double panelWidth = constraints.maxWidth;

        // 面板被压得过窄（窗口很窄时右侧队列抽屉展开、转场中间态等）：直接不绘制。
        // 否则 0 宽排版会把每行歌词折成多行，行高/锚点爆炸（曾出现 offset 跳到 33602），
        // 并让行内 SizedBox 拿到负宽度触发「negative minimum width」断言。
        if (panelWidth < 48.0) {
          return const SizedBox.shrink();
        }

        // Base scale based on screen width/resolution
        double baseScale;
        if (screenWidth <= PlaybackPageUiTuning.lyricsBaseScaleSmallScreenWidth) {
          baseScale = PlaybackPageUiTuning.lyricsMaxBaseScale;
        } else if (screenWidth >= PlaybackPageUiTuning.lyricsBaseScaleLargeScreenWidth) {
          baseScale = PlaybackPageUiTuning.lyricsMinBaseScale;
        } else {
          baseScale = PlaybackPageUiTuning.lyricsMaxBaseScale -
              (screenWidth - PlaybackPageUiTuning.lyricsBaseScaleSmallScreenWidth) *
                  (PlaybackPageUiTuning.lyricsMaxBaseScale - PlaybackPageUiTuning.lyricsMinBaseScale) /
                  (PlaybackPageUiTuning.lyricsBaseScaleLargeScreenWidth - PlaybackPageUiTuning.lyricsBaseScaleSmallScreenWidth);
        }

        // Panel width factor: larger width -> larger font
        final double appleClamp = isPortrait
            ? PlaybackPageUiTuning.appleLyricsMaxWidthClamp
            : PlaybackPageUiTuning.appleLyricsLandscapeMaxWidthClamp;
        final double effectivePanelWidth = panelWidth.clamp(0.0, appleClamp);

        final double panelWidthFactor = effectivePanelWidth >= PlaybackPageUiTuning.lyricsPanelWidthReference
            ? 1.0 + (effectivePanelWidth - PlaybackPageUiTuning.lyricsPanelWidthReference) *
                    PlaybackPageUiTuning.lyricsPanelWidthGrowFactor
            : 1.0 - (PlaybackPageUiTuning.lyricsPanelWidthReference - effectivePanelWidth) *
                    PlaybackPageUiTuning.lyricsPanelWidthShrinkFactor;

        // Clamp the base adaptive scale (baseScale * panelWidthFactor) before multiplying by userFontScale,
        final double minScaleLimit = (isPortrait || isSmallWin)
            ? PlaybackPageUiTuning.lyricsMinFontScale
            : SettingsService.minLyricsFontScale;
        double baseAdaptiveScale = (baseScale * panelWidthFactor).clamp(
          minScaleLimit,
          PlaybackPageUiTuning.lyricsMaxFontScale,
        );

        // Adapt for high resolution screens in Apple lyrics mode, scaling up smoothly
        double effectiveMaxFontScale = PlaybackPageUiTuning.lyricsMaxFontScale;
        double effectiveMinFontScale = SettingsService.minLyricsFontScale;
        if (screenWidth > PlaybackPageUiTuning.appleLyricsBaseScreenWidth) {
          final double highResFactor = 1.0 +
              (screenWidth - PlaybackPageUiTuning.appleLyricsBaseScreenWidth) *
                  PlaybackPageUiTuning.appleLyricsHighResSlope;
          baseAdaptiveScale *= highResFactor;
          effectiveMaxFontScale *= highResFactor;
        }

        // Apply portrait / tablet adjustments
        if (isPortrait) {
          if (screenWidth >= 600) {
            baseAdaptiveScale *= 1.5;
            effectiveMaxFontScale *= 1.5;
          } else {
            baseAdaptiveScale *= 1.2;
            effectiveMaxFontScale *= 1.2;
          }
        }

        // Apply height-aware landscape scale factor for Apple-style lyrics
        // so compact phone landscape keeps comfortable sizing while tablet/desktop
        // smoothly reaches the full 1.5 * 1.1 = 1.65 factor.
        if (!isPortrait) {
          final double screenHeight = MediaQuery.sizeOf(context).height;
          final double landscapeFactor =
              PlaybackPageUiTuning.appleLyricsLandscapeScaleFactor(
            screenHeight,
            isSmallWin: isSmallWin,
          );
          final double landscapeMinFactor =
              PlaybackPageUiTuning.appleLyricsLandscapeMinScaleFactor(
            screenHeight,
            isSmallWin: isSmallWin,
          );
          baseAdaptiveScale *= landscapeFactor;
          effectiveMaxFontScale *= landscapeFactor;
          effectiveMinFontScale *= landscapeMinFactor;
        }

        const double defaultScaleMultiplier =
            SettingsService.lyricsFontScaleBaseMultiplier;
        final double calculatedFontScale =
            (baseAdaptiveScale * userFontScale * defaultScaleMultiplier).clamp(
          effectiveMinFontScale * defaultScaleMultiplier,
          effectiveMaxFontScale * defaultScaleMultiplier,
        );

        final displayEntries = _displayEntriesFor(
          renderedLines,
          hasTimedLyrics: hasTimedLyrics,
        );

        final lineMetrics = _measureLineMetrics(
          entries: displayEntries,
          lyrics: lyrics,
          maxWidth: constraints.maxWidth,
          lyricsFontScale: calculatedFontScale,
          hasTimedLyrics: hasTimedLyrics,
          context: context,
        );
        final lineHeights = lineMetrics.heights;
        final itemCenters = lineMetrics.itemCenters;
        final anchorCenters = lineMetrics.anchorCenters;
        _currentLineHeights = lineHeights;
        _currentItemCenters = itemCenters;

        final activeIndex = hasTimedLyrics
            ? _activeLineIndex(displayEntries, isGenerating: isGenerating)
            : -1;

        // --- SCROLL JITTER MITIGATION ---
        if (_scrollController.hasClients &&
            _oldItemCenters != null &&
            _oldLineHeights != null &&
            _oldItemCenters!.isNotEmpty &&
            itemCenters.isNotEmpty) {
          final currentOffset = _scrollController.offset;
          final double topPadding = PlaybackPageUiTuning.appleLyricsTopPadding(
            calculatedFontScale,
            isSmallWin: isSmallWin,
          );
          final viewportTopInColumn = math.max(0.0, currentOffset - topPadding);
          final int k;
          if (_isFocusMode &&
              activeIndex >= 0 &&
              activeIndex < itemCenters.length &&
              activeIndex < _oldItemCenters!.length) {
            k = activeIndex;
          } else {
            int candidate = 0;
            for (int i = 0;
                i < _oldItemCenters!.length && i < _oldLineHeights!.length;
                i++) {
              final bottom = _oldItemCenters![i] + _oldLineHeights![i] / 2;
              if (bottom > viewportTopInColumn) {
                candidate = i;
                break;
              }
            }
            k = candidate;
          }
          if (k >= 0 &&
              k < _oldItemCenters!.length &&
              k < itemCenters.length &&
              k < _oldLineHeights!.length &&
              k < lineHeights.length) {
            final oldTop = _oldItemCenters![k] - _oldLineHeights![k] / 2;
            final newTop = itemCenters[k] - lineHeights[k] / 2;
            final delta = newTop - oldTop;
            if (delta.abs() > 0.01) {
              final newOffset = currentOffset + delta;
              if (kDebugMode) {
                debugPrint(
                  '[LyricJitter][correctPixels] k=$k activeIndex=$activeIndex '
                  'from=${currentOffset.toStringAsFixed(2)} '
                  'to=${newOffset.toStringAsFixed(2)} '
                  'delta=${delta.toStringAsFixed(2)}',
                );
              }
              _scrollController.position.correctPixels(newOffset);
            }
          }
        }
        _oldItemCenters = itemCenters;
        _oldLineHeights = lineHeights;
        // ---------------------------------

        _attachScrollActivityListener();

        final layoutRevisionChanged = layoutRevision != _lastLayoutRevision;
        _logLyricsDebug(
          displayLines: displayLines,
          activeIndex: activeIndex,
          hasTimedLyrics: hasTimedLyrics,
        );
        if (hasTimedLyrics) {
          if (layoutRevisionChanged) {
            if (kDebugMode) {
              _logLayoutMetrics(
                displayEntries: displayEntries,
                lyrics: lyrics,
                lineHeights: lineHeights,
                itemCenters: itemCenters,
                anchorCenters: anchorCenters,
                activeIndex: activeIndex,
                viewportHeight: constraints.maxHeight,
              );
            }
            _handleLyricsLayoutRevisionChanged(
              layoutRevision: layoutRevision,
              hasTimedLyrics: hasTimedLyrics,
              displayEntries: displayEntries,
              itemCenters: itemCenters,
              isGenerating: isGenerating,
              isTranslating: isTranslating,
            );
          } else {
            final bool transitionEnded =
                _lastBuiltIsTransitioning == true && widget.isTransitioning == false;
            final bool generationJustFinished =
                _lastBuiltIsGenerating == true && !isGenerating;
            final bool displayLinesChanged =
                _lastBuiltDisplayLines != null && !listEquals(_lastBuiltDisplayLines, displayLines);
            final bool songChanged = _lastBuiltCurrentSong != null &&
                _lastBuiltCurrentSong?.path != currentSong?.path;

            final bool forceScroll = transitionEnded ||
                generationJustFinished ||
                (displayLinesChanged && !isGenerating) ||
                songChanged;
            if (generationJustFinished ||
                (displayLinesChanged && !isGenerating) ||
                songChanged) {
              _lastActiveIndex = -1;
              _lastScrollDelta = 0.0;
              _scrollTriggerTime = 0;
            }

            _scheduleScrollIfNeeded(
              force: forceScroll,
              animate: !transitionEnded && !songChanged && (!displayLinesChanged || isGenerating),
              displayEntries: displayEntries,
              itemCenters: itemCenters,
            );
          }
        }
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          _reportActiveLyricTopOffset(
            activeIndex: activeIndex,
            hasTimedLyrics: hasTimedLyrics,
            lineHeights: lineHeights,
            itemCenters: itemCenters,
          );
        });

        final bool isTranslationAppearing =
            (_lastBuiltIsTranslating == true && !isTranslating) ||
            (_lastBuiltShowTranslation == false && showLyricsTranslation);

        final bool needsRebuild = _cachedLyricsView == null ||
            isTranslationAppearing ||
            activeIndex != _lastBuiltActiveIndex ||
            displayLines != _lastBuiltDisplayLines ||
            constraints.maxWidth != _lastBuiltMaxWidth ||
            constraints.maxHeight != _lastBuiltMaxHeight ||
            calculatedFontScale != _lastBuiltFontScale ||
            textColor != _lastBuiltTextColor ||
            secondaryTextColor != _lastBuiltSecondaryTextColor ||
            lyricsState != _lastBuiltLyricsState ||
            effectiveTranslationLanguage !=
                _lastBuiltEffectiveTranslationLanguage ||
            currentSong != _lastBuiltCurrentSong ||
            _isFocusMode != _lastBuiltIsFocusMode ||
            _scrollTriggerTime != _lastBuiltScrollTriggerTime ||
            _scrollAnchorIndex != _lastBuiltScrollAnchorIndex ||
            _isEnteringFocusMode != _lastBuiltIsEnteringFocusMode ||
            _firstVisibleIndex != _lastBuiltFirstVisibleIndex ||
            isSmallWin != _lastBuiltIsSmallWin ||
            isGenerating != _lastBuiltIsGenerating ||
            isTranslating != _lastBuiltIsTranslating ||
            widget.isTransitioning != _lastBuiltIsTransitioning ||
            isLowMidEnd != _lastBuiltIsLowMidEnd ||
            lyricsFont != _lastBuiltLyricsFont ||
            lyricsLatinFont != _lastBuiltLatinFont ||
            lyricsCjkFont != _lastBuiltCjkFont ||
            widget.bottomSpacerHeight != _lastBuiltBottomSpacerHeight ||
            widget.bottomTabBarHeight != _lastBuiltBottomTabBarHeight ||
            widget.bottomReserveBase != _lastBuiltBottomReserveBase ||
            widget.bottomReserveProgress != _lastBuiltBottomReserveProgress ||
            widget.bottomReserveDelta != _lastBuiltBottomReserveDelta ||
            showLyricsTranslation != _lastBuiltShowTranslation ||
            showLyricsWordByWord != _lastBuiltShowWordByWord ||
            _timelineOffsetMilliseconds != _lastBuiltTimelineOffsetMs ||
            isLyricsBlurEnabled != _lastBuiltIsBlurEnabled ||
            layoutRevision != _lastBuiltLayoutRevision ||
            lyrics != _lastBuiltLyrics;

        if (needsRebuild) {
          _lastBuiltActiveIndex = activeIndex;
          _lastBuiltDisplayLines = displayLines;
          _lastBuiltMaxWidth = constraints.maxWidth;
          _lastBuiltMaxHeight = constraints.maxHeight;
          _lastBuiltFontScale = calculatedFontScale;
          _lastBuiltTextColor = textColor;
          _lastBuiltSecondaryTextColor = secondaryTextColor;
          _lastBuiltLyricsState = lyricsState;
          _lastBuiltEffectiveTranslationLanguage = effectiveTranslationLanguage;
          _lastBuiltCurrentSong = currentSong;
          _lastBuiltIsFocusMode = _isFocusMode;
          _lastBuiltScrollTriggerTime = _scrollTriggerTime;
          _lastBuiltScrollAnchorIndex = _scrollAnchorIndex;
          _lastBuiltIsEnteringFocusMode = _isEnteringFocusMode;
          _lastBuiltFirstVisibleIndex = _firstVisibleIndex;
          _lastBuiltIsSmallWin = isSmallWin;
          _lastBuiltIsGenerating = isGenerating;
          _lastBuiltIsTranslating = isTranslating;
          _lastBuiltIsTransitioning = widget.isTransitioning;
          _lastBuiltIsLowMidEnd = isLowMidEnd;
          _lastBuiltLyricsFont = lyricsFont;
          _lastBuiltLatinFont = lyricsLatinFont;
          _lastBuiltCjkFont = lyricsCjkFont;
          _lastBuiltBottomSpacerHeight = widget.bottomSpacerHeight;
          _lastBuiltBottomTabBarHeight = widget.bottomTabBarHeight;
          _lastBuiltBottomReserveBase = widget.bottomReserveBase;
          _lastBuiltBottomReserveProgress = widget.bottomReserveProgress;
          _lastBuiltBottomReserveDelta = widget.bottomReserveDelta;
          _lastBuiltShowTranslation = showLyricsTranslation;
          _lastBuiltShowWordByWord = showLyricsWordByWord;
          _lastBuiltTimelineOffsetMs = _timelineOffsetMilliseconds;
          _lastBuiltIsBlurEnabled = isLyricsBlurEnabled;
          _lastBuiltLayoutRevision = layoutRevision;
          _lastBuiltLyrics = lyrics;

          _cachedLyricsView = LyricsPanelTimedLyricsView(
            lyrics: lyrics,
            effectiveTranslationLanguage: effectiveTranslationLanguage,
            displayLines: renderedLines,
            displayEntries: displayEntries,
            timelineOffsetMs: _timelineOffsetMilliseconds,
            lineHeights: lineHeights,
            hasTimedLyrics: hasTimedLyrics,
            activeIndex: activeIndex,
            lyricsFontScale: calculatedFontScale,
            lyricsFontFamily: lyricsFont,
            latinFontFamily: lyricsLatinFont,
            cjkFontFamily: lyricsCjkFont,
            showTranslation: showLyricsTranslation,
            showWordByWord: showLyricsWordByWord,
            isBlurEnabled: isLyricsBlurEnabled,
            textColor: textColor,
            secondaryTextColor: secondaryTextColor,
            scrollController: _scrollController,
            scrollBehavior: _lyricsScrollBehavior(context),
            onContextMenu: (position) {
              _showContextMenu(
                context,
                position,
                lyricsState: lyricsState,
                taskState: currentSongTaskState,
                displayLines: displayLines,
                displayPlainLyrics: displayPlainLyrics,
                hasCurrentSong: hasCurrentSong,
                lyricsFontScale: userFontScale,
              );
            },
            bottomSpacerHeight: widget.bottomSpacerHeight,
            bottomTabBarHeight: widget.bottomTabBarHeight,
            bottomReserveBase: widget.bottomReserveBase,
            bottomReserveProgress: widget.bottomReserveProgress,
            bottomReserveDelta: widget.bottomReserveDelta,
            isFocusMode: _isFocusMode,
            onLineTapped: (index) {
              _handleLineTapped(index, displayEntries);
            },
            scrollDelta: _lastScrollDelta,
            scrollTriggerTime: _scrollTriggerTime,
            scrollAnchorIndex: _scrollAnchorIndex >= 0
                ? _scrollAnchorIndex
                : activeIndex,
            isEnteringFocusMode: _isEnteringFocusMode,
            firstVisibleIndex: _firstVisibleIndex,
            isSmallWin: isSmallWin,
            maxWidth: constraints.maxWidth,
            isGenerating: isGenerating,
            isTranslating: isTranslating,
            isTranslationAppearing: isTranslationAppearing,
            isTransitioning: widget.isTransitioning,
            isLowMidEnd: isLowMidEnd,
          );
        }

        final mainView = _cachedLyricsView!;
        if (hasTimedLyrics) {
          return Listener(
            behavior: HitTestBehavior.translucent,
            onPointerDown: (event) {
              _activePointers++;
            },
            onPointerUp: (event) {
              _activePointers = math.max(0, _activePointers - 1);
              if (_activePointers == 0) {
                _scheduleScrollIfNeeded(
                  displayEntries: displayEntries,
                  itemCenters: itemCenters,
                );
              }
            },
            onPointerCancel: (event) {
              _activePointers = 0;
              _scheduleScrollIfNeeded(
                displayEntries: displayEntries,
                itemCenters: itemCenters,
              );
            },
            child: NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (notification is UserScrollNotification) {
                  if (notification.direction != ScrollDirection.idle) {
                    if (_isFocusMode) {
                      setState(() {
                        _isFocusMode = false;
                        _lastScrollDelta = 0.0;
                        _scrollTriggerTime = 0;
                      });
                    }
                  }
                }
                return false;
              },
              child: mainView,
            ),
          );
        }

        return mainView;
      },
    );
  }

  void _logLyricsDebug({
    required List<LyricLine> displayLines,
    required int activeIndex,
    required bool hasTimedLyrics,
  }) {
    if (!kDebugMode) return;

    final adjustedMs = _adjustedPositionMilliseconds;
    final now = DateTime.now();
    final activeChanged = activeIndex != _lastDebugActiveIndex;
    final positionChanged = (adjustedMs - _lastDebugPositionMs).abs() >= 250;
    final timeElapsed = now.difference(_lastDebugLogAt);
    if (!activeChanged &&
        !positionChanged &&
        timeElapsed < const Duration(seconds: 1)) {
      return;
    }

    _lastDebugActiveIndex = activeIndex;
    _lastDebugPositionMs = adjustedMs;
    _lastDebugLogAt = now;

    // final activeTimestamp =
    //     (hasTimedLyrics &&
    //         activeIndex >= 0 &&
    //         activeIndex < displayLines.length)
    //     ? displayLines[activeIndex].timestamp.inMilliseconds
    //     : -1;
    // final offsetMs = _timelineOffsetMilliseconds;
    // final deltaMs = activeTimestamp >= 0 ? adjustedMs - activeTimestamp : 0;

    // debugPrint(
    //   '[LyricsPanel] pos=${_formatMs(adjustedMs)}ms '
    //   'raw=${_formatMs(widget.position.inMilliseconds)}ms '
    //   'offset=${_formatMs(offsetMs)}ms '
    //   'activeIndex=$activeIndex '
    //   'activeTs=${_formatMs(activeTimestamp)}ms '
    //   'delta=${_formatSignedMs(deltaMs)}ms '
    //   'lines=${displayLines.length}',
    // );
  }

  void _logLayoutMetrics({
    required List<LyricsDisplayEntry> displayEntries,
    required MusicLyric? lyrics,
    required List<double> lineHeights,
    required List<double> itemCenters,
    required List<double> anchorCenters,
    required int activeIndex,
    required double viewportHeight,
  }) {
    if (!kDebugMode) return;
    if (activeIndex < 0 || activeIndex >= displayEntries.length) return;

    final start = math.max(0, activeIndex - 3);
    final end = math.min(displayEntries.length - 1, activeIndex + 3);
    final buffer = StringBuffer();
    for (var i = start; i <= end; i++) {
      final entry = displayEntries[i];
      final translated = entry.originalIndex != null
          ? (lyrics
                  ?.translatedLineAt(
                    entry.originalIndex!,
                    ref
                        .read(lyricsControllerProvider.notifier)
                        .effectiveTranslationLanguageFor(lyrics),
                  )
                  .trim() ??
              '')
          : '';
      buffer.writeln(
        '  idx=$i '
        'h=${lineHeights[i].toStringAsFixed(1)} '
        'itemC=${itemCenters[i].toStringAsFixed(1)} '
        'anchorC=${anchorCenters[i].toStringAsFixed(1)} '
        'transLen=${translated.length} '
        'textLen=${entry.line?.text.length ?? 0}'
        '${entry.isInterlude ? ' [interlude]' : ''}',
      );
    }
    debugPrint(buffer.toString().trimRight());
  }

  // String _formatMs(int value) {
  //   return value.toString();
  // }
  //
  // String _formatSignedMs(int value) {
  //   if (value >= 0) return value.toString();
  //   return '-${value.abs()}';
  // }

  Future<void> _showSelectLyricsSourceDialog(MusicFile song) async {
    final l10n = AppLocalizations.of(context)!;
    final dataFuture = () async {
      final query = await _lyricsControllerActions.buildLyricsQueryForSong(song);
      final cacheKey = query?.cacheKey.trim() ?? '';
      if (cacheKey.isEmpty) {
        return (
          cacheKey: '',
          sources: const <LyricsCacheRecord>[],
          activeSource: LyricsCacheSource.none,
        );
      }

      final sources =
          await _lyricsControllerActions.getAvailableLyricRecords(song);
      final activePreference =
          await _lyricsControllerActions.getSelectedLyricSource(cacheKey);

      // 与 `_syncLyricsCacheWatch` 共用同一个挑选函数：面板实际显示哪条，
      // 弹窗就打勾哪条。此前这里自己遍历一遍顺序表，preference 指向的来源
      // 已不在候选里时会一项都不打勾。
      final activeRecord = pickPreferredLyricsRecord(
        sources,
        preference: activePreference,
      );
      return (
        cacheKey: cacheKey,
        sources: sources,
        activeSource: activeRecord?.source ?? LyricsCacheSource.none,
      );
    }();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        return AlertDialog(
          title: Text(l10n.selectLyricSource),
          content: FutureBuilder<({
            String cacheKey,
            List<LyricsCacheRecord> sources,
            LyricsCacheSource activeSource,
          })>(
            future: dataFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const SizedBox(
                  height: 72,
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              final data = snapshot.data;
              if (data == null || data.cacheKey.isEmpty || data.sources.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    l10n.noLyrics,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                );
              }
              final cacheKey = data.cacheKey;
              final sources = data.sources;
              final activeSource = data.activeSource;

              return SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: sources.map((record) {
                    final isSelected = record.source == activeSource;
                    String title = '';
                    IconData icon;
                    switch (record.source) {
                      case LyricsCacheSource.external:
                        title = l10n.externalLrcFile;
                        icon = AppIcons.pick(
                          AppIcons.fileText,
                          Icons.file_present_rounded,
                        );
                        break;
                      case LyricsCacheSource.embedded:
                        title = l10n.embeddedLyrics;
                        icon = AppIcons.pick(
                          AppIcons.song,
                          Icons.music_note_rounded,
                        );
                        break;
                      case LyricsCacheSource.manualAdjust:
                        title = l10n.manuallyAdjustedLyrics;
                        icon = AppIcons.pick(
                          AppIcons.edit,
                          Icons.edit_note_rounded,
                        );
                        break;
                      case LyricsCacheSource.lrclib:
                        title = l10n.lrclibOnlineLyrics;
                        icon = AppIcons.pick(
                          AppIcons.cloudActive,
                          Icons.cloud_done_rounded,
                        );
                        break;
                      default:
                        if (record.source.isAiSource) {
                          title = l10n.aiGeneratedLyrics;
                          icon = AppIcons.pick(
                            AppIcons.sparkle,
                            Icons.auto_awesome_rounded,
                          );
                        } else {
                          title = record.source.dbValue;
                          icon = AppIcons.pick(
                            AppIcons.lyrics,
                            Icons.lyrics_rounded,
                          );
                        }
                    }

                    return ListTile(
                      leading: Icon(
                        icon,
                        color: isSelected ? theme.colorScheme.primary : null,
                      ),
                      title: Text(
                        title,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: isSelected ? FontWeight.bold : null,
                        ),
                      ),
                      trailing: isSelected
                          ? Icon(
                              AppIcons.pick(
                                AppIcons.checkCircle,
                                Icons.check_circle_rounded,
                              ),
                              color: theme.colorScheme.primary,
                            )
                          : null,
                      onTap: () async {
                        Navigator.pop(dialogContext);
                        await _lyricsControllerActions.setSelectedLyricSource(
                          cacheKey,
                          record.source,
                        );
                      },
                    );
                  }).toList(),
                ),
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l10n.cancel),
            ),
          ],
        );
      },
    );
  }

  /// 「切换翻译语言」：列出这首歌已有的译文语言（可切），并给「翻译成其他语言」
  /// 与「跟随全局设置」两个出口。
  ///
  /// 只切展示不触发翻译；想翻成新语言走 [translateLyricsForCurrentSong]，
  /// 它会把目标语言一并写进这首歌的选择。
  Future<void> _showSelectTranslationLanguageDialog() async {
    final l10n = AppLocalizations.of(context)!;
    final controller = ref.read(lyricsControllerProvider.notifier);
    final displayLyrics = _lyricsForDisplay();
    final activeLanguage =
        controller.effectiveTranslationLanguageFor(displayLyrics);
    final explicitSelection =
        ref.read(lyricsControllerProvider).translationDisplayLanguageCode;

    final translations = <MusicLyricTranslation>[
      ...?displayLyrics?.translations.values.where((t) => t.hasContent),
    ]..sort(
      (a, b) => _translationUpdatedAt(b).compareTo(_translationUpdatedAt(a)),
    );

    const String translateOtherValue = '__translate_other__';
    const String followGlobalValue = '__follow_global__';

    final choice = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        return AlertDialog(
          title: Text(l10n.switchTranslationLanguage),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final translation in translations)
                  ListTile(
                    leading: Icon(
                      AppIcons.pick(AppIcons.translate, Icons.translate_rounded),
                      color: translation.languageCode == activeLanguage
                          ? theme.colorScheme.primary
                          : null,
                    ),
                    title: Text(
                      LanguageCodeUtils.languageDisplayName(
                        translation.languageCode,
                      ),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: translation.languageCode == activeLanguage
                            ? FontWeight.bold
                            : null,
                      ),
                    ),
                    subtitle: Text(
                      _translationSubtitle(translation),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: translation.languageCode == activeLanguage
                        ? Icon(
                            AppIcons.pick(AppIcons.checkCircle, Icons.check_circle_rounded),
                            color: theme.colorScheme.primary,
                          )
                        : null,
                    onTap: () => Navigator.pop(
                      dialogContext,
                      translation.languageCode,
                    ),
                  ),
                if (AppFeatures.enableAi) ...[
                  if (translations.isNotEmpty) const Divider(height: 1),
                  ListTile(
                    leading: Icon(AppIcons.pick(AppIcons.globe, Icons.language_rounded)),
                    title: Text(l10n.translateToOtherLanguage),
                    onTap: () =>
                        Navigator.pop(dialogContext, translateOtherValue),
                  ),
                ],
                if (explicitSelection.isNotEmpty)
                  ListTile(
                    leading: Icon(AppIcons.pick(AppIcons.magicWand, Icons.settings_suggest_rounded)),
                    title: Text(l10n.translationFollowGlobalSetting),
                    onTap: () => Navigator.pop(dialogContext, followGlobalValue),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l10n.cancel),
            ),
          ],
        );
      },
    );

    if (choice == null || !mounted) return;

    if (choice == followGlobalValue) {
      await controller.selectTranslationLanguageForCurrentSong('');
      return;
    }

    if (choice == translateOtherValue) {
      final target = await _showTranslationTargetLanguagePicker();
      if (target == null || !mounted || !context.mounted) return;
      if (!await checkProGate(
        context,
        ref,
        feature: ProFeature.aiTranslation,
      )) {
        return;
      }
      if (!mounted || !context.mounted) return;
      if (!await _ensureGeminiApiKey()) return;
      if (!mounted || !context.mounted) return;
      // force：目标语言可能已经有译文，这里的语义就是「再翻一遍」。
      final errorMessage = await controller.translateLyricsForCurrentSong(
        targetLanguageCode: target,
        force: true,
      );
      if (errorMessage != null) {
        _showGenerationErrorSnack(errorMessage);
      }
      return;
    }

    await controller.selectTranslationLanguageForCurrentSong(choice);
  }

  Future<String?> _showTranslationTargetLanguagePicker() {
    final l10n = AppLocalizations.of(context)!;
    return showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.translateToOtherLanguage),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final code
                    in LanguageCodeUtils.supportedTranslationLanguageCodes)
                  ListTile(
                    leading: Icon(AppIcons.pick(AppIcons.translate, Icons.translate_rounded)),
                    title: Text(LanguageCodeUtils.languageDisplayName(code)),
                    onTap: () => Navigator.pop(dialogContext, code),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l10n.cancel),
            ),
          ],
        );
      },
    );
  }

  DateTime _translationUpdatedAt(MusicLyricTranslation translation) {
    return translation.updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
  }

  String _translationSubtitle(MusicLyricTranslation translation) {
    final parts = <String>[];
    final provider = (translation.provider ?? '').trim();
    if (provider.isNotEmpty) parts.add(provider);
    final updatedAt = translation.updatedAt;
    if (updatedAt != null) {
      String two(int value) => value.toString().padLeft(2, '0');
      parts.add(
        '${updatedAt.year}-${two(updatedAt.month)}-${two(updatedAt.day)} '
        '${two(updatedAt.hour)}:${two(updatedAt.minute)}',
      );
    }
    return parts.join(' · ');
  }

  String getLanguageDisplayName(String code) {
    if (code.isEmpty) return '';
    return LanguageCodeUtils.languageDisplayName(code);
  }
}
