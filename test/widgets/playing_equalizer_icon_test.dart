import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/utils/app_icons.dart';
import 'package:vynody/widgets/playing_equalizer_icon.dart';
import 'package:vynody/widgets/queue_song_tile.dart';

void main() {
  group('PlayingEqualizerIcon & QueueSongTile without settingsServiceProvider', () {
    testWidgets(
      'QueueSongTile renders current item without settingsServiceProvider when playingIndicatorAnimationEnabled is provided',
      (tester) async {
        final song = MusicFile(
          path: '/tmp/test_song.flac',
          name: 'test_song.flac',
          title: 'Test Song',
          artist: 'Test Artist',
          durationMillis: 180000,
        );

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                body: ReorderableListView(
                  onReorderItem: (_, _) {},
                  children: [
                    QueueSongTile(
                      key: const ValueKey('item-0'),
                      song: song,
                      index: 0,
                      isCurrent: true,
                      isPlaying: true,
                      playingIndicatorAnimationEnabled: true,
                      durationFormatted: '03:00',
                      onTap: () {},
                      onSecondaryTap: (_) {},
                      onRemove: () {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        expect(find.byType(PlayingEqualizerIcon), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(PlayingEqualizerIcon),
            matching: find.byType(CustomPaint),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'PlayingEqualizerIcon toggles static icon and animated bars when animationEnabled changes',
      (tester) async {
        Widget buildSubject({
          required bool animationEnabled,
          required bool isPlaying,
        }) {
          return ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                body: PlayingEqualizerIcon(
                  color: Colors.teal,
                  size: 16,
                  isPlaying: isPlaying,
                  animationEnabled: animationEnabled,
                ),
              ),
            ),
          );
        }

        await tester.pumpWidget(
          buildSubject(animationEnabled: false, isPlaying: true),
        );
        expect(tester.takeException(), isNull);
        expect(
          find.byIcon(AppIcons.pick(AppIcons.pause, Icons.pause_rounded)),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(PlayingEqualizerIcon),
            matching: find.byType(CustomPaint),
          ),
          findsNothing,
        );

        await tester.pumpWidget(
          buildSubject(animationEnabled: false, isPlaying: false),
        );
        expect(
          find.byIcon(AppIcons.pick(AppIcons.play, Icons.play_arrow_rounded)),
          findsOneWidget,
        );

        await tester.pumpWidget(
          buildSubject(animationEnabled: true, isPlaying: true),
        );
        expect(
          find.descendant(
            of: find.byType(PlayingEqualizerIcon),
            matching: find.byType(CustomPaint),
          ),
          findsOneWidget,
        );
      },
    );
  });
}
