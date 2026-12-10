import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_painter/flutter_painter.dart';

import 'color_slider.dart';
import 'crop_page.dart';

/// The editing tools [ImageStoryEditor] can offer in its top bar.
///
/// Undo, delete, cancel and done are always available; these are the
/// optional ones. Pass a subset to [ImageStoryEditor.tools] to hide the rest.
enum StoryEditorTool {
  /// Crop to a free or fixed aspect ratio, and rotate in quarter turns.
  crop,

  /// Free-hand drawing with a colour slider, brush sizes and an eraser.
  draw,

  /// Text that can be moved, scaled, rotated and edited.
  text,
}

/// A full-screen, story-style editor for one image.
///
/// The user can crop and rotate the image, draw and erase on it, and add
/// text that they can move, pinch to resize and rotate. Every step can be
/// undone. When the user taps the done button, [onDone] receives the edited
/// image as PNG bytes.
///
/// The simplest way to show it is [ImageStoryEditor.open], which pushes it as
/// a page and returns the bytes. Use the widget directly to put it in your
/// own route:
///
/// ```dart
/// Navigator.of(context).push(MaterialPageRoute(
///   builder: (context) => ImageStoryEditor(
///     image: FileImage(file),
///     onDone: (png) {
///       Navigator.of(context).pop();
///       upload(png);
///     },
///     onCancel: () => Navigator.of(context).pop(),
///   ),
/// ));
/// ```
///
/// The editor fills the space it is given, so give it a whole screen.
/// It is built for touch, and also works with a mouse.
///
/// Cropping flattens the drawing and text made so far into the image:
/// after a crop they can no longer be moved, and undo first undoes the crop.
class ImageStoryEditor extends StatefulWidget {
  /// Creates an editor for [image].
  ///
  /// [brushSizes] must not be empty, and [maxOutputSize], if given, must be
  /// greater than zero.
  const ImageStoryEditor({
    super.key,
    required this.image,
    required this.onDone,
    this.onCancel,
    this.tools = const {
      StoryEditorTool.crop,
      StoryEditorTool.text,
      StoryEditorTool.draw,
    },
    this.brushSizes = const [4, 8, 14, 22],
    this.textStyle = const TextStyle(fontSize: 32, fontWeight: FontWeight.w600),
    this.maxOutputSize,
    this.backgroundColor = Colors.black,
  }) : assert(brushSizes.length > 0, 'brushSizes must not be empty'),
       assert(
         maxOutputSize == null || maxOutputSize > 0,
         'maxOutputSize must be greater than zero',
       );

  /// The image to edit, such as `FileImage(file)`, `MemoryImage(bytes)`,
  /// `NetworkImage(url)` or `AssetImage(name)`.
  final ImageProvider image;

  /// Called with the edited image, encoded as PNG, when the user taps done.
  ///
  /// The editor does not close itself: pop the route here if it should.
  final ValueChanged<Uint8List> onDone;

  /// Called when the user taps the close button. If `null`, no close button
  /// is shown.
  ///
  /// The editor does not close itself: pop the route here if it should.
  final VoidCallback? onCancel;

  /// The optional tools to show. Defaults to all of them.
  final Set<StoryEditorTool> tools;

  /// The brush widths offered when drawing, in logical pixels on screen.
  /// Defaults to `[4, 8, 14, 22]`; the second one is selected at the start.
  final List<double> brushSizes;

  /// The style of new text. Its colour is replaced by the colour picked on
  /// the slider; if it has no shadows, a soft shadow is added so white text
  /// stays readable on light photos.
  final TextStyle textStyle;

  /// The largest width or height of the exported image, in pixels.
  ///
  /// By default the export has the same size as the (cropped) source image.
  /// Set this to make large photos faster to export and smaller to upload,
  /// for example `1080` for a typical story size.
  final double? maxOutputSize;

  /// The colour behind the image.
  final Color backgroundColor;

