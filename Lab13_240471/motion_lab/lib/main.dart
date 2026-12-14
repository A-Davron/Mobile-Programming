import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart' show timeDilation;

import 'demos/animated_list_demo.dart';
import 'demos/custom_demo.dart';
import 'demos/designer_demo.dart';
import 'demos/explicit_demo.dart';
import 'demos/hero_demo.dart';
import 'demos/implicit_demo.dart';
import 'demos/physics_demo.dart';
import 'demos/precanned_demo.dart';
import 'demos/staggered_demo.dart';
import 'demos/tween_demo.dart';

void main() {
  timeDilation = 1.0; // try 5.0: everything runs 5x slower
  runApp(const MotionLabApp());
}

class MotionLabApp extends StatelessWidget {
  const MotionLabApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Motion Lab',
        theme: ThemeData(colorSchemeSeed: Colors.teal),
        home: const HomeScreen(),
      );
}

class Demo {
  const Demo(this.title, this.builder);
  final String title;
  final WidgetBuilder builder;
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static final demos = <Demo>[
    Demo('1 · Tween', (_) => const TweenDemo()),
    Demo('2 · Physics', (_) => const PhysicsDemo()),
    Demo('3 · Pre-canned', (_) => const PrecannedDemo()),
    Demo('4 · Implicit', (_) => const ImplicitDemo()),
    Demo('5 · Explicit', (_) => const ExplicitDemo()),
    Demo('6 · Custom', (_) => const CustomDemo()),
    Demo('7 · Lottie / Rive', (_) => const DesignerDemo()),
    Demo('8 · Shared element', (_) => const HeroDemo()),
    Demo('9 · Staggered', (_) => const StaggeredDemo()),
    Demo('10 · Animated list', (_) => const AnimatedListDemo()),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Motion Lab')),
        body: ListView(
          children: [
            for (final d in demos)
              ListTile(
                title: Text(d.title),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: d.builder)),
              ),
          ],
        ),
      );
}
