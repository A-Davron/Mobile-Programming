import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Sample 5.1 — a sine wave repainted on every tick of [progress].
class WavePainter extends CustomPainter {
  // 1. repaint: progress — every tick repaints, no widget is rebuilt.
  WavePainter(this.progress, this.color) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path()..moveTo(0, size.height);
    for (double x = 0; x <= size.width; x++) {
      // 2. adding progress shifts the wave by one wavelength per loop,
      //    so the loop has no visible seam.
      final y = size.height / 2 +
          math.sin((x / size.width + progress.value) * 2 * math.pi) * 20;
      path.lineTo(x, y);
    }
    path
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  // 3. called only when the widget is rebuilt with a new painter object,
  //    never for the frames that come from the animation.
  @override
  bool shouldRepaint(WavePainter oldDelegate) => oldDelegate.color != color;
}
