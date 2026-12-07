import 'dart:math' as math;

import 'package:flutter/material.dart';

/// T16 — a grey track with a teal arc that sweeps [progress] of a full turn.
class RingPainter extends CustomPainter {
  RingPainter(this.progress, {this.stroke = 14});

  /// 0 = nothing drawn, 1 = the whole circle.
  final double progress;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - stroke) / 2;

    final track = Paint()
      ..color = Colors.grey.shade300
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawCircle(center, radius, track);

    final arc = Paint()
      ..color = Colors.teal
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2, // start at the top
      progress * 2 * math.pi,
      false,
      arc,
    );
  }

  /// Repaint only when the sweep itself changed.
  @override
  bool shouldRepaint(RingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.stroke != stroke;
}
