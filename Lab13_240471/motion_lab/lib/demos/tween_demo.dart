import 'dart:math' as math;

import 'package:flutter/material.dart';

/// 1 · Tween — TweenAnimationBuilder with a curve picker and a ColorTween (T6).
class TweenDemo extends StatefulWidget {
  const TweenDemo({super.key});

  @override
  State<TweenDemo> createState() => _TweenDemoState();
}

class _TweenDemoState extends State<TweenDemo> {
  double _target = 0;
  Curve _curve = Curves.linear;

  /// T6 · the five curves the picker offers.
  static const _curves = <String, Curve>{
    'linear': Curves.linear,
    'easeIn': Curves.easeIn,
    'easeOutCubic': Curves.easeOutCubic,
    'elasticOut': Curves.elasticOut,
    'bounceOut': Curves.bounceOut,
  };

  void _run(Curve curve) => setState(() {
        _curve = curve;
        _target = _target == 0 ? 1 : 0;
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tween animation')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 300,
              height: 200,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // T6 · the ColorTween behind the logo, grey to teal.
                  TweenAnimationBuilder<Color?>(
                    tween: ColorTween(
                      begin: Colors.grey,
                      end: _target == 0 ? Colors.grey : Colors.teal,
                    ),
                    duration: const Duration(seconds: 1),
                    curve: _curve,
                    builder: (context, color, child) => DecoratedBox(
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const SizedBox.expand(),
                    ),
                  ),
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: _target), // 4.
                    duration: const Duration(seconds: 1),
                    curve: _curve, // 5.
                    builder: (context, value, child) => Transform.translate(
                      offset: Offset(value * 160 - 80, 0),
                      child: Transform.rotate(
                        angle: value * 2 * math.pi,
                        child: child,
                      ),
                    ),
                    child: const FlutterLogo(size: 80), // 6.
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Curve: '),
                DropdownButton<Curve>(
                  value: _curve,
                  items: [
                    for (final entry in _curves.entries)
                      DropdownMenuItem<Curve>(
                        value: entry.value,
                        child: Text(entry.key),
                      ),
                  ],
                  // Picking a curve also runs the animation with it.
                  onChanged: (curve) => curve == null ? null : _run(curve),
                ),
              ],
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _run(_curve), // replay with the chosen curve
        child: const Icon(Icons.play_arrow),
      ),
    );
  }
}
