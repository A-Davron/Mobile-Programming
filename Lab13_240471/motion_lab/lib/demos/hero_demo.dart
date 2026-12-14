import 'package:flutter/material.dart';

/// 8 · Shared element — one widget flies between two routes (4.1, T12).
class HeroDemo extends StatelessWidget {
  const HeroDemo({super.key});

  static const colors = [Colors.red, Colors.green, Colors.blue, Colors.amber];
  static const labels = ['Red', 'Green', 'Blue', 'Amber'];

  /// T12 · the same radius on both routes, so the corners stay round in flight.
  static final radius = BorderRadius.circular(24);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shared element (Hero)')),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16),
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        children: [
          for (final (i, color) in colors.indexed)
            GestureDetector(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => HeroDetail(
                    tag: 'box-$i',
                    color: color,
                    label: labels[i],
                    index: i,
                  ),
                ),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'box-$i', // 1. the tag is the link between the routes
                    child: ClipRRect(
                      borderRadius: radius,
                      child: Container(color: color),
                    ),
                  ),
                  // T12 · the label flies too, on a tag of its own.
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Hero(
                        tag: 'title-$i',
                        // Material keeps the text style during the flight;
                        // transparent so the box colour shows through.
                        child: Material(
                          color: Colors.transparent,
                          child: Text(
                            labels[i],
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class HeroDetail extends StatelessWidget {
  const HeroDetail({
    super.key,
    required this.tag,
    required this.color,
    required this.label,
    required this.index,
  });

  final String tag;
  final Color color;
  final String label;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tag)),
      body: Column(
        children: [
          // 2. two children, one flight: the destination child is shown.
          Hero(
            tag: tag,
            child: ClipRRect(
              borderRadius: HeroDemo.radius,
              child: Container(height: 300, color: color),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Hero(
              tag: 'title-$index',
              child: Material(
                color: Colors.transparent,
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Same tag on two routes: Flutter flies the widget between them.',
            ),
          ),
        ],
      ),
    );
  }
}
