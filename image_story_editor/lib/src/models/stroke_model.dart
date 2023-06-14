import 'package:flutter/material.dart';
import 'package:image_story_editor/src/models/stroke_options_model.dart';
import 'package:perfect_freehand/perfect_freehand.dart';

class Stroke {
  final List<Point> points;
  final Color color;
  final StrokeOptions options;
  const Stroke(this.points, this.color, this.options);
}
