import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_story_editor/image_story_editor.dart';
import 'package:image_story_editor/src/color_slider.dart';

/// A solid-colour PNG of [width] x [height] pixels.
Future<Uint8List> makePng(int width, int height) async {
  final recorder = ui.PictureRecorder();
  Canvas(recorder).drawRect(
    Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    Paint()..color = const Color(0xFF3366CC),
  );
  final image = await recorder.endRecording().toImage(width, height);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return data!.buffer.asUint8List();
}

/// The width and height stored in a PNG's IHDR chunk.
(int, int) pngSize(Uint8List png) {
  final header = ByteData.sublistView(png, 16, 24);
  return (header.getUint32(0), header.getUint32(4));
}

/// Pumps [editor] and waits for its image to decode.
Future<void> pumpEditor(WidgetTester tester, Widget editor) async {
  await tester.runAsync(() async {
    await tester.pumpWidget(MaterialApp(home: editor));
    await Future<void>.delayed(const Duration(milliseconds: 200));
  });
  await tester.pump();
}

/// Taps done and waits for the PNG export.
Future<void> tapDone(WidgetTester tester) async {
  await tester.runAsync(() async {
    await tester.tap(find.byTooltip('Done'));
    await tester.pump();
    await Future<void>.delayed(const Duration(milliseconds: 500));
  });
  await tester.pump();
}

void main() {
  late Uint8List png;

  setUpAll(() async {
    png = await makePng(300, 200);
  });

  testWidgets('shows every tool by default', (tester) async {
    await pumpEditor(
      tester,
      ImageStoryEditor(
        image: MemoryImage(png),
        onDone: (_) {},
        onCancel: () {},
      ),
    );

    for (final tooltip in [
      'Close',
      'Crop and rotate',
      'Add text',
      'Draw',
      'Done',
    ]) {
      expect(find.byTooltip(tooltip), findsOneWidget, reason: tooltip);
    }
    // Nothing to undo yet.
    expect(find.byTooltip('Undo'), findsNothing);
  });

  testWidgets('tools hides the tools not listed', (tester) async {
    await pumpEditor(
      tester,
      ImageStoryEditor(
        image: MemoryImage(png),
        onDone: (_) {},
        tools: const {StoryEditorTool.draw},
      ),
    );

    expect(find.byTooltip('Draw'), findsOneWidget);
    expect(find.byTooltip('Crop and rotate'), findsNothing);
    expect(find.byTooltip('Add text'), findsNothing);
    // No onCancel, so no close button.
    expect(find.byTooltip('Close'), findsNothing);
  });

  testWidgets('done exports a PNG the size of the source', (tester) async {
    Uint8List? result;
    await pumpEditor(
      tester,
      ImageStoryEditor(image: MemoryImage(png), onDone: (r) => result = r),
    );

    await tapDone(tester);

    expect(result, isNotNull);
    expect(pngSize(result!), (300, 200));
  });

  testWidgets('maxOutputSize scales the export down', (tester) async {
    Uint8List? result;
    await pumpEditor(
      tester,
      ImageStoryEditor(
        image: MemoryImage(png),
        onDone: (r) => result = r,
        maxOutputSize: 150,
      ),
    );

    await tapDone(tester);

    expect(pngSize(result!), (150, 100));
  });

  testWidgets('drawing shows the brushes, and a stroke can be undone', (
    tester,
  ) async {
    await pumpEditor(
      tester,
      ImageStoryEditor(image: MemoryImage(png), onDone: (_) {}),
    );

    await tester.tap(find.byTooltip('Draw'));
    await tester.pump();
    expect(find.byTooltip('Eraser'), findsOneWidget);
    expect(find.byType(ColorSlider), findsOneWidget);
    expect(find.bySemanticsLabel('Brush size 8'), findsOneWidget);

    final center = tester.getCenter(find.byType(AspectRatio));
    await tester.dragFrom(center, const Offset(60, 30));
    await tester.pump();
    expect(find.byTooltip('Undo'), findsOneWidget);

    await tester.tap(find.byTooltip('Undo'));
    await tester.pump();
    expect(find.byTooltip('Undo'), findsNothing);

    await tester.tap(find.byTooltip('Stop drawing'));
    await tester.pump();
    expect(find.byTooltip('Eraser'), findsNothing);
  });

  testWidgets('typing text shows a Done button that finishes it', (
    tester,
  ) async {
    await pumpEditor(
      tester,
      ImageStoryEditor(image: MemoryImage(png), onDone: (_) {}),
    );

    await tester.tap(find.byTooltip('Add text'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextButton, 'Done'), findsOneWidget);
    expect(find.byType(ColorSlider), findsOneWidget);
    expect(find.byTooltip('Crop and rotate'), findsNothing);

    await tester.enterText(find.byType(EditableText), 'Hello');
    await tester.tap(find.widgetWithText(TextButton, 'Done'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextButton, 'Done'), findsNothing);
    expect(find.byTooltip('Crop and rotate'), findsOneWidget);
    // The text was added, so it can be undone.
    expect(find.byTooltip('Undo'), findsOneWidget);
  });

  testWidgets('open returns null when the user closes the editor', (
    tester,
  ) async {
    Uint8List? result = Uint8List(1);
    var returned = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result = await ImageStoryEditor.open(
                context,
                image: MemoryImage(png),
              );
              returned = true;
            },
            child: const Text('Edit'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Edit'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    expect(returned, isTrue);
    expect(result, isNull);
  });

  testWidgets('an image that fails to load shows a message', (tester) async {
    await pumpEditor(
      tester,
      ImageStoryEditor(
        image: MemoryImage(Uint8List.fromList([1, 2, 3])),
        onDone: (_) {},
      ),
    );

    expect(find.text('Could not load the image.'), findsOneWidget);
  });

  test('the colour slider runs from white to black', () {
    expect(colorAt(0), const Color(0xFFFFFFFF));
    expect(colorAt(1), const Color(0xFF000000));
    expect(colorAt(-1), colorAt(0));
    expect(colorAt(2), colorAt(1));
  });
}
