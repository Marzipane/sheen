import 'package:flutter/gestures.dart' show kPressTimeout;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _label = 'Hold to delete';

const _second = Duration(seconds: 1);

final _button = find.byType(SheenPrimaryButton);

/// The pressable's own scale, the outermost transform under it.
double _pressScale(WidgetTester t) => t
    .widget<Transform>(find.descendant(of: find.byType(SheenPressable), matching: find.byType(Transform)).first)
    .transform
    .storage[0];

/// The pressable's own dimming, the outermost opacity under it.
double _pressOpacity(WidgetTester t) =>
    t.widget<Opacity>(find.descendant(of: find.byType(SheenPressable), matching: find.byType(Opacity)).first).opacity;

void main() {
  group('a new holdDuration while the finger is down', () {
    testWidgets('ends the press: nothing throws, the button springs back and the hold does not fire', (t) async {
      var held = 0;
      Widget button(Duration hold) =>
          host(SheenPrimaryButton.hold(label: _label, holdDuration: hold, onHeld: () => held++));

      await t.pumpWidget(button(_second * 2));
      final finger = await t.startGesture(t.getCenter(_button));
      await t.pump(_second);
      await t.pump(SheenMotion.pressDown);
      expect(_pressScale(t), lessThan(1), reason: 'the press shows while the finger is down');
      await t.pumpWidget(button(_second * 3));
      expect(t.takeException(), isNull);
      await t.pump(_second);
      expect(held, 0, reason: 'the old time has passed, and the old recognizers are gone');
      await finger.up();
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      expect(_pressScale(t), closeTo(1, 1e-3));
      await t.pump(_second * 3);
      expect(held, 0, reason: 'the new time has passed too, and the press it would end is over');
    });

    testWidgets('the next press waits for the new time', (t) async {
      var held = 0;
      Widget button(Duration hold) =>
          host(SheenPrimaryButton.hold(label: _label, holdDuration: hold, onHeld: () => held++));

      await t.pumpWidget(button(_second * 2));
      var finger = await t.startGesture(t.getCenter(_button));
      await t.pump(_second);
      await t.pumpWidget(button(_second * 3));
      await finger.up();
      await t.pumpAndSettle();
      finger = await t.startGesture(t.getCenter(_button));
      await t.pump(_second * 2);
      await t.pump(SheenMotion.pressDown);
      expect(held, 0);
      expect(_pressScale(t), lessThan(1));
      await t.pump(_second - SheenMotion.pressDown);
      expect(held, 1);
      await finger.up();
      await t.pumpAndSettle();
      expect(_pressScale(t), closeTo(1, 1e-3));
      expect(t.takeException(), isNull);
    });

    testWidgets('Reduce Motion: the dimming ends at once', (t) async {
      Widget button(Duration hold) =>
          host(SheenPrimaryButton.hold(label: _label, holdDuration: hold, onHeld: () {}), reduceMotion: true);

      await t.pumpWidget(button(_second * 2));
      final finger = await t.startGesture(t.getCenter(_button));
      await t.pump(_second);
      expect(_pressOpacity(t), lessThan(1));
      await t.pumpWidget(button(_second * 3));
      expect(t.takeException(), isNull);
      expect(_pressOpacity(t), 1);
      await finger.up();
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    });

    testWidgets('a SheenPressable that gains or drops its holdDuration mid-press springs back too', (t) async {
      var long = 0;
      Widget pressable(Duration? hold) => host(
        SheenPressable(
          onTap: () {},
          onLongPress: () => long++,
          holdDuration: hold,
          child: const SizedBox(width: 100, height: 50),
        ),
      );

      for (final (from, to) in [(null, _second * 2), (_second * 2, null)]) {
        await t.pumpWidget(pressable(from));
        final finger = await t.startGesture(t.getCenter(find.byType(SheenPressable)));
        await t.pump(kPressTimeout);
        await t.pump(SheenMotion.pressDown);
        expect(_pressScale(t), lessThan(1), reason: '$from to $to');
        await t.pumpWidget(pressable(to));
        expect(t.takeException(), isNull, reason: '$from to $to');
        await t.pump(_second * 3);
        await finger.up();
        await t.pumpAndSettle();
        expect(t.takeException(), isNull, reason: '$from to $to');
        expect(_pressScale(t), closeTo(1, 1e-3), reason: '$from to $to');
        expect(long, 0, reason: '$from to $to');
      }
    });
  });
}
