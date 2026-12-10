import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:image_story_editor_example/main.dart';

void main() {
  testWidgets('shows both ways to start editing', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomePage()));

    expect(find.text('Edit the sample photo'), findsOneWidget);
    expect(find.text('Pick a photo to edit'), findsOneWidget);
    expect(
      find.text('Edit a photo and the result appears here.'),
      findsOneWidget,
    );
  });
}
