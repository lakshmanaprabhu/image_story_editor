/// A story-style photo editor screen for Flutter.
///
/// Show [ImageStoryEditor] on an image to let the user crop, rotate, draw,
/// erase and add text, with undo, and get the edited image back as PNG bytes.
///
/// The quickest way in is [ImageStoryEditor.open], which pushes the editor
/// as a full-screen page and returns the result:
///
/// ```dart
/// final Uint8List? png = await ImageStoryEditor.open(
///   context,
///   image: FileImage(File(path)),
/// );
/// if (png != null) {
///   // Show it with Image.memory(png), save it, or upload it.
/// }
/// ```
///
/// To place the editor in your own route or layout, use the
/// [ImageStoryEditor] widget directly with [ImageStoryEditor.onDone] and
/// [ImageStoryEditor.onCancel].
///
/// The package is pure Dart, so it works on Android, iOS, web, macOS,
/// Windows and Linux with no platform setup.
library;

export 'src/image_story_editor.dart' show ImageStoryEditor, StoryEditorTool;