  /// Pushes an [ImageStoryEditor] for [image] as a full-screen page and
  /// returns the edited image as PNG bytes, or `null` if the user closed it.
  ///
  /// The other parameters are the same as the constructor's.
  ///
  /// ```dart
  /// final png = await ImageStoryEditor.open(context, image: FileImage(file));
  /// if (png != null) await File(outPath).writeAsBytes(png);
  /// ```
  static Future<Uint8List?> open(
    BuildContext context, {
    required ImageProvider image,
    Set<StoryEditorTool> tools = const {
      StoryEditorTool.crop,
      StoryEditorTool.text,
      StoryEditorTool.draw,
    },
    List<double> brushSizes = const [4, 8, 14, 22],
    TextStyle textStyle = const TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.w600,
    ),
    double? maxOutputSize,
    Color backgroundColor = Colors.black,
  }) {
    return Navigator.of(context).push<Uint8List>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (context) => ImageStoryEditor(
          image: image,
          onDone: (png) => Navigator.of(context).pop(png),
          onCancel: () => Navigator.of(context).pop(),
          tools: tools,
          brushSizes: brushSizes,
          textStyle: textStyle,
          maxOutputSize: maxOutputSize,
          backgroundColor: backgroundColor,
        ),
      ),
    );
  }

  @override
  State<ImageStoryEditor> createState() => _ImageStoryEditorState();
}

enum _Mode { view, draw, erase }

class _ImageStoryEditorState extends State<ImageStoryEditor> {
  final _textFocus = FocusNode();

  /// The image being edited: the source, or the result of the last crop.
  ui.Image? _image;
  PainterController? _controller;

  /// The images from before each crop, for undo.
  final _cropHistory = <ui.Image>[];

  Object? _loadError;
  _Mode _mode = _Mode.view;
  double _colorPosition = 0; // white
  late int _brushIndex = widget.brushSizes.length > 1 ? 1 : 0;
  bool _busy = false;

  Color get _color => colorAt(_colorPosition);
  double get _brushSize => widget.brushSizes[_brushIndex];

  @override
  void initState() {
    super.initState();
    _textFocus.addListener(_rebuild);
    _load();
  }

