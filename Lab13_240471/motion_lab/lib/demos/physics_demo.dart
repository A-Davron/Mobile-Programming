import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

/// 2 · Physics — simulations instead of durations (3.3, T10).
class PhysicsDemo extends StatefulWidget {
  const PhysicsDemo({super.key});

  @override
  State<PhysicsDemo> createState() => _PhysicsDemoState();
}

class _PhysicsDemoState extends State<PhysicsDemo>
    with TickerProviderStateMixin { // T10 · two controllers, so not Single…
  // 9. unbounded: a spring must be free to overshoot past 1 and come back.
  late final AnimationController _controller =
      AnimationController.unbounded(vsync: this);
  Alignment _dragAlignment = Alignment.center;
  Animation<Alignment> _animation =
      const AlwaysStoppedAnimation(Alignment.center);

  /// T10 · the falling ball: bounded, 0 = top, 1 = bottom.
  late final AnimationController _drop = AnimationController(vsync: this);
  bool _bounced = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() => _dragAlignment = _animation.value));
    _drop.addStatusListener((status) {
      // When the fall is done, answer it with a short spring: the bounce.
      if (status == AnimationStatus.completed && !_bounced) {
        _bounced = true;
        const bounce = SpringDescription(mass: 1, stiffness: 500, damping: 12);
        _drop.animateWith(SpringSimulation(bounce, 1, 1, -3));
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _drop.dispose();
    super.dispose();
  }

  void _runSpring(Offset pixelsPerSecond, Size size) {
    _animation = _controller
        .drive(AlignmentTween(begin: _dragAlignment, end: Alignment.center));
    final velocity = Offset(
      pixelsPerSecond.dx / size.width,
      pixelsPerSecond.dy / size.height,
    ).distance;
    // 10. mass, stiffness and damping decide the shape of the motion.
    const spring = SpringDescription(mass: 1, stiffness: 180, damping: 12);
    // 11. animateWith runs a Simulation; it ends when the spring settles.
    _controller.animateWith(SpringSimulation(spring, 0, 1, -velocity));
  }

  void _dropBall() {
    _bounced = false;
    _drop.value = 0;
    // GravitySimulation(acceleration, start, end, velocity): 0 to 1 in 1 second.
    _drop.animateWith(GravitySimulation(2.0, 0, 1, 0));
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Physics: spring')),
      body: Stack(
        children: [
          GestureDetector(
            onPanDown: (_) => _controller.stop(),
            onPanUpdate: (details) => setState(() {
              _dragAlignment += Alignment(
                details.delta.dx / (size.width / 2),
                details.delta.dy / (size.height / 2),
              );
            }),
            onPanEnd: (details) =>
                _runSpring(details.velocity.pixelsPerSecond, size),
            child: Align(
              alignment: _dragAlignment,
              child: const Card(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: FlutterLogo(size: 96),
                ),
              ),
            ),
          ),
          // T10 · the ball, driven by the gravity simulation then the bounce.
          AnimatedBuilder(
            animation: _drop,
            builder: (context, child) => Align(
              alignment: Alignment(0.75, _drop.value * 2 - 1),
              child: child,
            ),
            child: Container(
              key: const ValueKey('ball'),
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: Colors.teal,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _dropBall,
        icon: const Icon(Icons.arrow_downward),
        label: const Text('Drop'),
      ),
    );
  }
}
