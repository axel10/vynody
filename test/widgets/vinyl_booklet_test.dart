import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/models/lyric_line.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/audio/audio_service.dart';
import 'package:vynody/player/lyrics/lyrics_cache_models.dart';
import 'package:vynody/widgets/vinyl/vinyl_inspector.dart';
import 'package:vynody/widgets/vinyl/vinyl_lyrics.dart';

class _BookletTestTransport extends VinylTransport {
  @override
  int selectionVersion = 0;
  @override
  int? index;
  @override
  bool playing = false;
  @override
  double progress = 0;
  @override
  double volume = 50;
  @override
  Future<bool> cue(int index, double fraction, {bool automatic = false}) async =>
      true;
  @override
  Future<void> pause() async {}
  @override
  Future<void> resume() async {}
  @override
  Future<void> setVolume(double volume) async => this.volume = volume;
  @override
  void eject() {}
}

MusicFile song(String path) => MusicFile(name: path, title: path, path: path);
LyricsCacheRecord cached(String key, String text) => LyricsCacheRecord(
  cacheKey: key,
  source: LyricsCacheSource.external,
  isSynced: false,
  syncedLyrics: text,
  syncedLines: const [],
  timelineOffsetMillis: 0,
  updatedAtMillis: 0,
);

void main() {
  const key = 'subsonic://server/1';
  test('无曲目或有空路径时不附赠，任一首缺失、无歌词标记或正文为空时也不附赠', () async {
    for (final tracks in [
      <MusicFile>[],
      [song(key), song(' ')],
    ]) {
      expect(await readVinylLyrics(tracks, (_) => fail('不应读取缓存')), isNull);
    }
    for (final missing in <LyricsCacheRecord?>[
      null,
      cached(key, ' '),
      cached(key, '[00:01.00]'),
      cached(key, 'none').copyWith(source: LyricsCacheSource.none),
    ]) {
      final result = await readVinylLyrics(
        [song('local.mp3'), song(key)],
        (keys) async => {
          keys.first: cached(keys.first, 'Local'),
          key: ?missing,
        },
      );
      expect(result, isNull);
    }
  });

  test('批量读取去重，正文保留专辑顺序，兼容纯文本、LRC 及仅有时间轴的记录', () async {
    final lyrics = await readVinylLyrics(
      [song('$key|extra'), song('x'), song('y'), song(key)],
      (keys) async {
        expect(keys.length, 3);
        final k = keys.toList();
        return {
          k[2]: cached(k[2], '').copyWith(
            syncedLines: const [
              LyricLine(timestamp: Duration.zero, text: 'Third'),
            ],
          ),
          key: cached(key, '[00:01.00]One\n[00:03.00]Two'),
          k[1]: cached(k[1], 'Plain\n\nText'),
        };
      },
    );
    expect(lyrics, ['One\nTwo', 'Plain\n\nText', 'Third', 'One\nTwo']);
  });

  Finder by(String key) => find.byKey(ValueKey(key));
  Future<void> tap(WidgetTester t, Finder f) async {
    await t.tap(f);
    await t.pumpAndSettle();
  }

  testWidgets('入场只查一次，补齐后重新进入，抽出、翻面、续页、收回', (t) async {
    var attempts = 0;
    final longLine = List.filled(160, 'abcdef').join();
    await t.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('zh'),
        home: Scaffold(
          body: Center(
            child: VinylCover(
              title: 'Moonlight',
              artist: 'River',
              artwork: const SizedBox.square(
                dimension: 600,
                child: ColoredBox(color: Colors.blue),
              ),
              tracks: [song('first'), song('second'), song('third')],
              readLyrics: (keys) async {
                attempts++;
                if (attempts == 1) throw StateError('offline');
                return {
                  keys.first: cached(
                    keys.first,
                    List.generate(38, (i) => 'line $i').join('\n'),
                  ),
                  if (attempts == 3)
                    keys.elementAt(1): cached(keys.elementAt(1), 'last verse'),
                  keys.last: cached(keys.last, longLine),
                };
              },
              child: const SizedBox.square(dimension: 200),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    for (var i = 1; i <= 3; i++) {
      await tap(t, find.byType(VinylCover));
      await tap(t, by('vinyl-action'));
      expect(by('vinyl-booklet'), findsNothing);
      await tap(t, by('vinyl-action'));
      expect(attempts, i);
      if (i < 3) {
        expect(by('vinyl-booklet'), findsNothing);
        await tap(t, find.byTooltip('关闭'));
      }
    }
    expect(by('vinyl-booklet'), findsOneWidget);
    await t.dragFrom(t.getCenter(find.text('LYRICS')), const Offset(87, 0));
    await t.pumpAndSettle();
    expect(by('booklet-open'), findsOneWidget);
    await tap(
      t,
      find
          .descendant(of: find.byType(TextButton), matching: find.text('翻面'))
          .last,
    );
    expect(find.textContaining('A01     first'), findsOneWidget);
    await tap(
      t,
      find
          .descendant(of: find.byType(TextButton), matching: find.text('翻面'))
          .last,
    );
    await tap(t, by('booklet-open'));
    expect(find.textContaining('line 0', findRichText: true), findsOneWidget);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.pumpAndSettle();
    expect(find.textContaining('line 37', findRichText: true), findsOneWidget);
    expect(find.text('last verse', findRichText: true), findsOneWidget);
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(375, 812);
    addTearDown(t.view.reset);
    await t.pumpAndSettle();
    await tap(t, by('booklet-next'));
    expect(find.text('last verse', findRichText: true), findsOneWidget);
    final collected = StringBuffer();
    for (var i = 0; i < 10 && by('booklet-next').evaluate().isNotEmpty; i++) {
      await tap(t, by('booklet-next'));
      for (final part in t.widgetList<RichText>(
        find.textContaining('abcdef', findRichText: true),
      )) {
        collected.write(part.text.toPlainText());
      }
    }
    expect(collected.toString(), longLine);
    expect(by('booklet-open'), findsOneWidget);
    await tap(t, by('booklet-close'));
    await tap(t, by('vinyl-action'));
    expect(by('vinyl-booklet'), findsNothing);
    expect(find.text('LYRICS'), findsNothing);
    expect(attempts, 3);
  });

  Color spineColor(WidgetTester t) {
    final box = t.widget<ColoredBox>(
      find.ancestor(
        of: find.text('LYRICS'),
        matching: find.byType(ColoredBox),
      ).first,
    );
    return box.color;
  }

  Color readerBadgeColor(WidgetTester t) {
    final container = t.widget<Container>(
      find.ancestor(
        of: find.text('A01'),
        matching: find.byType(Container),
      ).first,
    );
    return container.color!;
  }

  Future<void> settleRaster(WidgetTester t) async {
    for (var i = 0; i < 4; i++) {
      await t.pumpAndSettle();
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 80)),
      );
    }
    await t.pumpAndSettle();
  }

  testWidgets('无封面但有歌词时展示复古花纹歌词册并使用默认砖红墨色', (t) async {
    await t.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('zh'),
        home: Scaffold(
          body: Center(
            child: VinylCover(
              title: 'Plain',
              artist: 'Singer',
              tracks: [song('a')],
              buildArtwork: (_) => const SizedBox.shrink(),
              readLyrics: (keys) async => {
                keys.first: cached(keys.first, 'Verse one'),
              },
              child: const SizedBox.square(dimension: 200),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await tap(t, find.byType(VinylCover));
    await tap(t, by('vinyl-action'));
    await tap(t, by('vinyl-action'));

    expect(by('vinyl-booklet'), findsOneWidget);
    expect(by('vinyl-blank-booklet-art'), findsOneWidget);
    expect(spineColor(t), const Color(0xff873e30));
  });

  testWidgets('封面在抽出唱片前到达会更新墨色，抽出后歌词册一旦出现则本次锁定不变', (t) async {
    final loaded = ValueNotifier<bool>(false);
    addTearDown(loaded.dispose);
    ValueChanged<bool>? reportLoaded;

    await t.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('zh'),
        home: Scaffold(
          body: Center(
            child: VinylCover(
              title: 'InkTest',
              artist: 'Band',
              tracks: [song('a')],
              buildArtwork: (onImageLoaded) {
                reportLoaded = onImageLoaded;
                return ValueListenableBuilder<bool>(
                  valueListenable: loaded,
                  builder: (_, ready, _) => ready
                      ? const ColoredBox(color: Color(0xff1060e0))
                      : const SizedBox.shrink(),
                );
              },
              readLyrics: (keys) async => {
                keys.first: cached(keys.first, 'Blue verse'),
              },
              child: const SizedBox.square(dimension: 200),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();

    // Case 1: cover arrives at stage 1 (unwrapped, booklet not yet visible) ->
    // extracting disc reveals booklet with sampled cover color.
    await tap(t, find.byType(VinylCover));
    await tap(t, by('vinyl-action')); // stage 0 -> 1
    expect(find.text('LYRICS'), findsNothing);

    loaded.value = true;
    reportLoaded!(true);
    await settleRaster(t);

    await tap(t, by('vinyl-action')); // stage 1 -> 2 (extract)
    expect(spineColor(t), isNot(const Color(0xff873e30)));
    await tap(t, find.byTooltip('关闭'));

    // Case 2: cover arrives AFTER extracting disc (booklet already visible, reader not opened) ->
    // spine color and subsequently opened reader badge BOTH stay locked at default brick red,
    // even if returning the disc and extracting again.
    loaded.value = false;
    await tap(t, find.byType(VinylCover));
    await tap(t, by('vinyl-action')); // stage 0 -> 1
    await tap(t, by('vinyl-action')); // stage 1 -> 2 (extract)
    expect(spineColor(t), const Color(0xff873e30));

    loaded.value = true;
    reportLoaded!(true);
    await settleRaster(t);
    expect(spineColor(t), const Color(0xff873e30));

    // Return disc and extract again within same session -> still locked
    await tap(t, by('vinyl-action')); // stage 2 -> 1
    await settleRaster(t);
    await tap(t, by('vinyl-action')); // stage 1 -> 2
    expect(spineColor(t), const Color(0xff873e30));

    await tap(t, by('vinyl-booklet'));
    await tap(t, by('booklet-open'));
    expect(readerBadgeColor(t), const Color(0xff873e30));
    await tap(t, by('booklet-close'));
    await tap(t, find.byTooltip('关闭'));

    // Case 3: re-entering fresh with cover already present picks up sampled color.
    await tap(t, find.byType(VinylCover));
    reportLoaded!(true);
    await tap(t, by('vinyl-action'));
    await settleRaster(t);
    await tap(t, by('vinyl-action'));
    expect(spineColor(t), isNot(const Color(0xff873e30)));
  });

  testWidgets('拖出唱片让歌词册露面后即便松手回弹，本次会话墨色仍锁定不变', (t) async {
    final loaded = ValueNotifier<bool>(false);
    addTearDown(loaded.dispose);
    ValueChanged<bool>? reportLoaded;

    await t.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('zh'),
        home: Scaffold(
          body: Center(
            child: VinylCover(
              title: 'PeekInk',
              artist: 'Band',
              tracks: [song('a')],
              buildArtwork: (onImageLoaded) {
                reportLoaded = onImageLoaded;
                return ValueListenableBuilder<bool>(
                  valueListenable: loaded,
                  builder: (_, ready, _) => ready
                      ? const ColoredBox(color: Color(0xff1060e0))
                      : const SizedBox.shrink(),
                );
              },
              readLyrics: (keys) async => {
                keys.first: cached(keys.first, 'Peek verse'),
              },
              child: const SizedBox.square(dimension: 200),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await tap(t, find.byType(VinylCover));
    await tap(t, by('vinyl-action')); // stage 0 -> 1

    // Small pull drag crosses progress > 1 (booklet peeks out) then snaps back to stage 1.
    await t.dragFrom(const Offset(588, 290), const Offset(35, 0));
    await t.pumpAndSettle();
    expect(find.text('抽出唱片'), findsOneWidget);

    loaded.value = true;
    reportLoaded!(true);
    await settleRaster(t);

    await tap(t, by('vinyl-action')); // stage 1 -> 2
    expect(spineColor(t), const Color(0xff873e30));
  });

  testWidgets('从唱片机打开歌词册后同样锁定本次会话墨色', (t) async {
    final loaded = ValueNotifier<bool>(false);
    addTearDown(loaded.dispose);
    ValueChanged<bool>? reportLoaded;

    await t.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('zh'),
        home: Scaffold(
          body: Center(
            child: VinylCover(
              title: 'DeskInk',
              artist: 'Band',
              tracks: [song('a')],
              createTransport: (_) => _BookletTestTransport(),
              buildArtwork: (onImageLoaded) {
                reportLoaded = onImageLoaded;
                return ValueListenableBuilder<bool>(
                  valueListenable: loaded,
                  builder: (_, ready, _) => ready
                      ? const ColoredBox(color: Color(0xff1060e0))
                      : const SizedBox.shrink(),
                );
              },
              readLyrics: (keys) async => {
                keys.first: cached(keys.first, 'Desk verse'),
              },
              child: const SizedBox.square(dimension: 200),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await tap(t, find.byType(VinylCover));
    await tap(t, by('vinyl-action'));
    await tap(t, by('vinyl-action'));
    await tap(t, find.text('放上唱机'));

    // Opening from the turntable jumps directly to track 0's lyric page.
    await tap(t, by('vinyl-desk-booklet'));
    expect(readerBadgeColor(t), const Color(0xff873e30));

    loaded.value = true;
    reportLoaded!(true);
    await settleRaster(t);
    expect(readerBadgeColor(t), const Color(0xff873e30));

    await tap(t, by('booklet-close'));
    await settleRaster(t);
    expect(spineColor(t), const Color(0xff873e30));
  });
}