  @override
  void didUpdateWidget(ImageStoryEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.image != oldWidget.image) {
      _cropHistory.clear();
      _load();
    }
    if (_brushIndex >= widget.brushSizes.length) {
      _brushIndex = widget.brushSizes.length - 1;
      _controller?.freeStyleStrokeWidth = _brushSize;
    }
  }

  @override
  void dispose() {
    _textFocus
      ..removeListener(_rebuild)
      ..dispose();
    _controller
      ?..removeListener(_rebuild)
      ..dispose();
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  Future<void> _load() async {
    final provider = widget.image;
    try {
      final image = await _decode(provider);
      if (!mounted || provider != widget.image) return;
      setState(() {
        _loadError = null;
        _setImage(image);
      });
    } catch (error) {
      if (!mounted || provider != widget.image) return;
      setState(() => _loadError = error);
    }
  }

  /// Decodes [provider] into a [ui.Image] the editor owns.
  static Future<ui.Image> _decode(ImageProvider provider) {
    final completer = Completer<ui.Image>();
    final stream = provider.resolve(ImageConfiguration.empty);
    late final ImageStreamListener listener;
    listener = ImageStreamListener(
      (info, _) {
        stream.removeListener(listener);
        if (!completer.isCompleted) completer.complete(info.image.clone());
        info.dispose();
      },
      onError: (error, stackTrace) {
        stream.removeListener(listener);
        if (!completer.isCompleted) completer.completeError(error, stackTrace);
      },
    );
    stream.addListener(listener);
    return completer.future;
  }

  /// Starts editing [image] with a fresh painter. Call inside setState.
  void _setImage(ui.Image image) {
    final old = _controller;
    if (old != null) {
      old.removeListener(_rebuild);
      // The old painter is still mounted until this frame ends.
      WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    }
    _image = image;
    _mode = _Mode.view;
    _controller = PainterController(
      settings: PainterSettings(
        text: TextSettings(focusNode: _textFocus, textStyle: _textStyle()),
        freeStyle: FreeStyleSettings(color: _color, strokeWidth: _brushSize),
      ),
      background: ImageBackgroundDrawable(image: image),
    )..addListener(_rebuild);
  }

  TextStyle _textStyle() {
    final style = widget.textStyle.copyWith(color: _color);
    if (style.shadows != null) return style;
    return style.copyWith(
      shadows: const [Shadow(color: Colors.black54, blurRadius: 6)],
    );
  }

  void _setColor(double position) {
    setState(() => _colorPosition = position);
    _controller
      ?..freeStyleColor = _color
      ..textStyle = _textStyle();
  }

  void _setBrush(int index) {
    setState(() => _brushIndex = index);
    _controller?.freeStyleStrokeWidth = _brushSize;
  }

  void _setMode(_Mode mode) {
    final controller = _controller;
    if (controller == null) return;
    setState(() => _mode = mode);
    controller.freeStyleMode = switch (mode) {
      _Mode.view => FreeStyleMode.none,
      _Mode.draw => FreeStyleMode.draw,
      _Mode.erase => FreeStyleMode.erase,
    };
    if (mode != _Mode.view) controller.deselectObjectDrawable();
  }

  void _addText() {
    _setMode(_Mode.view);
    _controller
      ?..textStyle = _textStyle()
      ..addText();
  }

  bool get _canUndo =>
      (_controller?.canUndo ?? false) || _cropHistory.isNotEmpty;

  void _undo() {
    final controller = _controller;
    if (controller == null) return;
    if (controller.canUndo) {
      controller.undo();
    } else if (_cropHistory.isNotEmpty) {
      setState(() => _setImage(_cropHistory.removeLast()));
    }
  }

  /// Commits any text being typed and clears the selection, so the export
  /// matches what the user sees.
  Future<void> _finishEditing() async {
    if (_textFocus.hasFocus) {
      _textFocus.unfocus();
      await WidgetsBinding.instance.endOfFrame;
    }
    _controller?.deselectObjectDrawable();
  }

  /// Renders the image with everything drawn on it, at its own size or
  /// at most [maxSize] on its longest side.
  Future<ui.Image> _render({double? maxSize}) {
    final image = _image!;
    var size = Size(image.width.toDouble(), image.height.toDouble());
    if (maxSize != null && size.longestSide > maxSize) {
      size = size * (maxSize / size.longestSide);
    }
    return _controller!.renderImage(size);
  }

  Future<void> _crop() async {
    if (_busy) return;
    await _finishEditing();
    _setMode(_Mode.view);
    setState(() => _busy = true);
    final ui.Image flat;
    try {
      flat = await _render();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (!mounted) return;
    final cropped = await Navigator.of(context).push<ui.Image>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (context) => CropPage(image: flat),
      ),
    );
    if (cropped == null || !mounted) return;
    setState(() {
      _cropHistory.add(_image!);
      _setImage(cropped);
    });
  }

  Future<void> _done() async {
    if (_busy || _controller == null) return;
    await _finishEditing();
    if (!mounted) return;
    setState(() => _busy = true);
    try {
      final rendered = await _render(maxSize: widget.maxOutputSize);
      final data = await rendered.toByteData(format: ui.ImageByteFormat.png);
      rendered.dispose();
      if (data == null) throw StateError('PNG encoding returned no data.');
      if (!mounted) return;
      widget.onDone(data.buffer.asUint8List());
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(content: Text('Could not save the edited image.')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final image = _image;
    final ready = controller != null && image != null && !_busy;
    final editingText = _textFocus.hasFocus;
    final drawing = _mode != _Mode.view;
    final selected = controller?.selectedObjectDrawable;

    final Widget canvas;
    if (_loadError != null) {
      canvas = const Center(
        child: Text(
          'Could not load the image.',
          style: TextStyle(color: Colors.white),
        ),
      );
    } else if (controller == null || image == null) {
      canvas = const Center(child: CircularProgressIndicator());
    } else {
      canvas = Center(
        child: AspectRatio(
          aspectRatio: image.width / image.height,
          child: FlutterPainter(
            key: ObjectKey(controller),
            controller: controller,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: widget.backgroundColor,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                _topBar(
                  ready: ready,
                  drawing: drawing,
                  editingText: editingText,
                  canDelete: selected != null && !editingText,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: canvas,
                  ),
                ),
                // Always the same height, so the image never jumps.
                SizedBox(height: 64, child: drawing ? _brushBar() : null),
              ],
            ),
            if (ready && (drawing || editingText))
              Positioned(
                right: 4,
                top: 72,
                child: ColorSlider(
                  position: _colorPosition,
                  onChanged: _setColor,
                ),
              ),
            if (_busy)
              const Positioned.fill(
                child: ColoredBox(
                  color: Colors.black38,
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _topBar({
    required bool ready,
    required bool drawing,
    required bool editingText,
    required bool canDelete,
  }) {
    final tools = widget.tools;
    if (editingText) {
      // While typing, the only action is to finish the text.
      return SizedBox(
        height: 64,
        child: Row(
          children: [
            const Spacer(),
            TextButton(
              onPressed: _textFocus.unfocus,
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                textStyle: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              child: const Text('Done'),
            ),
            const SizedBox(width: 8),
          ],
        ),
      );
    }
    return SizedBox(
      height: 64,
      child: Row(
        children: [
          const SizedBox(width: 8),
          if (widget.onCancel != null)
            _BarButton(
              icon: Icons.close,
              tooltip: 'Close',
              onPressed: _busy ? null : widget.onCancel,
            ),
          const Spacer(),
          if (_canUndo)
            _BarButton(
              icon: Icons.undo,
              tooltip: 'Undo',
              onPressed: ready ? _undo : null,
            ),
          if (canDelete)
            _BarButton(
              icon: Icons.delete_outline,
              tooltip: 'Delete',
              onPressed: ready
                  ? () => _controller?.removeSelectedObjectDrawable()
                  : null,
            ),
          if (tools.contains(StoryEditorTool.crop))
            _BarButton(
              icon: Icons.crop_rotate,
              tooltip: 'Crop and rotate',
              onPressed: ready ? _crop : null,
            ),
          if (tools.contains(StoryEditorTool.text))
            _BarButton(
              icon: Icons.text_fields,
              tooltip: 'Add text',
              onPressed: ready && !editingText ? _addText : null,
            ),
          if (tools.contains(StoryEditorTool.draw))
            _BarButton(
              icon: Icons.brush,
              tooltip: drawing ? 'Stop drawing' : 'Draw',
              selected: drawing,
              onPressed: ready
                  ? () => _setMode(drawing ? _Mode.view : _Mode.draw)
                  : null,
            ),
          const SizedBox(width: 8),
          IconButton.filled(
            tooltip: 'Done',
            onPressed: ready && _loadError == null ? _done : null,
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
            ),
            icon: const Icon(Icons.check),
          ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }

  Widget _brushBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < widget.brushSizes.length; i++)
          _BrushDot(
            size: widget.brushSizes[i],
            color: _color,
            selected: _mode == _Mode.draw && i == _brushIndex,
            onTap: () {
              _setBrush(i);
              _setMode(_Mode.draw);
            },
          ),
        const SizedBox(width: 8),
        _BarButton(
          icon: Icons.auto_fix_normal,
          tooltip: 'Eraser',
          selected: _mode == _Mode.erase,
          onPressed: () =>
              _setMode(_mode == _Mode.erase ? _Mode.draw : _Mode.erase),
        ),
      ],
    );
  }
}

class _BarButton extends StatelessWidget {
  const _BarButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.selected = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: IconButton(
        tooltip: tooltip,
        isSelected: selected,
        onPressed: onPressed,
        icon: Icon(icon),
        style: IconButton.styleFrom(
          foregroundColor: selected ? Colors.black : Colors.white,
          backgroundColor: selected ? Colors.white : Colors.black38,
          disabledForegroundColor: Colors.white38,
        ),
      ),
    );
  }
}

class _BrushDot extends StatelessWidget {
  const _BrushDot({
    required this.size,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final double size;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dot = size.clamp(6.0, 30.0);
    return Semantics(
      button: true,
      selected: selected,
      label: 'Brush size ${size.round()}',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? Colors.white : Colors.white24,
              width: 2,
            ),
          ),
          child: Container(
            width: dot,
            height: dot,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white54),
            ),
          ),
        ),
      ),
    );
  }
}
