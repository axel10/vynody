import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/lyrics/lyrics_ai_service.dart';
import 'package:vynody/player/lyrics/lyrics_controller.dart';
import 'package:vynody/player/lyrics/lyrics_controller_state.dart';
import 'package:vynody/player/lyrics/lyrics_generation_display_state.dart';
import 'package:vynody/player/lyrics/lyrics_preheat_controller.dart';
import 'package:vynody/player/lyrics/lyrics_riverpod.dart';
import 'package:vynody/player/lyrics/lyrics_song_task_state.dart';
import 'package:vynody/widgets/lyrics_task_status_banner.dart';

class _EmptyQueueNotifier extends AudioPlaybackQueueNotifier {
  @override
  List<MusicFile> build() => const [];
}

class _FakeLyricsController extends LyricsController {
  @override
  LyricsControllerState build() => const LyricsControllerState();

  @override
  LyricsSongTaskState taskStateForSong(String path) =>
      const LyricsSongTaskState();

  @override
  LyricsGenerationDisplayState get activeLyricsGenerationDisplayState =>
      const LyricsGenerationDisplayState();
}

class _FakePreheatController extends LyricsPreheatController {
  _FakePreheatController(this._initialState);

  final LyricsPreheatState _initialState;
  bool cancelCalled = false;

  @override
  LyricsPreheatState build() => _initialState;

  @override
  void cancel() {
    cancelCalled = true;
    state = const LyricsPreheatState(isRunning: false);
  }
}

class _FakeLyricsAiService extends Fake implements LyricsAiService {
  @override
  String get currentGenerationModelLabel => 'MockAI · gen';

  @override
  String get currentTranslationModelLabel => 'MockAI · trans';
}

void main() {
  testWidgets('displays preheat progress pill and song name, and cancels preheat on tap', (
    tester,
  ) async {
    final preheatController = _FakePreheatController(
      const LyricsPreheatState(
        isRunning: true,
        totalCount: 3,
        processedCount: 0,
        pendingCount: 3,
        currentSong: MusicFile(
          path: '/music/test.flac',
          name: 'test.flac',
          title: 'Test Track',
        ),
        currentStep: LyricsPreheatStep.fetching,
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          audioPlaybackQueueProvider.overrideWith(_EmptyQueueNotifier.new),
          lyricsControllerProvider.overrideWith(_FakeLyricsController.new),
          lyricsPreheatProvider.overrideWith(() => preheatController),
          lyricsAiServiceProvider.overrideWithValue(_FakeLyricsAiService()),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('en'),
          home: Scaffold(
            body: Stack(
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: 12,
                  child: LyricsTaskStatusBanner(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(
      find.byKey(const ValueKey('lyrics_task_status_banner_visible')),
      findsOneWidget,
    );
    expect(find.text('1/3'), findsOneWidget);
    expect(find.textContaining('Test Track', findRichText: true), findsOneWidget);
    expect(find.text('Searching'), findsOneWidget);
    expect(find.text('Local & online sources'), findsOneWidget);

    final heightBefore = tester.getSize(find.byType(GestureDetector).first).height;

    // Tap to reveal cancel button, then verify height stays stable and tap Cancel.
    await tester.tap(find.text('1/3'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final heightAfter = tester.getSize(find.byType(GestureDetector).first).height;
    expect(heightAfter, heightBefore);
    expect(find.byKey(const ValueKey('cancel_button')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('cancel_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(preheatController.cancelCalled, isTrue);
    expect(
      find.byKey(const ValueKey('lyrics_task_status_banner_hidden')),
      findsOneWidget,
    );
  });
}
