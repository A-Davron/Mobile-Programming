import 'package:flutter/material.dart';

/// 5 · Explicit — you own the AnimationController (3.1, T8).
class ExplicitDemo extends StatefulWidget {
  const ExplicitDemo({super.key});

  @override
  State<ExplicitDemo> createState() => _ExplicitDemoState();
}

class _ExplicitDemoState extends State<ExplicitDemo>
    with SingleTickerProviderStateMixin {
  // 1. SingleTickerProviderStateMixin: this State owns exactly one ticker.
  late final AnimationController _controller = AnimationController(
    vsync: this, // 2. one tick per screen refresh, muted while hidden
    duration: const Duration(seconds: 2),
  );
  // 3. CurvedAnimation wraps the controller's linear 0..1.
  late final Animation<double> _turns =
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut);

  AnimationStatus _status = AnimationStatus.dismissed;

  @override
  void initState() {
    super.initState();
    // T8 · the latest status, straight from the controller.
    _controller.addStatusListener((status) {
      if (mounted) setState(() => _status = status);
    });
  }

  @override
  void dispose() {
    _controller.dispose(); // 4. a controller owns a ticker: always dispose
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Explicit animation')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 5. RotationTransition rebuilds only its own subtree.
            RotationTransition(turns: _turns, child: const FlutterLogo(size: 120)),
            const SizedBox(height: 16),
            AnimatedBuilder(
              animation: _controller,
              builder: (context, _) =>
                  Text('${(_controller.value * 100).round()} %'),
            ),
            const SizedBox(height: 8),
            Text('status: ${_status.name}'),
            // T8 · the slider scrubs the controller by hand.
            AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => Slider(
                value: _controller.value,
                onChanged: (value) => _controller.value = value,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: OverflowBar(
            alignment: MainAxisAlignment.center,
            spacing: 8,
            children: [
              FilledButton(
                onPressed: () => _controller.forward(),
                child: const Text('Forward'),
              ),
              FilledButton(
                onPressed: () => _controller.reverse(),
                child: const Text('Reverse'),
              ),
              FilledButton(
                onPressed: () => _controller.repeat(),
                child: const Text('Repeat'),
              ),
              FilledButton(
                onPressed: () => _controller.repeat(reverse: true), // T8
                child: const Text('Repeat ⇄'),
              ),
              OutlinedButton(
                onPressed: () => _controller.stop(),
                child: const Text('Stop'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
