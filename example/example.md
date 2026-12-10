# image_story_editor example

A small app that opens the editor on a bundled sample photo or a photo from the
gallery, and shows the edited result. The full project is in
[example/](https://github.com/lakshmanaprabhu/image_story_editor/tree/main/example).

<img src="https://raw.githubusercontent.com/lakshmanaprabhu/image_story_editor/main/screenshots/demo.gif" alt="The example app in use" width="260">

The whole integration is one call:

```dart
final Uint8List? png = await ImageStoryEditor.open(context, image: image);
```

`image_picker` is only used here to pick a photo; the editor itself needs no
permissions. To use the gallery on iOS, the example's `Info.plist` has
`NSPhotoLibraryUsageDescription`.

```dart
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_story_editor/image_story_editor.dart';

void main() => runApp(
  MaterialApp(
    title: 'image_story_editor example',
    theme: ThemeData(colorSchemeSeed: Colors.deepPurple),
    home: const HomePage(),
  ),
);

/// Opens the editor on a sample photo or a photo from the gallery, and
/// shows the edited result.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Uint8List? _edited;

  /// Opens the editor on [image] and keeps the result, if any.
  Future<void> _edit(ImageProvider image) async {
    final png = await ImageStoryEditor.open(
      context,
      image: image,
      // Keep exports small enough to share; omit for full resolution.
      maxOutputSize: 1080,
    );
    if (png == null || !mounted) return; // the user closed the editor
    setState(() => _edited = png);
  }

  Future<void> _pickAndEdit() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked == null) return;
    // XFile works on every platform, including the web.
    await _edit(MemoryImage(await picked.readAsBytes()));
  }

  @override
  Widget build(BuildContext context) {
    final edited = _edited;
    return Scaffold(
      appBar: AppBar(title: const Text('image_story_editor')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          FilledButton.icon(
            icon: const Icon(Icons.edit),
            label: const Text('Edit the sample photo'),
            onPressed: () => _edit(const AssetImage('assets/sample.jpg')),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            icon: const Icon(Icons.photo_library),
            label: const Text('Pick a photo to edit'),
            onPressed: _pickAndEdit,
          ),
          const SizedBox(height: 24),
          if (edited == null)
            const Text('Edit a photo and the result appears here.')
          else ...[
            Text('Edited image: ${(edited.length / 1024).round()} KB PNG'),
            const SizedBox(height: 8),
            Image.memory(edited),
          ],
        ],
      ),
    );
  }
}
```

## Running the example app

```sh
git clone https://github.com/lakshmanaprabhu/image_story_editor.git
cd image_story_editor/example
flutter run
```

It runs on Android, iOS, web and macOS. "Edit the sample photo" works
everywhere, including emulators and simulators with no photos.
