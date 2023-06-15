import 'package:flutter/material.dart';
import 'package:perfect_freehand/perfect_freehand.dart';

import 'stroke_options_model.dart';

class Stroke {
  final List<Point> points;
  final Color color;
  final StrokeOptions options;
  const Stroke(this.points, this.color, this.options);
}
