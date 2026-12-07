import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motion_lab/main.dart';

void main() {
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
}
