import 'dart:math' as math;

import 'package:flutter/material.dart';

/// T17 — three dots that grow and shrink one after another, from one
/// repeating controller: dot i uses the sine of (progress + i / 3) * 2π.
class DotsPainter extends CustomPainter {
  DotsPainter(this.progress, this.color) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;

  static const count = 3;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final gap = size.width / (count + 1);
    for (var i = 0; i < count; i++) {
      final phase = (progress.value + i / count) * 2 * math.pi;
      final radius = 10 + 6 * math.sin(phase); // 4 … 16, never negative
      canvas.drawCircle(Offset(gap * (i + 1), size.height / 2), radius, paint);
    }
  }

  @override
  bool shouldRepaint(DotsPainter oldDelegate) => oldDelegate.color != color;
}
