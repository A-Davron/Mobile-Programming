import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:rive/rive.dart';

/// 7 · Lottie / Rive — animations drawn in a design tool (5.2, T18, T19).
class DesignerDemo extends StatefulWidget {
  const DesignerDemo({super.key});

  @override
  State<DesignerDemo> createState() => _DesignerDemoState();
}

class _DesignerDemoState extends State<DesignerDemo>
    with SingleTickerProviderStateMixin {
  // 5. Lottie with your own controller: you decide when it plays.
  late final AnimationController _lottie = AnimationController(vsync: this);
  bool _liked = false;

  /// T19 · the number input of the Rive state machine.
  SMINumber? _level;

  @override
  void dispose() {
    _lottie.dispose();
    super.dispose();
  }

  /// T18 · tap plays forward, a second tap plays it in reverse.
  void _toggleLike() {
    setState(() => _liked = !_liked);
    if (_liked) {
      _lottie.forward();
    } else {
      _lottie.reverse();
    }
  }

  void _onRiveInit(Artboard artboard) {
    final controller =
        StateMachineController.fromArtboard(artboard, "Designer's Test");
    if (controller == null) return;
    artboard.addController(controller);
    _level = controller.findInput<double>('Level') as SMINumber?;
  }

  void _setLevel(double value) => _level?.value = value;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lottie and Rive')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Lottie: exported from After Effects as JSON'),
          const SizedBox(height: 8),
          Center(
            child: GestureDetector(
              onTap: _toggleLike,
              child: Lottie.asset(
                'assets/lottie/like_button.json',
                controller: _lottie,
                height: 160,
                onLoaded: (composition) {
                  // 6. only the JSON knows how long the animation is.
                  _lottie.duration = composition.duration;
                },
              ),
            ),
          ),
          Center(child: Text(_liked ? 'Liked' : 'Tap the heart')),
          const SizedBox(height: 24),

          const Text('Rive: a .riv file with its own state machine'),
          const SizedBox(height: 8),
          SizedBox(
            height: 240,
            // 7. a Rive file carries its own animations and state machines.
            child: RiveAnimation.asset(
              'assets/rive/skills.riv',
              fit: BoxFit.contain,
              onInit: _onRiveInit,
            ),
          ),
          OverflowBar(
            alignment: MainAxisAlignment.center,
            spacing: 8,
            children: [
              FilledButton(
                onPressed: () => _setLevel(0),
                child: const Text('Beginner'),
              ),
              FilledButton(
                onPressed: () => _setLevel(1),
                child: const Text('Intermediate'),
              ),
              FilledButton(
                onPressed: () => _setLevel(2),
                child: const Text('Expert'),
              ),
            ],
          ),
          const SizedBox(height: 24),

          const Text('Rive from the network (sample 5.2)'),
          const SizedBox(height: 8),
          SizedBox(
            height: 240,
            child: RiveAnimation.network(
              'https://cdn.rive.app/animations/vehicles.riv',
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }
}
