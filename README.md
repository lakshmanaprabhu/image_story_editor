# image_story_editor

[![pub package](https://img.shields.io/pub/v/image_story_editor.svg)](https://pub.dev/packages/image_story_editor)
[![pub points](https://img.shields.io/pub/points/image_story_editor?logo=dart)](https://pub.dev/packages/image_story_editor/score)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://github.com/lakshmanaprabhu/image_story_editor/blob/main/LICENSE)

A story-style photo editor screen for Flutter. Users crop and rotate a photo, draw and erase on it, and add text they can move, resize and rotate, with undo. Your app gets the result back as PNG bytes.

<p align="center">
  <img src="https://raw.githubusercontent.com/lakshmanaprabhu/image_story_editor/main/screenshots/demo.gif" alt="Drawing a heart, adding a caption, cropping to a square, and the exported result" width="300">
</p>

```dart
final Uint8List? png = await ImageStoryEditor.open(
  context,
  image: FileImage(File(path)),
);
```

## Contents

- [Features](#features)
- [Platform support](#platform-support)
- [Installation](#installation)
- [Quick start](#quick-start)
- [What the user can do](#what-the-user-can-do)
- [Options](#options)
- [Using the widget directly](#using-the-widget-directly)
- [Recipes](#recipes)
- [Testing your app](#testing-your-app)
- [Troubleshooting](#troubleshooting)
- [Limitations](#limitations)
- [Credits and licence](#credits-and-licence)

## Features

| Draw | Text | Crop | Result |
|:---:|:---:|:---:|:---:|
| ![Drawing with the colour slider and brush sizes](https://raw.githubusercontent.com/lakshmanaprabhu/image_story_editor/main/screenshots/1_draw.webp) | ![Typing a caption](https://raw.githubusercontent.com/lakshmanaprabhu/image_story_editor/main/screenshots/2_text.webp) | ![Cropping to a square](https://raw.githubusercontent.com/lakshmanaprabhu/image_story_editor/main/screenshots/3_crop.webp) | ![The exported image in the app](https://raw.githubusercontent.com/lakshmanaprabhu/image_story_editor/main/screenshots/4_result.webp) |

* **Draw** free-hand, with a vertical colour slider, four brush sizes and an eraser.
* **Add text** in any colour. Drag it to move it, pinch to resize and rotate it, tap it twice to edit it, or delete it.
* **Crop and rotate**, free or at 1:1, 4:5, 9:16 or 16:9, in quarter turns.
* **Undo** every step, including a crop.
* **Export** as PNG bytes, at the image's own size or scaled down with `maxOutputSize`.
* One call opens it as a full-screen page, or use the widget in your own route.
* Pure Dart: no platform setup, no permissions.

## Platform support

| Android | iOS | Web | macOS | Windows | Linux |
|:---:|:---:|:---:|:---:|:---:|:---:|
| ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |

The editor is written in Dart only, so it runs wherever Flutter does. It is designed for touch screens and also works with a mouse.

Requires Flutter 3.32 or later (Dart 3.8).

## Installation

```sh
flutter pub add image_story_editor
```

Nothing else to set up. The editor needs no permissions. Getting the photo in the first place (camera, gallery, files) is up to your app; see [Edit a photo from the gallery](#edit-a-photo-from-the-gallery).

## Quick start

```dart
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_story_editor/image_story_editor.dart';

Future<void> editPhoto(BuildContext context, ImageProvider photo) async {
  final Uint8List? png = await ImageStoryEditor.open(context, image: photo);
  if (png == null) return; // the user closed the editor

  // Show it, save it or upload it.
}
```

`image` takes any `ImageProvider`: `FileImage(file)`, `MemoryImage(bytes)`, `AssetImage('assets/photo.jpg')` or `NetworkImage(url)`.

`open` pushes the editor as a full-screen page and completes when the user taps done (with the PNG bytes) or close (with `null`).

## What the user can do

| Control | What it does |
|---|---|
| ✕ (top left) | Closes the editor without saving. |
| Undo | Undoes the last stroke, text change or crop. Shown once there is something to undo. |
| Delete | Removes the selected text. Shown while text is selected. |
| Crop and rotate | Opens the crop page: drag the corners, rotate left or right, and choose free, 1:1, 4:5, 9:16 or 16:9. |
| Tт | Adds text. Type, then tap **Done** (or tap the image) to place it. |
| Brush | Turns drawing on or off. While drawing, the colour slider is on the right and the brush sizes and eraser are at the bottom. |
| ✓ (top right) | Finishes and returns the edited image. |

On the image itself:

* Drag text to move it. Pinch to resize and rotate it.
* Tap text to select it (Delete appears), and tap it again to edit it.
* While drawing, one finger draws.

## Options

All of these are available on both `ImageStoryEditor.open` and the `ImageStoryEditor` constructor.

| Parameter | Type | Default | What it does |
|---|---|---|---|
| `image` | `ImageProvider` | required | The photo to edit. |
| `tools` | `Set<StoryEditorTool>` | all | Which of `crop`, `draw` and `text` to offer. Undo, delete, close and done are always there. |
| `brushSizes` | `List<double>` | `[4, 8, 14, 22]` | The brush widths, in logical pixels. The second is selected at the start. |
| `textStyle` | `TextStyle` | 32 pt, semi-bold | Font, size and weight of new text. The colour comes from the slider. If it has no shadows, a soft shadow is added so white text stays readable. |
| `maxOutputSize` | `double?` | `null` | The longest side of the export, in pixels. `null` keeps the image's own size. |
| `backgroundColor` | `Color` | black | The colour behind the image. |

```dart
final png = await ImageStoryEditor.open(
  context,
  image: FileImage(file),
  tools: {StoryEditorTool.draw, StoryEditorTool.text}, // no crop
  brushSizes: const [3, 6, 12],
  textStyle: const TextStyle(fontSize: 40, fontFamily: 'Lobster'),
  maxOutputSize: 1080,
);
```

## Using the widget directly

To put the editor in your own route, or inside another layout, use `ImageStoryEditor` with `onDone` and `onCancel`. The widget never closes itself, so pop the route in those callbacks if it should close:

```dart
Navigator.of(context).push(
  MaterialPageRoute(
    builder: (context) => ImageStoryEditor(
      image: MemoryImage(bytes),
      onDone: (png) {
        Navigator.of(context).pop();
        upload(png);
      },
      onCancel: () => Navigator.of(context).pop(),
    ),
  ),
);
```

Leave out `onCancel` to hide the close button. Give the editor the whole screen, or at least most of it: it fits the image into whatever space it has.

## Recipes

### Save the result to a file

```dart
import 'dart:io';

import 'package:path_provider/path_provider.dart';

final png = await ImageStoryEditor.open(context, image: FileImage(original));
if (png != null) {
  final dir = await getApplicationDocumentsDirectory();
  final file = File('${dir.path}/edited_${DateTime.now().millisecondsSinceEpoch}.png');
  await file.writeAsBytes(png);
}
```

### Show the result

```dart
if (png != null) setState(() => edited = png);

// In build():
if (edited != null) Image.memory(edited!),
```

### Edit a photo from the gallery

With [`image_picker`](https://pub.dev/packages/image_picker):

```dart
final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
if (picked == null) return;
final png = await ImageStoryEditor.open(
  context,
  image: MemoryImage(await picked.readAsBytes()), // works on every platform
);
```

### Keep uploads small

Phone photos are often 12 megapixels or more. Exporting at that size is slow and produces a large PNG. For sharing, cap the size:

```dart
final png = await ImageStoryEditor.open(
  context,
  image: FileImage(file),
  maxOutputSize: 1080, // longest side, in pixels
);
```

### Ask before discarding edits

The close button calls your `onCancel`, so you can confirm there. To also catch the system back gesture, wrap the editor in a `PopScope`:

```dart
PopScope(
  canPop: false,
  onPopInvokedWithResult: (didPop, _) async {
    if (didPop) return;
    if (await confirmDiscard(context)) Navigator.of(context).pop();
  },
  child: ImageStoryEditor(
    image: FileImage(file),
    onDone: (png) => Navigator.of(context).pop(png),
    onCancel: () async {
      if (await confirmDiscard(context)) Navigator.of(context).pop();
    },
  ),
)
```

### Send a JPEG instead of a PNG

The editor exports PNG. To convert, decode and re-encode with the [`image`](https://pub.dev/packages/image) package:

```dart
import 'package:image/image.dart' as img;

final jpeg = img.encodeJpg(img.decodePng(png)!, quality: 85);
```

## Testing your app

The editor runs in widget tests. Decoding and exporting images are real asynchronous work, so run those steps inside `tester.runAsync`:

```dart
testWidgets('edits and returns a PNG', (tester) async {
  Uint8List? result;
  await tester.runAsync(() async {
    await tester.pumpWidget(MaterialApp(
      home: ImageStoryEditor(
        image: MemoryImage(testPngBytes),
        onDone: (png) => result = png,
      ),
    ));
    await Future<void>.delayed(const Duration(milliseconds: 200)); // decode
  });
  await tester.pump();

  await tester.runAsync(() async {
    await tester.tap(find.byTooltip('Done'));
    await tester.pump();
    await Future<void>.delayed(const Duration(milliseconds: 500)); // export
  });

  expect(result, isNotNull);
});
```

Every button has a tooltip (`'Close'`, `'Undo'`, `'Delete'`, `'Crop and rotate'`, `'Add text'`, `'Draw'`, `'Stop drawing'`, `'Eraser'`, `'Done'`), so `find.byTooltip` finds them.

## Troubleshooting

**The editor shows "Could not load the image."**
The `ImageProvider` failed: the file doesn't exist, the bytes aren't an image, or the network request failed. Check that `Image(image: yourProvider)` shows it.

**Exporting takes a few seconds.**
The image is large. Set `maxOutputSize`, for example to `1080` or `2048`.

**On the web, a `NetworkImage` loads but the export fails.**
The image server must allow cross-origin requests (CORS) for Flutter to read its pixels. Download the bytes yourself and pass a `MemoryImage`, or serve the image with CORS headers.

**Text I moved can't be moved any more after a crop.**
Cropping flattens the drawing and text into the image. Add or adjust text after cropping, or undo the crop.

## Limitations

* One image per editor.
* Cropping flattens earlier drawing and text into the image.
* Output is PNG; see [Send a JPEG instead of a PNG](#send-a-jpeg-instead-of-a-png).
* No stickers, filters or shapes yet.
* The editor's labels are in English.

Ideas, issues and pull requests are welcome on [GitHub](https://github.com/lakshmanaprabhu/image_story_editor/issues).

## Credits and licence

MIT licensed. Drawing, text and export are built on [flutter_painter](https://pub.dev/packages/flutter_painter) by Omar Hurani, and cropping on [crop_image](https://pub.dev/packages/crop_image) by Tramontana; both are MIT licensed. The sample photo in the example app is generated by its author for this package.
