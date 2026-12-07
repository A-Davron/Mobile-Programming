import 'package:animations/animations.dart';
import 'package:flutter/material.dart';

/// 3 · Pre-canned — Material motion from the animations package (4.2, T13).
class PrecannedDemo extends StatefulWidget {
  const PrecannedDemo({super.key});

  @override
  State<PrecannedDemo> createState() => _PrecannedDemoState();
}

class _PrecannedDemoState extends State<PrecannedDemo> {
  int _tab = 0;

  Widget get _body => switch (_tab) {
        0 => const Inbox(key: ValueKey('inbox')),
        1 => const Starred(key: ValueKey('starred')),
        _ => const Onboarding(key: ValueKey('onboarding')),
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pre-canned (Material motion)')),
      body: PageTransitionSwitcher( // 3. animates when the child's key changes
        transitionBuilder: (child, primary, secondary) => FadeThroughTransition(
          animation: primary,
          secondaryAnimation: secondary,
          child: child,
        ),
        child: _body,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.inbox), label: 'Inbox'),
          NavigationDestination(icon: Icon(Icons.star), label: 'Starred'),
          NavigationDestination(
            icon: Icon(Icons.waving_hand),
            label: 'Onboarding',
          ),
        ],
      ),
    );
  }
}

class Inbox extends StatelessWidget {
  const Inbox({super.key});

  @override
  Widget build(BuildContext context) => ListView(
        children: [
          for (var i = 1; i <= 5; i++)
            OpenContainer( // 4. the tile grows into the page and back
              closedBuilder: (context, open) =>
                  ListTile(title: Text('Message $i'), onTap: open),
              openBuilder: (context, close) => Scaffold(
                appBar: AppBar(title: Text('Message $i')),
                body: const Center(child: Text('The tile grew into this page.')),
              ),
            ),
        ],
      );
}

class Starred extends StatelessWidget {
  const Starred({super.key});

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('No starred messages'),
            const SizedBox(height: 16),
            // T13 · showModal with the Material fade-through-scale pattern.
            FilledButton(
              onPressed: () => showModal<void>(
                context: context,
                configuration: const FadeScaleTransitionConfiguration(),
                builder: (context) => AlertDialog(
                  title: const Text('Fade and scale'),
                  content: const Text(
                    'showModal opened this with FadeScaleTransitionConfiguration '
                    'instead of the default dialog transition.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Close'),
                    ),
                  ],
                ),
              ),
              child: const Text('Open modal'),
            ),
          ],
        ),
      );
}

/// T13 · three steps, Back and Next, with a horizontal shared axis.
class Onboarding extends StatefulWidget {
  const Onboarding({super.key});

  @override
  State<Onboarding> createState() => _OnboardingState();
}

class _OnboardingState extends State<Onboarding> {
  static const _steps = [
    ('Welcome', Icons.waving_hand, 'Three screens on one axis.'),
    ('Pick a theme', Icons.palette, 'Next moves forward along the x axis.'),
    ('All set', Icons.check_circle, 'Back plays the same motion in reverse.'),
  ];

  int _step = 0;
  bool _reverse = false;

  void _go(int next) => setState(() {
        _reverse = next < _step; // tells the transition which way to run
        _step = next;
      });

  @override
  Widget build(BuildContext context) {
    final (title, icon, body) = _steps[_step];
    return Column(
      children: [
        Expanded(
          child: PageTransitionSwitcher(
            reverse: _reverse,
            transitionBuilder: (child, primary, secondary) =>
                SharedAxisTransition(
              animation: primary,
              secondaryAnimation: secondary,
              transitionType: SharedAxisTransitionType.horizontal,
              child: child,
            ),
            child: Column(
              key: ValueKey<int>(_step),
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 96, color: Theme.of(context).colorScheme.primary),
                const SizedBox(height: 16),
                Text(title, style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text(body),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              OutlinedButton(
                onPressed: _step == 0 ? null : () => _go(_step - 1),
                child: const Text('Back'),
              ),
              Text('${_step + 1} / ${_steps.length}'),
              FilledButton(
                onPressed:
                    _step == _steps.length - 1 ? null : () => _go(_step + 1),
                child: const Text('Next'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
