import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/audio/audio_service.dart';
import 'package:vynody/widgets/vinyl/vinyl_inspector.dart';

class _NoopTransport extends VinylTransport {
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

void main() {
  final stage = find.byKey(const ValueKey('vinyl-stage'));
  final action = find.byKey(const ValueKey('vinyl-action'));
  Future<void> open(WidgetTester tester, {String? albumKey}) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('zh'),
        home: Scaffold(
          body: Center(
            child: VinylCover(
              albumKey: albumKey,
              title: 'Moonlight',
              artist: 'River',
              tracks: List.generate(
                40,
                (i) =>
                    MusicFile(path: '/$i', name: 'Song $i', title: 'Track $i'),
              ),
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
    await tester.tap(find.byType(VinylCover));
    await tester.pumpAndSettle();
    expect(stage, findsOneWidget);
  }

  Future<void> tap(WidgetTester tester, Finder button) async {
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  testWidgets('封底按顺序分面，拆封、取出、收回、复位和退出', (tester) async {
    await open(tester);
    await tap(tester, find.text('翻面'));
    expect(find.text('Track 0'), findsOneWidget);
    expect(find.text('Track 20'), findsOneWidget);
    expect(find.text('+ 5'), findsNWidgets(2));
    await tap(tester, action);
    expect(find.text('抽出唱片'), findsOneWidget);
    await tap(tester, action);
    expect(find.text('收回唱片'), findsOneWidget);
    await tap(tester, action);
    expect(find.text('抽出唱片'), findsOneWidget);
    await tap(tester, find.byTooltip('重置'));
    expect(find.text('拆开封膜'), findsOneWidget);
    await tap(tester, find.byTooltip('关闭'));
    expect(stage, findsNothing);
  });

  testWidgets('短拖复位，沿封条拆封，从边缘抽出并拨动唱片', (tester) async {
    await open(tester);
    const strip = Offset(550, 152);
    await tester.dragFrom(strip, const Offset(0, 45));
    await tester.pumpAndSettle();
    expect(find.text('拆开封膜'), findsOneWidget);
    await tester.dragFrom(strip, const Offset(0, 260));
    await tester.pumpAndSettle();
    expect(find.text('抽出唱片'), findsOneWidget);
    await tester.dragFrom(const Offset(588, 290), const Offset(160, 0));
    await tester.pumpAndSettle();
    expect(find.text('收回唱片'), findsOneWidget);
    final label = find.text('SIDE  A');
    final before = tester.getCenter(label);
    await tester.timedDragFrom(
      const Offset(690, 260),
      const Offset(-25, 122),
      const Duration(milliseconds: 200),
    );
    await tester.pump();
    final after = tester.getCenter(label);
    expect((before - after).distance, greaterThan(10));
    await tester.pump(const Duration(milliseconds: 140));
    expect((tester.getCenter(label) - after).distance, greaterThan(2));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(stage, findsNothing);
  });

  testWidgets('竖屏翻转封套并在横屏小窗口中继续操作', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 812);
    addTearDown(tester.view.reset);
    await open(tester);
    await tester.dragFrom(const Offset(48, 400), const Offset(241, 0));
    await tester.pumpAndSettle();
    expect(find.text('Track 0'), findsOneWidget);
    tester.view.physicalSize = const Size(640, 320);
    await tester.pumpAndSettle();
    await tap(tester, action);
    expect(find.text('抽出唱片'), findsOneWidget);
    await tap(tester, action);
    expect(find.text('收回唱片'), findsOneWidget);
  });

  testWidgets('鼠标滚轮缩放后可用 Esc 退出', (tester) async {
    await open(tester);
    final artwork = find.descendant(
      of: stage,
      matching: find.byWidgetPredicate(
        (w) => w is ColoredBox && w.color == Colors.blue,
      ),
    );
    final before = tester.getTopLeft(artwork);
    await tester.sendEventToBinding(
      const PointerScrollEvent(
        position: Offset(400, 300),
        scrollDelta: Offset(0, -160),
      ),
    );
    await tester.pump();
    expect(tester.getTopLeft(artwork).dx, lessThan(before.dx));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(stage, findsNothing);
  });

  testWidgets('手机上能在屏幕边界内完成抽出，两件物品均完整显示', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await open(tester);
    await tap(tester, action);
    await tester.dragFrom(const Offset(335, 412), const Offset(49, 0));
    await tester.pumpAndSettle();
    expect(find.text('收回唱片'), findsOneWidget);
    expect(tester.getCenter(find.text('SIDE  A')).dy, greaterThan(450));
    final art = find.descendant(
      of: stage,
      matching: find.byWidgetPredicate(
        (w) => w is ColoredBox && w.color == Colors.blue,
      ),
    );
    expect(tester.getTopLeft(art.first).dx, greaterThan(0));
    expect(tester.getBottomRight(art.first).dy, lessThan(430));
  });

  group('拆封状态持久化', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    testWidgets('拆封后关闭再打开同一张专辑保持已拆封，其他专辑仍未拆封', (tester) async {
      await open(tester, albumKey: 'album-a');
      expect(find.text('拆开封膜'), findsOneWidget);
      await tap(tester, action);
      expect(find.text('抽出唱片'), findsOneWidget);
      await tap(tester, find.byTooltip('关闭'));
      expect(stage, findsNothing);

      await open(tester, albumKey: 'album-a');
      expect(find.text('抽出唱片'), findsOneWidget);
      await tap(tester, find.byTooltip('关闭'));

      await open(tester, albumKey: 'album-b');
      expect(find.text('拆开封膜'), findsOneWidget);
    });

    testWidgets('抽出唱片后关闭再打开回到已拆封状态', (tester) async {
      await open(tester, albumKey: 'album-extract');
      await tap(tester, action);
      await tap(tester, action);
      expect(find.text('收回唱片'), findsOneWidget);
      await tap(tester, find.byTooltip('关闭'));

      await open(tester, albumKey: 'album-extract');
      expect(find.text('抽出唱片'), findsOneWidget);
    });

    testWidgets('点击重置清除持久化记录，重新打开仍为未拆封', (tester) async {
      await open(tester, albumKey: 'album-reset');
      await tap(tester, action);
      expect(find.text('抽出唱片'), findsOneWidget);
      await tap(tester, find.byTooltip('重置'));
      expect(find.text('拆开封膜'), findsOneWidget);
      await tap(tester, find.byTooltip('关闭'));

      await open(tester, albumKey: 'album-reset');
      expect(find.text('拆开封膜'), findsOneWidget);
    });

    testWidgets('短拖回弹不会将专辑记录为已拆封', (tester) async {
      await open(tester, albumKey: 'album-short-drag');
      const strip = Offset(550, 152);
      await tester.dragFrom(strip, const Offset(0, 45));
      await tester.pumpAndSettle();
      expect(find.text('拆开封膜'), findsOneWidget);
      await tap(tester, find.byTooltip('关闭'));

      await open(tester, albumKey: 'album-short-drag');
      expect(find.text('拆开封膜'), findsOneWidget);
    });
  });

