import 'package:flutter/material.dart';

/// 5 · Explicit — filled in during Part 3 (T8) of the lab sheet.
class ExplicitDemo extends StatelessWidget {
  const ExplicitDemo({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Explicit animation')),
        body: const Placeholder(),
      );
}
