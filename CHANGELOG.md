## 0.1.0

First release on pub.dev.

* `ImageStoryEditor.open(context, image: ...)` opens a full-screen,
  story-style editor and returns the edited image as PNG bytes, or `null` if
  the user closes it.
* `ImageStoryEditor` widget with `onDone` and `onCancel`, for your own routes.
* Draw free-hand with a colour slider, brush sizes and an eraser.
* Add text that can be moved, resized, rotated, edited and deleted.
* Crop (free, 1:1, 4:5, 9:16, 16:9) and rotate in quarter turns.
* Undo every step, including crops.
* Options: `tools`, `brushSizes`, `textStyle`, `maxOutputSize`,
  `backgroundColor`.
* Pure Dart, built on `flutter_painter` and `crop_image`: works on Android,
  iOS, web, macOS, Windows and Linux.
