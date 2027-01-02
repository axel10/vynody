import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/audio/audio_service.dart';
import 'package:vynody/player/lyrics/lyrics_cache_models.dart';
import 'package:vynody/widgets/vinyl/vinyl_inspector.dart';
import 'package:vynody/widgets/vinyl/vinyl_lyrics.dart';
import 'package:vynody/widgets/vinyl/vinyl_side.dart';

class _Transport extends VinylTransport {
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
  bool fail = false;

  void advance(double fraction) {
    progress = fraction;
    notifyListeners();
  }

  @override
  Future<bool> cue(int index, double fraction, {bool automatic = false}) async {
    if (fail) return false;
    this.index = index;
    progress = fraction;
    playing = true;
    notifyListeners();
    return true;
  }

  @override
  Future<void> pause() async {
    playing = false;
    notifyListeners();
  }

  @override
  Future<void> resume() async {
    playing = true;
    notifyListeners();
  }

  @override
  Future<void> setVolume(double volume) async {
    this.volume = volume;
    notifyListeners();
  }

  @override
  void eject() {
    playing = false;
    index = null;
    notifyListeners();
  }
}

List<MusicFile> _tracks(int count) => List.generate(
  count,
  (i) => MusicFile(
    name: 'Song $i',
    path: '/$i',
    title: 'Track $i',
    durationMillis: 180000,
  ),
);

