import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/widgets/master_detail_scaffold.dart';

class _TestContainer extends StatefulWidget {
  final Size screenSize;
  final Future<void> Function()? onRefresh;

  const _TestContainer({
    super.key,
    required this.screenSize,
    this.onRefresh,
  });

  @override
  State<_TestContainer> createState() => _TestContainerState();
}

class _TestContainerState extends State<_TestContainer> {
  String? _selectedKey;

  final items = const ['Item1', 'Item2', 'Item3'];

  @override
  Widget build(BuildContext context) {
    // MasterDetailScaffold 是 ConsumerStatefulWidget，需要 ProviderScope 祖先。
    return ProviderScope(
      child: MediaQuery(
        data: MediaQueryData(
          size: widget.screenSize,
        ),
        child: MaterialApp(
          home: Scaffold(
            body: MasterDetailScaffold<String>(
              items: items,
              itemKey: (item) => item,
              selectedKey: _selectedKey,
              onSelectedKeyChanged: (key) {
                setState(() {
                  _selectedKey = key;
                });
              },
              routeName: 'test_detail',
              onRefresh: widget.onRefresh,
              masterPaneHeaderBuilder: (context) =>
                  const Text('pane-header'),
              masterItemBuilder:
                  (context, item, index, isSelected, isWide, onTap) {
                return ListTile(
                  title: Text(item),
                  selected: isSelected,
                  onTap: onTap,
                );
              },
              detailBuilder: (context, item) =>
                  Text('Detail Content: $item'),
              detailPageBuilder: (context, item) => Scaffold(
                appBar: AppBar(title: Text('Detail Page: $item')),
                body: Text('Page Body: $item'),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

void main() {
  testWidgets(
    'Landscape without explicit click stays on master list when resized to portrait',
    (tester) async {
      // 1. Start in landscape (800 x 400)
      await tester.binding.setSurfaceSize(const Size(800, 400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final testWidgetKey = GlobalKey();
      await tester.pumpWidget(
        _TestContainer(
          key: testWidgetKey,
          screenSize: const Size(800, 400),
        ),
      );
      await tester.pumpAndSettle();

      // Right detail should show preview of first item
      expect(find.text('Detail Content: Item1'), findsOneWidget);
      expect(find.text('Detail Page: Item1'), findsNothing);

      // 2. Rotate/resize to portrait (400 x 800) without clicking anything
      await tester.binding.setSurfaceSize(const Size(400, 800));
      await tester.pumpWidget(
        _TestContainer(
          key: testWidgetKey,
          screenSize: const Size(400, 800),
        ),
      );
      await tester.pumpAndSettle();

      // Should remain on the master list in portrait, NOT push the detail page
      expect(find.text('Detail Page: Item1'), findsNothing);
      expect(find.text('Item1'), findsOneWidget);
      expect(find.text('Item2'), findsOneWidget);
    },
  );

  testWidgets(
    'Landscape explicit click does not push detail page when resized to portrait',
    (tester) async {
      // 1. Start in landscape (800 x 400)
      await tester.binding.setSurfaceSize(const Size(800, 400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final testWidgetKey = GlobalKey();
      await tester.pumpWidget(
        _TestContainer(
          key: testWidgetKey,
          screenSize: const Size(800, 400),
        ),
      );
      await tester.pumpAndSettle();

      // 2. Explicitly tap Item2 in the landscape master list
      await tester.tap(find.text('Item2'));
      await tester.pumpAndSettle();

      expect(find.text('Detail Content: Item2'), findsOneWidget);

      // 3. Rotate/resize to portrait (400 x 800)
      await tester.binding.setSurfaceSize(const Size(400, 800));
      await tester.pumpWidget(
        _TestContainer(
          key: testWidgetKey,
          screenSize: const Size(400, 800),
        ),
      );
      await tester.pumpAndSettle();

      // 旋转为竖屏后不再自动跳转详情页，停留在主列表
      expect(find.text('Detail Page: Item2'), findsNothing);
      expect(find.text('Page Body: Item2'), findsNothing);
      expect(find.text('Item1'), findsOneWidget);
      expect(find.text('Item2'), findsOneWidget);

      // 4. 用户主动点击才进入二级详情页
      await tester.tap(find.text('Item2'));
      await tester.pumpAndSettle();

      expect(find.text('Detail Page: Item2'), findsOneWidget);

      // 5. 返回后停留在主列表
      final NavigatorState navigator = tester.state(find.byType(Navigator).last);
      navigator.pop();
      await tester.pumpAndSettle();

      expect(find.text('Detail Page: Item2'), findsNothing);
      expect(find.text('Item1'), findsOneWidget);
    },
  );

  testWidgets(
    '左栏栏头只在横屏分栏时出现，竖屏退回页头搜索',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(900, 500));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        _TestContainer(screenSize: const Size(900, 500)),
      );
      await tester.pumpAndSettle();

      expect(find.text('pane-header'), findsOneWidget);

      // 竖屏没有分栏：左栏栏头随分栏一起消失。
      await tester.binding.setSurfaceSize(const Size(400, 800));
      await tester.pumpWidget(
        _TestContainer(screenSize: const Size(400, 800)),
      );
      await tester.pumpAndSettle();

      expect(find.text('pane-header'), findsNothing);
      expect(find.text('Item1'), findsOneWidget);
    },
  );

  testWidgets(
    '传入 onRefresh 时横屏左栏与竖屏列表均支持下拉刷新',
    (tester) async {
      var refreshCount = 0;

      // 横屏左栏下拉刷新
      await tester.binding.setSurfaceSize(const Size(900, 500));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        _TestContainer(
          screenSize: const Size(900, 500),
          onRefresh: () async {
            refreshCount++;
          },
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(RefreshIndicator), findsOneWidget);
      await tester.fling(find.text('Item1'), const Offset(0, 300), 1000);
      await tester.pumpAndSettle();
      expect(refreshCount, 1);

      // 竖屏主列表下拉刷新
      await tester.binding.setSurfaceSize(const Size(400, 800));
      await tester.pumpWidget(
        _TestContainer(
          screenSize: const Size(400, 800),
          onRefresh: () async {
            refreshCount++;
          },
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(RefreshIndicator), findsOneWidget);
      await tester.fling(find.text('Item1'), const Offset(0, 300), 1000);
      await tester.pumpAndSettle();
      expect(refreshCount, 2);
    },
  );

  testWidgets(
    '横屏左栏短列表也会补足最小可滚动高度以保持滚动条常驻',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(900, 600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final scrollController = ScrollController();
      addTearDown(scrollController.dispose);

      await tester.pumpWidget(
        ProviderScope(
          child: MediaQuery(
            data: const MediaQueryData(size: Size(900, 600)),
            child: MaterialApp(
              home: Scaffold(
                body: MasterDetailScaffold<String>(
                  items: const ['OnlyOne'],
                  itemKey: (item) => item,
                  routeName: 'test_detail',
                  masterScrollController: scrollController,
                  masterItemBuilder:
                      (context, item, index, isSelected, isWide, onTap) {
                    return ListTile(title: Text(item), onTap: onTap);
                  },
                  detailBuilder: (context, item) => Text('Detail: $item'),
                  detailPageBuilder: (context, item) =>
                      Scaffold(body: Text(item)),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final scrollbar = tester.widget<Scrollbar>(find.byType(Scrollbar));
      expect(scrollbar.thumbVisibility, isTrue);
      expect(scrollController.hasClients, isTrue);
      expect(scrollController.position.maxScrollExtent, greaterThan(0));
    },
  );

  testWidgets(
    '横屏点击左栏中间条目不会因估算高度偏差而向下大幅滚动',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(900, 600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final scrollController = ScrollController();
      addTearDown(scrollController.dispose);

      final items = List.generate(120, (i) => 'Item$i');
      String? selectedKey;

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            return ProviderScope(
              child: MediaQuery(
                data: const MediaQueryData(size: Size(900, 600)),
                child: MaterialApp(
                  home: Scaffold(
                    body: MasterDetailScaffold<String>(
                      items: items,
                      itemKey: (item) => item,
                      selectedKey: selectedKey,
                      onSelectedKeyChanged: (key) {
                        setState(() {
                          selectedKey = key;
                        });
                      },
                      routeName: 'test_detail',
                      masterScrollController: scrollController,
                      masterItemBuilder:
                          (context, item, index, isSelected, isWide, onTap) {
                        return SizedBox(
                          height: 48,
                          child: InkWell(
                            onTap: onTap,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(item),
                            ),
                          ),
                        );
                      },
                      detailBuilder: (context, item) => Text('Detail: $item'),
                      detailPageBuilder: (context, item) =>
                          Scaffold(body: Text(item)),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      );
      await tester.pumpAndSettle();

      // 滚动到列表中部（Item48 附近）
      scrollController.jumpTo(2400);
      await tester.pumpAndSettle();
      final offsetBeforeTap = scrollController.offset;

      // 点击当前视口内的 Item54
      await tester.tap(find.text('Item54'));
      await tester.pumpAndSettle();

      expect(selectedKey, 'Item54');
      expect(scrollController.offset, offsetBeforeTap);
    },
  );

  testWidgets(
    '桌面端宽屏主列表仅渲染一个常驻 Scrollbar',
    (tester) async {
      final items = List.generate(30, (i) => 'Item$i');

      await tester.pumpWidget(
        ProviderScope(
          child: MediaQuery(
            data: const MediaQueryData(size: Size(900, 600)),
            child: MaterialApp(
              theme: ThemeData(platform: TargetPlatform.macOS),
              home: Scaffold(
                body: MasterDetailScaffold<String>(
                  items: items,
                  itemKey: (item) => item,
                  selectedKey: items.first,
                  onSelectedKeyChanged: (_) {},
                  routeName: 'test_detail',
                  masterItemBuilder:
                      (context, item, index, isSelected, isWide, onTap) {
                    return SizedBox(
                      height: 48,
                      child: Text(item),
                    );
                  },
                  detailBuilder: (context, item) => Text('Detail: $item'),
                  detailPageBuilder: (context, item) =>
                      Scaffold(body: Text(item)),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final scrollbars = tester.widgetList<Scrollbar>(find.byType(Scrollbar));
      expect(scrollbars.length, 1);
      expect(scrollbars.single.thumbVisibility, isTrue);
    },
  );

  testWidgets(
    'enableSplitView 为 false 时横屏保持单栏并点击 push 详情页',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(900, 600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final items = const ['Item1', 'Item2'];
      bool? capturedIsWide;

      await tester.pumpWidget(
        ProviderScope(
          child: MediaQuery(
            data: const MediaQueryData(size: Size(900, 600)),
            child: MaterialApp(
              home: Scaffold(
                body: MasterDetailScaffold<String>(
                  enableSplitView: false,
                  items: items,
                  itemKey: (item) => item,
                  routeName: 'test_detail',
                  masterToolbarBuilder: (context, isWide) {
                    capturedIsWide = isWide;
                    return const SizedBox(height: 48);
                  },
                  masterItemBuilder:
                      (context, item, index, isSelected, isWide, onTap) {
                    return ListTile(
                      title: Text(item),
                      onTap: onTap,
                    );
                  },
                  detailBuilder: (context, item) =>
                      Text('Detail Content: $item'),
                  detailPageBuilder: (context, item) => Scaffold(
                    appBar: AppBar(title: Text('Detail Page: $item')),
                    body: Text('Page Body: $item'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 单栏模式下不会渲染右侧 detailBuilder，且横屏工具栏仍保持 isWide = true
      expect(capturedIsWide, isTrue);
      expect(find.text('Detail Content: Item1'), findsNothing);
      expect(find.text('Item1'), findsOneWidget);

      // 点击条目跳转到详情页
      await tester.tap(find.text('Item1'));
      await tester.pumpAndSettle();

      expect(find.text('Detail Page: Item1'), findsOneWidget);
      expect(find.text('Page Body: Item1'), findsOneWidget);
    },
  );
}
