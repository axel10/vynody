import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/utils/app_icons.dart';
import 'package:vynody/widgets/default_cover_art.dart';

void main() {
  testWidgets('DefaultCoverArt renders album icon correctly', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 100,
            height: 100,
            child: DefaultCoverArt.album(),
          ),
        ),
      ),
    );

    expect(find.byIcon(AppIcons.pick(AppIcons.album, Icons.album_rounded)), findsOneWidget);
  });

  testWidgets('DefaultCoverArt renders folder icon correctly', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 100,
            height: 100,
            child: DefaultCoverArt.folder(),
          ),
        ),
      ),
    );

    expect(find.byIcon(AppIcons.pick(AppIcons.folder, Icons.folder_rounded)), findsOneWidget);
  });

  testWidgets('DefaultCoverArt renders song icon correctly', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 100,
            height: 100,
            child: DefaultCoverArt.song(),
          ),
        ),
      ),
    );

    expect(find.byIcon(AppIcons.pick(AppIcons.song, Icons.music_note_rounded)), findsOneWidget);
  });

  testWidgets('DefaultCoverArt renders systemFolder icon correctly', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 100,
            height: 100,
            child: DefaultCoverArt.systemFolder(),
          ),
        ),
      ),
    );

    expect(find.byIcon(AppIcons.pick(AppIcons.libraryHomeActive, Icons.library_music_rounded)), findsOneWidget);
  });

  testWidgets('DefaultCoverArt renders cloudFolder icon correctly', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 100,
            height: 100,
            child: DefaultCoverArt.cloudFolder(),
          ),
        ),
      ),
    );

    expect(find.byIcon(AppIcons.pick(AppIcons.cloud, Icons.cloud_queue_rounded)), findsOneWidget);
  });

  testWidgets('DefaultCoverArt respects explicit iconSize and customIcon', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: DefaultCoverArt(
            type: CoverArtType.folder,
            iconSize: 32,
            customIcon: Icons.folder_open_rounded,
          ),
        ),
      ),
    );

    final iconFinder = find.byIcon(Icons.folder_open_rounded);
    expect(iconFinder, findsOneWidget);
    final iconWidget = tester.widget<Icon>(iconFinder);
    expect(iconWidget.size, 32);
  });

  testWidgets('DefaultCoverArt scales icon proportionally and caps at 56', (
    tester,
  ) async {
    Future<Size> pumpWithSize(double width, double height) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: width,
                height: height,
                child: const DefaultCoverArt.folder(),
              ),
            ),
          ),
        ),
      );
      return tester.getSize(find.byType(FittedBox));
    }

    expect(await pumpWithSize(0, 0), Size.zero);
    expect(await pumpWithSize(40, 40), const Size(18, 18));
    expect(await pumpWithSize(100, 100), const Size(45, 45));
    expect(await pumpWithSize(200, 200), const Size(56, 56));
    expect(await pumpWithSize(100, 60), const Size(27, 27));
  });
}
