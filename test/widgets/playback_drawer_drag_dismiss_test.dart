import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vynody/pages/main_layout_riverpod.dart';
import 'package:vynody/pages/playback_page.dart';
import 'package:vynody/player/settings/settings_service.dart';

void main() {
  group('Playback Drawer Drag Dismiss and Offset Reset Tests', () {
    testWidgets(
      'drag offset is reset to 0.0 after dismiss animation completes and drawer reopens',
      (tester) async {
        final dragOffsetNotifier = ValueNotifier<double>(0.0);

        Widget buildTestWidget() {
          return Consumer(
            builder: (context, ref, child) {
              ref.listen<bool>(isPlaybackDrawerOpenProvider, (previous, next) {
                if (next && dragOffsetNotifier.value != 0.0) {
                  dragOffsetNotifier.value = 0.0;
                }
              });

              return ValueListenableBuilder<double>(
                valueListenable: dragOffsetNotifier,
                builder: (context, offset, _) {
                  return Transform.translate(
                    offset: Offset(0, offset),
                    child: const Text('PlaybackContent'),
                  );
                },
              );
            },
          );
        }

        final container = ProviderContainer();
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              home: Scaffold(
                body: buildTestWidget(),
              ),
            ),
          ),
        );

        expect(find.text('PlaybackContent'), findsOneWidget);
        expect(tester.getTopLeft(find.text('PlaybackContent')).dy, 0.0);

        // Simulate downward drag dismiss
        dragOffsetNotifier.value = 800.0;
        await tester.pump();
        expect(tester.getTopLeft(find.text('PlaybackContent')).dy, 800.0);

        // Simulate drawer collapse then reopen
        container.read(isPlaybackDrawerOpenProvider.notifier).setOpen(false);
        await tester.pump();

        // Reopen playback drawer
        container.read(isPlaybackDrawerOpenProvider.notifier).setOpen(true);
        await tester.pump();

        // Verify: drag offset is restored to 0.0 and text returns to top position
        expect(dragOffsetNotifier.value, 0.0);
        expect(tester.getTopLeft(find.text('PlaybackContent')).dy, 0.0);
      },
    );
  });

  group('shouldIgnorePlaybackTopEdgeDrag', () {
    test('does not ignore drag when status bar is visible', () {
      expect(
        shouldIgnorePlaybackTopEdgeDrag(
          isStatusBarHidden: false,
          dragStartY: 4.0,
          systemGestureInsetTop: 48.0,
        ),
        isFalse,
      );
    });

    test('uses minTopEdgeGuard (32.0) when systemGestureInsetTop is smaller', () {
      expect(
        shouldIgnorePlaybackTopEdgeDrag(
          isStatusBarHidden: true,
          dragStartY: 0.0,
          systemGestureInsetTop: 0.0,
        ),
        isTrue,
      );
      expect(
        shouldIgnorePlaybackTopEdgeDrag(
          isStatusBarHidden: true,
          dragStartY: 20.0,
          systemGestureInsetTop: 0.0,
        ),
        isTrue,
      );
      expect(
        shouldIgnorePlaybackTopEdgeDrag(
          isStatusBarHidden: true,
          dragStartY: 32.0,
          systemGestureInsetTop: 0.0,
        ),
        isTrue,
      );
      expect(
        shouldIgnorePlaybackTopEdgeDrag(
          isStatusBarHidden: true,
          dragStartY: 33.0,
          systemGestureInsetTop: 0.0,
        ),
        isFalse,
      );
      expect(
        shouldIgnorePlaybackTopEdgeDrag(
          isStatusBarHidden: true,
          dragStartY: 120.0,
          systemGestureInsetTop: 0.0,
        ),
        isFalse,
      );
    });

    test('uses systemGestureInsetTop when larger than minTopEdgeGuard', () {
      expect(
        shouldIgnorePlaybackTopEdgeDrag(
          isStatusBarHidden: true,
          dragStartY: 40.0,
          systemGestureInsetTop: 48.0,
        ),
        isTrue,
      );
      expect(
        shouldIgnorePlaybackTopEdgeDrag(
          isStatusBarHidden: true,
          dragStartY: 48.0,
          systemGestureInsetTop: 48.0,
        ),
        isTrue,
      );
      expect(
        shouldIgnorePlaybackTopEdgeDrag(
          isStatusBarHidden: true,
          dragStartY: 49.0,
          systemGestureInsetTop: 48.0,
        ),
        isFalse,
      );
    });
  });

  group('shouldShowPlaybackTopDragHandle', () {
    test('returns false when drag dismiss or setting is disabled', () {
      expect(
        shouldShowPlaybackTopDragHandle(
          enableDragDismiss: false,
          settingEnabled: true,
          isLandscape: false,
          isWindowed: false,
        ),
        isFalse,
      );
      expect(
        shouldShowPlaybackTopDragHandle(
          enableDragDismiss: true,
          settingEnabled: false,
          isLandscape: false,
          isWindowed: false,
        ),
        isFalse,
      );
    });

    test('shows handle in mobile portrait mode', () {
      expect(
        shouldShowPlaybackTopDragHandle(
          enableDragDismiss: true,
          settingEnabled: true,
          isLandscape: false,
          isWindowed: false,
        ),
        isTrue,
      );
    });

    test('hides handle in fullscreen mobile landscape immersive mode', () {
      expect(
        shouldShowPlaybackTopDragHandle(
          enableDragDismiss: true,
          settingEnabled: true,
          isLandscape: true,
          isWindowed: false,
        ),
        isFalse,
      );
    });

    test('shows handle in windowed/split-screen mobile landscape mode', () {
      expect(
        shouldShowPlaybackTopDragHandle(
          enableDragDismiss: true,
          settingEnabled: true,
          isLandscape: true,
          isWindowed: true,
        ),
        isTrue,
      );
    });

    test('shows handle in fullscreen landscape when status bar mode is alwaysShow', () {
      expect(
        shouldShowPlaybackTopDragHandle(
          enableDragDismiss: true,
          settingEnabled: true,
          isLandscape: true,
          isWindowed: false,
          statusBarMode: PlaybackStatusBarMode.alwaysShow,
        ),
        isTrue,
      );
    });
  });
}
