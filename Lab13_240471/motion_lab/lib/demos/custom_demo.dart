import 'package:flutter/material.dart';

import '../widgets/dots_painter.dart';
import '../widgets/ring_painter.dart';
import '../widgets/wave_painter.dart';

/// 6 · Custom — CustomPainter driven by a controller (5.1, T16, T17).
class CustomDemo extends StatefulWidget {
  const CustomDemo({super.key});

  @override
  State<CustomDemo> createState() => _CustomDemoState();
}

class _CustomDemoState extends State<CustomDemo>
    with SingleTickerProviderStateMixin {
  // 4. ..repeat() starts the loop as soon as the controller is created.
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(seconds: 2))
        ..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Custom animation')),
        body: ListView(
          children: [
            SizedBox(
              height: 220,
              child: CustomPaint(
                painter: WavePainter(_controller, Colors.teal),
                child: const SizedBox.expand(),
              ),
            ),
            const SizedBox(height: 24),

            // T16 · the progress ring, animated once to 0.75.
            Center(
              child: SizedBox(
                width: 160,
                height: 160,
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: 0.75),
                  duration: const Duration(milliseconds: 1200),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, child) => CustomPaint(
                    painter: RingPainter(value),
                    child: Center(
                      child: Text(
                        '${(value * 100).round()} %',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // T17 · three dots from the same repeating controller.
            SizedBox(
              height: 60,
              child: CustomPaint(
                painter: DotsPainter(_controller, Colors.teal),
                child: const SizedBox.expand(),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      );
}
