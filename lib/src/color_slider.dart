import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The colours along the slider, top to bottom.
const List<Color> sliderColors = <Color>[
  Color(0xFFFFFFFF),
  Color(0xFFFF1744),
  Color(0xFFFF9100),
  Color(0xFFFFEA00),
  Color(0xFF00E676),
  Color(0xFF00E5FF),
  Color(0xFF2979FF),
  Color(0xFFD500F9),
  Color(0xFF000000),
];

/// The colour at [position] (0 at the top, 1 at the bottom) of the slider.
Color colorAt(double position) {
  final t = position.clamp(0.0, 1.0) * (sliderColors.length - 1);
  final i = t.floor();
  final next = math.min(i + 1, sliderColors.length - 1);
  return Color.lerp(sliderColors[i], sliderColors[next], t - i)!;
}

/// A vertical colour slider, like the one in story editors.
class ColorSlider extends StatelessWidget {
  /// Creates a slider showing [position], from 0 (top) to 1 (bottom).
  const ColorSlider({
    super.key,
    required this.position,
    required this.onChanged,
    this.height = 240,
  });

  /// Where the thumb is, from 0 (top) to 1 (bottom).
  final double position;

  /// Called with the new position while the user drags or taps.
  final ValueChanged<double> onChanged;

  /// The slider's height.
  final double height;

  static const double _thumbRadius = 14;

  void _update(double dy) {
    final track = height - 2 * _thumbRadius;
    var position = ((dy - _thumbRadius) / track).clamp(0.0, 1.0);
    // Snap the ends, so pure white and pure black are easy to hit.
    if (position < 0.03) position = 0;
    if (position > 0.97) position = 1;
    onChanged(position);
  }

  @override
  Widget build(BuildContext context) {
    final color = colorAt(position);
    final track = height - 2 * _thumbRadius;
    return Semantics(
      label: 'Colour',
      value: '${(position * 100).round()}%',
      increasedValue: '${(math.min(position + 0.1, 1.0) * 100).round()}%',
      decreasedValue: '${(math.max(position - 0.1, 0.0) * 100).round()}%',
      onIncrease: () => onChanged(math.min(position + 0.1, 1.0)),
      onDecrease: () => onChanged(math.max(position - 0.1, 0.0)),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (d) => _update(d.localPosition.dy),
        onVerticalDragStart: (d) => _update(d.localPosition.dy),
        onVerticalDragUpdate: (d) => _update(d.localPosition.dy),
        child: SizedBox(
          width: 2 * _thumbRadius + 8,
          height: height,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              Positioned(
                top: _thumbRadius,
                bottom: _thumbRadius,
                child: Container(
                  width: 10,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(color: Colors.white70),
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: sliderColors,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: position * track,
                child: Container(
                  width: 2 * _thumbRadius,
                  height: 2 * _thumbRadius,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: const [
                      BoxShadow(color: Colors.black45, blurRadius: 4),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