Future<_Transport> _open(
  WidgetTester tester, {
  int count = 4,
  bool mount = true,
  VinylLyricsReader? readLyrics,
}) async {
  final transport = _Transport();
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('zh'),
      home: Scaffold(
        body: Center(
          child: VinylCover(
            title: 'Moonlight',
            artist: 'River',
            tracks: _tracks(count),
            readLyrics: readLyrics,
            createTransport: (_) => transport,
            artwork: const SizedBox.square(
              dimension: 600,
              child: ColoredBox(color: Colors.blue),
            ),
            child: const SizedBox.square(dimension: 200),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  for (final button in [
    find.byType(VinylCover),
    find.text('拆开封膜'),
    find.text('抽出唱片'),
    if (mount) find.text('放上唱机'),
  ]) {
    await tester.tap(button);
    await tester.pumpAndSettle();
  }
  return transport;
}

Future<void> _drop(WidgetTester tester) async {
  await tester.tap(find.text('落针'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 450));
  await tester.pump(const Duration(milliseconds: 400));
}

Future<Map<String, LyricsCacheRecord>> _lyrics(Iterable<String> keys) async => {
  for (final (i, key) in keys.indexed)
    key: LyricsCacheRecord(
      cacheKey: key,
      source: LyricsCacheSource.embedded,
      isSynced: false,
      syncedLyrics: 'Verse $i',
      syncedLines: const [],
      timelineOffsetMillis: 0,
      updatedAtMillis: 0,
    ),
};

void main() {
  final progress = find.byKey(const ValueKey('booklet-progress'));
  final marker = find.byKey(const ValueKey('booklet-playing'));
  final preview = find.byKey(const ValueKey('booklet-preview'));
  testWidgets('封面、内页与封底点空白只放下歌词册，不退出唱片', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await _open(tester, count: 1, mount: false, readLyrics: _lyrics);
    final book = find.byKey(const ValueKey('vinyl-booklet'));
    final paper = find.byKey(const ValueKey('booklet-paper'));
    for (var stage = 0; stage < 3; stage++) {
      await tester.tap(book);
      await tester.pumpAndSettle();
      if (stage > 0) {
        await tester.tap(paper);
        await tester.pumpAndSettle();
        expect(progress, findsOneWidget);
      }
      if (stage == 2) {
        await tester.tap(find.byKey(const ValueKey('booklet-next')));
        await tester.pumpAndSettle();
        expect(progress, findsNothing);
      }
      final rect = tester.getRect(paper);
      expect(rect.width / rect.height, closeTo(.75, .001));
      await tester.tapAt(
        stage == 1
            ? rect.bottomCenter + const Offset(0, 12)
            : rect.topCenter - const Offset(0, 12),
      );
      await tester.pumpAndSettle();
      expect(paper, findsNothing);
      expect(book, findsOneWidget);
      expect(find.byKey(const ValueKey('vinyl-action')), findsOneWidget);
    }
  });

  testWidgets('单页卷角跟随手势，轻拖和中断复原，双向翻页及点按均露出底页', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await _open(tester, readLyrics: _lyrics);
    await tester.tap(find.byKey(const ValueKey('vinyl-booklet')));
    await tester.pumpAndSettle();
    final paper = tester.getRect(find.byKey(const ValueKey('booklet-paper')));
    final curl = find.byKey(const ValueKey('booklet-curl'));
    Finder verse(int i) => find.text('Verse $i', findRichText: true);
    Path visibleSheet() {
      final clip = tester.widget<ClipPath>(
        find.descendant(of: curl, matching: find.byType(ClipPath)).first,
      );
      return clip.clipper!.getClip(const Size(360, 480));
    }

    final top = paper.centerRight - const Offset(18, 180);
    final bottom = paper.centerRight + const Offset(-18, 180);
    final short = await tester.startGesture(top);
    await short.moveBy(const Offset(-65, 8));
    await tester.pump();
    expect(curl, findsOneWidget);
    expect(verse(0), findsOneWidget);
    expect(verse(1), findsOneWidget);
    expect(visibleSheet().contains(const Offset(350, 10)), isFalse);
    expect(visibleSheet().contains(const Offset(350, 470)), isTrue);
    await tester.pump(const Duration(milliseconds: 300));
    await short.up();
    await tester.pumpAndSettle();
    expect(curl, findsNothing);
    expect(verse(0), findsOneWidget);
    expect(verse(1), findsNothing);

    final drag = await tester.startGesture(bottom);
    await drag.moveBy(const Offset(-65, -8));
    await tester.pump();
    expect(visibleSheet().contains(const Offset(350, 470)), isFalse);
    expect(visibleSheet().contains(const Offset(350, 10)), isTrue);
    expect(visibleSheet().contains(const Offset(270, 455)), isTrue);
    await drag.moveBy(const Offset(-135, -12));
    await tester.pump();
    expect(visibleSheet().contains(const Offset(270, 455)), isFalse);
    await drag.cancel();
    await tester.pumpAndSettle();
    expect(verse(0), findsOneWidget);
    expect(verse(1), findsNothing);

    await tester.tapAt(top);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(curl, findsOneWidget);
    expect(verse(0), findsOneWidget);
    expect(verse(1), findsOneWidget);
    await tester.pumpAndSettle();
    expect(verse(0), findsNothing);
    final back = await tester.startGesture(
      paper.centerLeft + const Offset(18, 180),
    );
    await back.moveBy(const Offset(176, -20));
    await tester.pump();
    expect(visibleSheet().contains(const Offset(10, 470)), isFalse);
    expect(visibleSheet().contains(const Offset(350, 470)), isTrue);
    await back.up();
    await tester.pumpAndSettle();
    expect(verse(0), findsOneWidget);
    expect(curl, findsNothing);
  });

  testWidgets('竖屏双向卷页时纸背伸出册子，撤回和翻完后收起', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await _open(tester, readLyrics: _lyrics);
    await tester.tap(find.byKey(const ValueKey('vinyl-booklet')));
    await tester.pumpAndSettle();
    final paper = tester.getRect(find.byKey(const ValueKey('booklet-paper')));

    // Sample a strip outside the page to catch clipping by ancestor widgets.
    Future<bool?> hasPaper(double y) => tester.runAsync(() async {
      final image = await captureImage(
        tester.element(find.byType(MaterialApp)),
      );
      try {
        final pixels = (await image.toByteData())!;
        var light = 0;
        for (int x = paper.left.ceil(); x < paper.right; x++) {
          final i = (y.round() * image.width + x) * 4;
          if (pixels.getUint8(i) > 180 && pixels.getUint8(i + 1) > 160) {
            light++;
          }
        }
        return light > 10;
      } finally {
        image.dispose();
      }
    });

    final above = paper.top - 12, below = paper.bottom + 12;
    expect(await hasPaper(above), isFalse);
    final next = await tester.startGesture(
      paper.bottomRight - const Offset(20, 20),
    );
    await next.moveBy(const Offset(-275, -24));
    await tester.pump();
    expect(await hasPaper(above), isTrue);
    await next.up();
    await tester.pumpAndSettle();
    expect(await hasPaper(above), isFalse);
    expect(find.text('Verse 1', findRichText: true), findsOneWidget);

    final previous = await tester.startGesture(
      paper.topLeft + const Offset(20, 20),
    );
    await previous.moveBy(const Offset(275, 24));
    await tester.pump();
    expect(await hasPaper(below), isTrue);
    await previous.cancel();
    await tester.pumpAndSettle();
    expect(await hasPaper(below), isFalse);
    expect(find.text('Verse 1', findRichText: true), findsOneWidget);
  }, skip: !canCaptureImage);

  testWidgets('跨页拖动只预览，松手直达目标，转为单页后保留选中的右页', (tester) async {
    await _open(tester, count: 10, mount: false, readLyrics: _lyrics);
    await tester.tap(find.byKey(const ValueKey('vinyl-booklet')));
    await tester.pumpAndSettle();
    expect(progress, findsNothing);
    await tester.tap(find.byKey(const ValueKey('booklet-open')));
    await tester.pumpAndSettle();
    expect(marker, findsNothing);
    final rect = tester.getRect(progress);
    final drag = await tester.startGesture(
      rect.centerLeft + const Offset(10, 0),
    );
    await drag.moveTo(rect.center);
    await tester.pump();
    expect(preview, findsOneWidget);
    await drag.moveTo(rect.centerRight - const Offset(2, 0));
    await tester.pump();
    expect(find.text('B05 · Track 9'), findsOneWidget);
    expect(find.text('10 / 10'), findsOneWidget);
    expect(find.text('Verse 0', findRichText: true), findsOneWidget);
    await drag.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(preview, findsNothing);
    expect(find.text('Verse 8', findRichText: true), findsOneWidget);
    expect(find.text('Verse 9', findRichText: true), findsOneWidget);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 680);
    addTearDown(tester.view.reset);
    await tester.pumpAndSettle();
    expect(find.text('Verse 9', findRichText: true), findsOneWidget);
    expect(find.text('Verse 8', findRichText: true), findsNothing);
    await tester.tapAt(
      tester.getRect(progress).centerLeft + const Offset(6, 0),
    );
    await tester.pumpAndSettle();
    expect(find.text('Verse 0', findRichText: true), findsOneWidget);
    final cancel = await tester.startGesture(tester.getCenter(progress));
    await cancel.moveBy(const Offset(83, 0));
    await tester.pump();
    await cancel.cancel();
    await tester.pumpAndSettle();
    expect(find.text('Verse 0', findRichText: true), findsOneWidget);
    expect(preview, findsNothing);
  });

  testWidgets('仅一页时进度条不越界，未落针时没有播放标记，封底隐藏进度条', (tester) async {
    await _open(tester, count: 1, readLyrics: _lyrics);
    await tester.tap(find.byKey(const ValueKey('vinyl-booklet')));
    await tester.pumpAndSettle();
    expect(marker, findsNothing);
    await tester.drag(progress, const Offset(125, 0));
    await tester.pumpAndSettle();
    expect(find.text('Verse 0', findRichText: true), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('booklet-next')));
    await tester.pumpAndSettle();
    expect(progress, findsNothing);
  });

  testWidgets('唱机旁打开定位当前曲，手动翻阅不切歌，接唱不抢页', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    final audio = await _open(tester, count: 6, readLyrics: _lyrics);
    await _drop(tester);
    audio.onEnd!();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 850));
    expect(audio.index, 1);
    await tester.tap(find.byKey(const ValueKey('vinyl-desk-booklet')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Verse 1', findRichText: true), findsOneWidget);
    final before = tester.getCenter(marker);
    await tester.drag(
      find.byKey(const ValueKey('booklet-paper')),
      const Offset(130, 0),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 550));
    expect(find.text('Verse 0', findRichText: true), findsOneWidget);
    expect(audio.index, 1);
    expect(audio.playing, isTrue);
    audio.onEnd!();
    await tester.pump();
    expect(audio.index, 2);
    expect(find.text('Verse 0', findRichText: true), findsOneWidget);
    expect(tester.getCenter(marker).dx, greaterThan(before.dx));
    audio.advance(.37);
    await tester.tap(marker);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 550));
    expect(find.text('Verse 2', findRichText: true), findsOneWidget);
    await tester.tapAt(
      tester.getRect(progress).centerRight - const Offset(4, 0),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 550));
    expect(find.text('Verse 5', findRichText: true), findsOneWidget);
    expect(audio.index, 2);
    expect(audio.progress, .37);
    expect(audio.playing, isTrue);
    final edge = tester.getTopLeft(find.byKey(const ValueKey('booklet-paper')));
    await tester.tapAt(edge + const Offset(-8, 90));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const ValueKey('booklet-paper')), findsNothing);
    expect(audio.playing, isTrue);
    await tester.tap(find.byTooltip('取下唱片'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('vinyl-booklet')), findsOneWidget);
  });
  testWidgets('未落针时立即取盘，转场中不能重复放盘', (tester) async {
    await _open(tester);
    await tester.tap(find.byTooltip('取下唱片'));
    await tester.pump();
    expect(find.byKey(const ValueKey('vinyl-stage')), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 550));
    final mount = find.byKey(const ValueKey('vinyl-mount'));
    expect(mount.hitTestable(), findsNothing);
    await tester.pumpAndSettle();
    expect(mount.hitTestable(), findsOneWidget);
  });

  for (final (size, side) in const [
    (Size(1024, 600), 'A'),
    (Size(390, 844), 'B'),
  ]) {
    testWidgets('取盘时 $side 面盘标从中轴连续移动到封套旁，落位后可收回', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      final audio = await _open(tester);
      if (side == 'B') {
        await tester.tap(find.text('翻面'));
        await tester.pumpAndSettle();
      }
      await _drop(tester);
      await tester.tap(find.byTooltip('取下唱片'));
      await tester.pump();
      expect(audio.playing, isFalse);

      final label = find.text('SIDE  $side');
      final deck = find.byKey(const ValueKey('turntable'));
      // 比较盘标上偏离中轴的文字，位置跳动和旋转角度重置都能被检测到。
      await tester.pump(const Duration(milliseconds: 560));
      final stopped = tester.getCenter(label);
      await tester.pump(const Duration(milliseconds: 10));
      expect((tester.getCenter(label) - stopped).distance, lessThan(1));
      await tester.pump(const Duration(milliseconds: 360));
      expect(deck, findsOneWidget);
      expect(find.text('收回唱片'), findsOneWidget);
      final midway = tester.getCenter(label);
      expect((midway - stopped).distance, greaterThan(10));
      await tester.pump(const Duration(milliseconds: 350));
      final nearEnd = tester.getCenter(label);
      await tester.pumpAndSettle();
      final end = tester.getCenter(label);
      expect((nearEnd - end).distance, lessThan(1));
      expect((end - midway).distance, greaterThan(10));
      expect(midway.dy, lessThan((stopped.dy + end.dy) / 2));
      expect(deck, findsNothing);
      await tester.tap(find.text('收回唱片'));
      await tester.pumpAndSettle();
      expect(find.text('抽出唱片'), findsOneWidget);
    });
  }

  testWidgets('同一首歌内唱针沿音槽向内移动，回跳时退回对应位置', (tester) async {
    final audio = await _open(tester);
    await _drop(tester);
    final hardware = find.byKey(const ValueKey('vinyl-hardware'));
    // 从实际绘制的唱臂转角反算针尖到中轴的距离。
    double stylusRadius() {
      final canvas = TestRecordingCanvas();
      tester
          .widget<CustomPaint>(hardware)
          .painter!
          .paint(canvas, tester.getSize(hardware));
      final angle =
          canvas.invocations
                  .firstWhere((call) => call.invocation.memberName == #rotate)
                  .invocation
                  .positionalArguments
                  .single
              as double;
      final tip =
          const Offset(716, 166) +
          Offset(-math.sin(angle), math.cos(angle)) * 407;
      return (tip - const Offset(336, 329)).distance;
    }

    final side = VinylSide(_tracks(4), true);
    expect(stylusRadius(), closeTo(side.radius(0, 0), .01));
    for (final fraction in [.25, .5, .95, .1]) {
      audio.advance(fraction);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(stylusRadius(), closeTo(side.radius(0, fraction), .01));
    }
    await tester.tap(find.byTooltip('关闭'));
    await tester.pumpAndSettle();
  });

  test('分面、曲首吸附与长专辑落针位置一致', () {
    final tracks = _tracks(101);
    final a = VinylSide(tracks, true);
    final b = VinylSide(tracks, false);
    expect(a.end, 51);
    expect(b.start, 51);
    expect(b.edges.last, VinylSide.inner);
    expect(a.locate(a.radius(38, .55))!.fraction, closeTo(.55, .001));
    expect(b.locate(b.radius(95, .03)), (index: 95, fraction: 0.0));
    expect(b.locate(b.radius(99, .98)), (index: 100, fraction: 0.0));
    expect(a.locate(350), isNull);
    expect(VinylSide(_tracks(1), false).locate(160), isNull);
  });
  testWidgets('放盘不播放，抬针续播，同面接唱，手动翻面后从 B 面开始', (tester) async {
    final audio = await _open(tester);
    expect(audio.index, isNull);
    await _drop(tester);
    expect(audio.index, 0);
    await tester.tap(find.text('抬针'));
    await tester.pump();
    expect(audio.playing, isFalse);
    await _drop(tester);
    expect(audio.playing, isTrue);
    audio.onEnd!();
    await tester.pump();
    expect(audio.index, 1);
    audio.onEnd!();
    await tester.pumpAndSettle();
    expect(find.text('本面已播放完毕'), findsOneWidget);
    await tester.tap(find.text('翻面'));
    await tester.pumpAndSettle();
    expect(find.text('SIDE  B'), findsOneWidget);
    expect(audio.playing, isFalse);
    await _drop(tester);
    expect(audio.index, 2);
    await tester.tap(find.byTooltip('取下唱片'));
    await tester.pumpAndSettle();
    expect(audio.playing, isFalse);
    expect(find.text('收回唱片'), findsOneWidget);
  });
  testWidgets('自动翻面只从 A 到 B，关闭后保留播放', (tester) async {
    final audio = await _open(tester, count: 2);
    await tester.tap(find.text('自动翻面'));
    await _drop(tester);
    audio.onEnd!();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pump();
    expect(find.text('SIDE  B'), findsOneWidget);
    expect(audio.playing, isFalse);
    await tester.pump(const Duration(milliseconds: 400));
    expect(audio.index, 1);
    expect(audio.playing, isTrue);
    audio.onEnd!();
    await tester.pumpAndSettle();
    expect(audio.index, isNull);
    await _drop(tester);
    await tester.tap(find.byTooltip('关闭'));
    await tester.pumpAndSettle();
    expect(audio.playing, isTrue);
    expect(audio.onEnd, isNull);
  });
  testWidgets('单曲没有空白面，失败后可以重试，外部切歌释放唱臂', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 760);
    addTearDown(tester.view.reset);
    final audio = await _open(tester, count: 1);
    expect(find.text('翻面'), findsNothing);
    audio.fail = true;
    await _drop(tester);
    expect(find.text('播放失败，请重新落针'), findsOneWidget);
    audio.fail = false;
    await _drop(tester);
    expect(audio.playing, isTrue);
    audio.eject();
    tester.view.physicalSize = const Size(740, 330);
    await tester.pumpAndSettle();
    expect(find.text('落针'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('拖动唱头在曲内落针，旋钮调音量，横划翻面', (tester) async {
    final audio = await _open(tester);
    final deck = tester.renderObject<RenderBox>(
      find.byKey(const ValueKey('turntable')),
    );
    Future<void> drag(Offset from, Offset to) async {
      final start = deck.localToGlobal(from);
      await tester.dragFrom(start, deck.localToGlobal(to) - start);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }

    await drag(const Offset(716, 573), const Offset(431, 457));
    expect(audio.index, 1);
    expect(audio.progress, inExclusiveRange(0, 1));
    await drag(const Offset(778, 594), const Offset(778, 494));
    expect(audio.volume, greaterThan(50));
    await drag(const Offset(220, 310), const Offset(480, 310));
    await tester.pumpAndSettle();
    expect(find.text('SIDE  B'), findsOneWidget);
    expect(audio.playing, isFalse);
  });

  testWidgets('落针动画过程中关闭不会延迟切换播放器', (tester) async {
    final audio = await _open(tester);
    await tester.tap(find.text('落针'));
    await tester.pump(const Duration(milliseconds: 70));
    await tester.tap(find.byTooltip('关闭'));
    await tester.pumpAndSettle();
    expect(audio.index, isNull);
    expect(audio.playing, isFalse);
  });
  testWidgets('自动翻面中切换外部曲目后不抢回播放', (tester) async {
    final audio = await _open(tester, count: 2);
    await tester.tap(find.text('自动翻面'));
    await _drop(tester);
    audio.onEnd!();
    await tester.pump(const Duration(milliseconds: 600));
    audio.selectionVersion++;
    await tester.pumpAndSettle();
    expect(find.text('SIDE  B'), findsOneWidget);
    expect(audio.index, isNull);
  });
  testWidgets('从曲目表选择另一面，翻转后从指定曲首播放', (tester) async {
    final audio = await _open(tester);
    await tester.tap(find.text('Track 0'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Track 3'));
    for (var i = 0; i < 26; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(audio.index, 3);
    expect(audio.playing, isTrue);
    expect(audio.progress, 0);
    await tester.tap(find.byTooltip('关闭'));
    await tester.pumpAndSettle();
  });

  testWidgets('反面朝上时拖动唱片外沿放盘，从 B 面落针', (tester) async {
    final audio = await _open(tester, mount: false);
    await tester.tap(find.text('翻面'));
    await tester.pumpAndSettle();
    await tester.dragFrom(const Offset(738, 290), const Offset(-120, 45));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('turntable')), findsOneWidget);
    expect(audio.index, isNull);
    await _drop(tester);
    expect(audio.index, 2);
    await tester.tap(find.byTooltip('关闭'));
    await tester.pumpAndSettle();
  });
}
