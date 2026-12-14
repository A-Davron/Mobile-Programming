import 'package:flutter/material.dart';

/// 9 · Staggered — one controller, several Intervals (3.2, T9).
class StaggeredDemo extends StatefulWidget {
  const StaggeredDemo({super.key});

  @override
  State<StaggeredDemo> createState() => _StaggeredDemoState();
}

class _StaggeredDemoState extends State<StaggeredDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(seconds: 2));

  // 6. Interval(a, b) stretches that slice of the controller to a full 0..1.
  late final Animation<double> _opacity = Tween<double>(begin: 0, end: 1).animate(
    CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.25)),
  );
  late final Animation<double> _width = Tween<double>(begin: 50, end: 200).animate(
    CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.25, 0.6, curve: Curves.easeOut),
    ),
  );
  // 7. Intervals may overlap: this one starts before _width is finished.
  late final Animation<BorderRadius?> _radius = BorderRadiusTween(
    begin: BorderRadius.circular(4),
    end: BorderRadius.circular(75),
  ).animate(
    CurvedAnimation(parent: _controller, curve: const Interval(0.5, 0.8)),
  );
  late final Animation<Color?> _color =
      ColorTween(begin: Colors.indigo, end: Colors.orange).animate(
    CurvedAnimation(parent: _controller, curve: const Interval(0.75, 1.0)),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Staggered animation'),
        actions: [
          IconButton(
            tooltip: 'Staggered list entrance',
            icon: const Icon(Icons.list),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const StaggeredListDemo()),
            ),
          ),
        ],
      ),
      body: Center(
        child: AnimatedBuilder(
          animation: _controller, // 8. one listener for all four animations
          builder: (context, child) => Opacity(
            opacity: _opacity.value,
            child: Container(
              key: const ValueKey('staggered-box'),
              width: _width.value,
              height: 150,
              decoration: BoxDecoration(
                color: _color.value,
                borderRadius: _radius.value,
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () =>
            _controller.isCompleted ? _controller.reverse() : _controller.forward(),
        child: const Icon(Icons.play_arrow),
      ),
    );
  }
}

/// T9 · five tiles slide in from the left, one after another, on one controller.
class StaggeredListDemo extends StatefulWidget {
  const StaggeredListDemo({super.key});

  @override
  State<StaggeredListDemo> createState() => _StaggeredListDemoState();
}

class _StaggeredListDemoState extends State<StaggeredListDemo>
    with SingleTickerProviderStateMixin {
  static const _titles = ['Inbox', 'Starred', 'Drafts', 'Sent', 'Archive'];

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );

  late final List<Animation<Offset>> _offsets = [
    for (var i = 0; i < _titles.length; i++)
      Tween<Offset>(begin: const Offset(-1, 0), end: Offset.zero).animate(
        CurvedAnimation(
          parent: _controller,
          // Tile i starts 0.1 later than tile i-1 and runs for 0.5.
          curve: Interval(i * 0.1, i * 0.1 + 0.5, curve: Curves.easeOut),
        ),
      ),
  ];

  @override
  void initState() {
    super.initState();
    _controller.forward(); // the entrance plays as soon as the screen opens
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Staggered list entrance')),
      body: ListView(
        children: [
          for (var i = 0; i < _titles.length; i++)
            SlideTransition(
              position: _offsets[i],
              child: Card(
                child: ListTile(
                  leading: CircleAvatar(child: Text('${i + 1}')),
                  title: Text(_titles[i]),
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _controller.forward(from: 0),
        child: const Icon(Icons.replay),
      ),
    );
  }
}
