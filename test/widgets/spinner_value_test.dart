import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

void main() {
  RenderObject ring(WidgetTester t) =>
      t.renderObject(find.descendant(of: find.byType(SheenSpinner), matching: find.byType(CustomPaint)));

  Finder turning() => find.descendant(of: find.byType(SheenSpinner), matching: find.byType(RotationTransition));

  group('SheenSpinner.value', () {
    testWidgets('null by default: a quarter arc from the top that turns', (t) async {
      await t.pumpWidget(host(const SheenSpinner()));
      expect(t.widget<SheenSpinner>(find.byType(SheenSpinner)).value, isNull);
      expect(turning(), findsOneWidget);
      expect(ring(t), paints..arc(startAngle: -math.pi / 2, sweepAngle: math.pi / 2));
      final before = t.widget<RotationTransition>(turning()).turns.value;
      await t.pump(const Duration(milliseconds: 100));
      expect(t.widget<RotationTransition>(turning()).turns.value, isNot(before));
    });

    testWidgets('a value draws that share of the ring from the top, clockwise, and holds still', (t) async {
      await t.pumpWidget(host(const SheenSpinner(value: .5)));
      expect(turning(), findsNothing);
      expect(t.hasRunningAnimations, isFalse);
      expect(ring(t), paints..arc(startAngle: -math.pi / 2, sweepAngle: math.pi));

      await t.pumpWidget(host(const SheenSpinner(value: SheenSpinner.arc)));
      expect(
        ring(t),
        paints..arc(startAngle: -math.pi / 2, sweepAngle: math.pi / 2),
        reason: 'the arc that turns',
      );

      await t.pumpWidget(host(const SheenSpinner(value: 2)));
      expect(ring(t), paints..arc(sweepAngle: 2 * math.pi), reason: 'a value past 1 draws the whole ring');
    });

    testWidgets('a value of 0 draws the track alone', (t) async {
      await t.pumpWidget(host(const SheenSpinner(value: 0)));
      expect(ring(t), paintsExactlyCountTimes(#drawArc, 0));
    });

    testWidgets('a value that goes null starts the turning; one that comes back stops it', (t) async {
      await t.pumpWidget(host(const SheenSpinner(value: .25)));
      expect(t.hasRunningAnimations, isFalse);
      await t.pumpWidget(host(const SheenSpinner()));
      expect(t.hasRunningAnimations, isTrue);
      expect(turning(), findsOneWidget);
      await t.pumpWidget(host(const SheenSpinner(value: .25)));
      expect(t.hasRunningAnimations, isFalse);
      expect(turning(), findsNothing);
    });
  });
}
