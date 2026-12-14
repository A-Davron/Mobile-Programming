import 'package:flutter/material.dart';

/// 4 · Implicit — AnimatedContainer, AnimatedOpacity, AnimatedPadding,
/// AnimatedAlign, AnimatedDefaultTextStyle and AnimatedSwitcher (T4, T5).
class ImplicitDemo extends StatefulWidget {
  const ImplicitDemo({super.key});

  @override
  State<ImplicitDemo> createState() => _ImplicitDemoState();
}

class _ImplicitDemoState extends State<ImplicitDemo> {
  bool _big = false;
  int _count = 0;

  void _toggle() => setState(() {
        _big = !_big; // 3. one flag drives every implicit widget below
        _count++;
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Implicit animations')),
      body: SingleChildScrollView(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 16),
              AnimatedContainer(
                key: const ValueKey('box'),
                duration: const Duration(milliseconds: 600), // 1.
                curve: Curves.easeInOut,
                width: _big ? 220 : 100, // 2.
                height: _big ? 220 : 100,
                decoration: BoxDecoration(
                  color: _big ? Colors.teal : Colors.orange,
                  borderRadius: BorderRadius.circular(_big ? 48 : 8),
                ),
              ),
              const SizedBox(height: 24),
              AnimatedOpacity(
                opacity: _big ? 1.0 : 0.2,
                duration: const Duration(milliseconds: 400),
                child: const Text('Hello, motion!'),
              ),

              // T5 · the counter under the box, swapped with a fade + scale.
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(scale: animation, child: child),
                ),
                child: Text(
                  '$_count',
                  // Remove this key and the switcher sees the same widget:
                  // the number jumps with no transition at all.
                  key: ValueKey<int>(_count),
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),

              // T4 · three more implicit widgets on the same flag.
              AnimatedPadding(
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOutBack, // overshoots, then settles back
                padding: EdgeInsets.only(left: _big ? 160 : 0, top: 8, bottom: 8),
                child: const Icon(Icons.star, size: 32, color: Colors.amber),
              ),
              SizedBox(
                height: 64,
                width: double.infinity,
                child: AnimatedAlign(
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeInOut,
                  alignment: _big ? Alignment.centerRight : Alignment.centerLeft,
                  child: const FlutterLogo(size: 48),
                ),
              ),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeInOut,
                style: TextStyle(
                  fontSize: _big ? 28 : 14,
                  fontWeight: _big ? FontWeight.bold : FontWeight.normal,
                  color: _big ? Colors.teal : Colors.orange,
                ),
                child: const Text('the style animates too'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _toggle,
        child: const Icon(Icons.play_arrow),
      ),
    );
  }
}
