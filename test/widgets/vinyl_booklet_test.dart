import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/models/lyric_line.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/lyrics/lyrics_cache_models.dart';
import 'package:vynody/widgets/vinyl/vinyl_inspector.dart';
import 'package:vynody/widgets/vinyl/vinyl_lyrics.dart';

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
}
