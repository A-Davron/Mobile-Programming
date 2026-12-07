import 'package:flutter/material.dart';

/// 8 · Shared element — filled in during Part 4 (T12) of the lab sheet.
class HeroDemo extends StatelessWidget {
  const HeroDemo({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Shared element (Hero)')),
        body: const Placeholder(),
      );
}
