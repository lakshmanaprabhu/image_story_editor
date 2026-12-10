import 'dart:ui' as ui;

import 'package:crop_image/crop_image.dart';
import 'package:flutter/material.dart';

/// A full-screen page to crop and rotate [image].
///
/// Pops with the cropped [ui.Image], or with `null` if the user cancels.
class CropPage extends StatefulWidget {
  /// Creates a crop page for [image].
  const CropPage({super.key, required this.image});

  /// The image to crop.
  final ui.Image image;

  @override
  State<CropPage> createState() => _CropPageState();
}

class _CropPageState extends State<CropPage> {
  final _controller = CropController();
  double? _aspectRatio;
  bool _busy = false;

  /// The aspect ratios offered, by label. `null` is a free crop.
  static const _ratios = <String, double?>{
    'Free': null,
    '1:1': 1,
    '4:5': 4 / 5,
    '9:16': 9 / 16,
    '16:9': 16 / 9,
  };

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _done() async {
    setState(() => _busy = true);
    final cropped = await _controller.croppedBitmap();
    if (!mounted) return;
    Navigator.of(context).pop(cropped);
  }

  void _setRatio(double? ratio) {
    setState(() => _aspectRatio = ratio);
    _controller.aspectRatio = ratio;
    if (ratio == null) _controller.crop = const Rect.fromLTWH(0, 0, 1, 1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  TextButton(
                    onPressed: _busy ? null : () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(foregroundColor: Colors.white),
                    child: const Text('Cancel'),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: _busy ? null : _done,
                    style: TextButton.styleFrom(foregroundColor: Colors.white),
                    child: const Text(
                      'Done',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: CropImage(
                controller: _controller,
                image: Image(image: UiImageProvider(widget.image)),
                paddingSize: 16,
                alwaysMove: true,
                gridColor: Colors.white70,
              ),
            ),
            SizedBox(
              height: 56,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                children: [
                  IconButton(
                    tooltip: 'Rotate left',
                    color: Colors.white,
                    icon: const Icon(Icons.rotate_left),
                    onPressed: _busy ? null : _controller.rotateLeft,
                  ),
                  IconButton(
                    tooltip: 'Rotate right',
                    color: Colors.white,
                    icon: const Icon(Icons.rotate_right),
                    onPressed: _busy ? null : _controller.rotateRight,
                  ),
                  const SizedBox(width: 8),
                  for (final entry in _ratios.entries)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Center(
                        child: ChoiceChip(
                          label: Text(entry.key),
                          selected: _aspectRatio == entry.value,
                          onSelected: _busy
                              ? null
                              : (_) => _setRatio(entry.value),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