  group('无封面与延迟加载封面', () {
    final blankSleeve = find.byKey(const ValueKey('vinyl-blank-sleeve'));
    final blankLabel = find.byKey(const ValueKey('vinyl-blank-label'));

    testWidgets('无封面专辑可完整进入彩蛋，封套、盘芯和唱机均显示复古素纸样式', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('zh'),
          home: Scaffold(
            body: Center(
              child: VinylCover(
                title: 'Plain Pressing',
                artist: 'Unknown',
                year: '1978',
                tracks: [
                  MusicFile(path: '/1', name: 'One', title: 'One'),
                  MusicFile(path: '/2', name: 'Two', title: 'Two'),
                ],
                createTransport: (_) => _NoopTransport(),
                buildArtwork: (_) => const SizedBox.shrink(),
                child: const SizedBox.square(dimension: 200),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(VinylCover));
      await tester.pumpAndSettle();

      // Sealed blank sleeve visible
      expect(stage, findsOneWidget);
      expect(blankSleeve, findsOneWidget);

      // Flip to back cover and back
      await tap(tester, find.text('翻面'));
      expect(find.text('One'), findsOneWidget);
      expect(find.text('Two'), findsOneWidget);
      await tap(tester, find.text('翻面'));
      expect(blankSleeve, findsOneWidget);

      // Unwrap and extract disc -> blank label visible
      await tap(tester, action);
      await tap(tester, action);
      expect(blankLabel, findsOneWidget);

      // Mount on turntable -> desk sleeve and disc label both use blank style
      await tap(tester, find.text('放上唱机'));
      expect(blankSleeve, findsOneWidget);
      expect(blankLabel, findsOneWidget);
    });

    testWidgets('延迟封面就绪后自动切换掉素纸封套，淡入中途关闭不会残留定时器', (tester) async {
      final loaded = ValueNotifier<bool>(false);
      addTearDown(loaded.dispose);
      ValueChanged<bool>? reportLoaded;

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('zh'),
          home: Scaffold(
            body: Center(
              child: VinylCover(
                title: 'Delayed Cover',
                artist: 'Artist',
                tracks: [MusicFile(path: '/1', name: 'One', title: 'One')],
                buildArtwork: (onImageLoaded) {
                  reportLoaded = onImageLoaded;
                  return ValueListenableBuilder<bool>(
                    valueListenable: loaded,
                    builder: (_, isLoaded, _) => isLoaded
                        ? const ColoredBox(color: Colors.teal)
                        : const SizedBox.shrink(),
                  );
                },
                child: const SizedBox.square(dimension: 200),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(VinylCover));
      await tester.pumpAndSettle();
      expect(blankSleeve, findsOneWidget);

      // Immediate load replaces blank sleeve on next frame
      loaded.value = true;
      reportLoaded!(true);
      await tester.pumpAndSettle();
      expect(blankSleeve, findsNothing);

      await tap(tester, find.byTooltip('关闭'));
      expect(stage, findsNothing);

      // Re-open with non-immediate fade-in load and close mid-fade
      loaded.value = false;
      await tester.tap(find.byType(VinylCover));
      await tester.pumpAndSettle();
      expect(blankSleeve, findsOneWidget);

      loaded.value = true;
      reportLoaded!(false);
      await tester.pump(const Duration(milliseconds: 50));
      // Close before the fade timer elapses — test teardown verifies no pending timer.
      await tap(tester, find.byTooltip('关闭'));
      expect(stage, findsNothing);
    });
  });
}
