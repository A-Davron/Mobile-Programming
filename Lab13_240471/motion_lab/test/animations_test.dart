import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motion_lab/demos/animated_list_demo.dart';
import 'package:motion_lab/demos/explicit_demo.dart';
import 'package:motion_lab/demos/custom_demo.dart';
import 'package:motion_lab/demos/hero_demo.dart';
import 'package:motion_lab/widgets/ring_painter.dart';
import 'package:motion_lab/widgets/wave_painter.dart';
import 'package:motion_lab/demos/implicit_demo.dart';
import 'package:motion_lab/demos/staggered_demo.dart';
import 'package:motion_lab/main.dart';

void main() {
  group('Part 1 · home list', () {
    testWidgets('home list shows the ten demo entries', (tester) async {
      await tester.pumpWidget(const MotionLabApp());

      expect(find.text('Motion Lab'), findsOneWidget);
      expect(find.byType(ListTile), findsNWidgets(10));
      expect(find.text('1 · Tween'), findsOneWidget);
      expect(find.text('4 · Implicit'), findsOneWidget);
    });

    testWidgets('tapping an entry pushes its demo screen', (tester) async {
      await tester.pumpWidget(const MotionLabApp());

      await tester.tap(find.text('1 · Tween'));
      await tester.pumpAndSettle();

      expect(find.text('Tween animation'), findsOneWidget);
    });
  });

  group('Part 2 · implicit animations (T7)', () {
    testWidgets('the box is mid-flight at 300 ms and 220 wide once settled',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: ImplicitDemo()));
      final box = find.byKey(const ValueKey('box'));
      expect(tester.getSize(box).width, 100);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pump(); // start the animation
      await tester.pump(const Duration(milliseconds: 300));

      final midWidth = tester.getSize(box).width;
      expect(midWidth, greaterThan(100));
      expect(midWidth, lessThan(220));

      await tester.pumpAndSettle();
      expect(tester.getSize(box).width, 220);
    });

    testWidgets('the FadeTransition inside AnimatedOpacity reaches 1.0',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: ImplicitDemo()));
      final fade = find.descendant(
        of: find.byType(AnimatedOpacity),
        matching: find.byType(FadeTransition),
      );
      expect(tester.widget<FadeTransition>(fade).opacity.value, 0.2);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      expect(tester.widget<FadeTransition>(fade).opacity.value, 1.0);
    });
  });

  group('Part 3 · explicit and staggered (T11)', () {
    testWidgets('the controller reads 50 % one second into two', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: ExplicitDemo()));

      await tester.tap(find.text('Forward'));
      await tester.pump(); // start the controller
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('50 %'), findsOneWidget);

      await tester.pumpAndSettle();
      expect(find.text('100 %'), findsOneWidget);
    });

    testWidgets('the staggered box ends 200 wide', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: StaggeredDemo()));
      final box = find.byKey(const ValueKey('staggered-box'));
      expect(tester.getSize(box).width, 50);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      expect(tester.getSize(box).width, 200);
    });
  });

  group('Part 4 · Hero and animated list (T15)', () {
    testWidgets('an added item appears, then leaves when deleted',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AnimatedListDemo()));
      expect(find.text('Item 4'), findsNothing);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pump(); // let insertItem reach the list
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Item 4'), findsOneWidget);
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.delete).first);
      await tester.pumpAndSettle();
      expect(find.text('Item 4'), findsNothing);
    });

    testWidgets('tapping a box flies it to the detail route', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: HeroDemo()));
      expect(find.text('box-0'), findsNothing);

      await tester.tap(find.text('Red'));
      await tester.pumpAndSettle();

      expect(find.text('box-0'), findsOneWidget); // the detail app bar
    });
  });

  group('Part 5 · custom painting (T20)', () {
    test('RingPainter repaints only when the sweep changed', () {
      expect(RingPainter(0.5).shouldRepaint(RingPainter(0.5)), isFalse);
      expect(RingPainter(0.5).shouldRepaint(RingPainter(0.75)), isTrue);
    });

    testWidgets('CustomDemo paints a wave for a second without errors',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: CustomDemo()));

      // The controller repeats forever, so pump frames instead of settling.
      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(tester.takeException(), isNull);

      final painters = tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((w) => w.painter);
      expect(painters.whereType<WavePainter>(), isNotEmpty);
    });
  });
}
