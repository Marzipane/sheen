import 'package:flutter/gestures.dart' show kPressTimeout;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _label = 'Hold to delete';

const _hold = Duration(seconds: 2);

const _second = Duration(seconds: 1);

/// Long enough for the press spring to come to rest.
const _settle = Duration(seconds: 1);

final _button = find.byType(SheenPrimaryButton);

/// The pressable's own scale, the outermost transform under it.
double _pressScale(WidgetTester t) => t
    .widget<Transform>(find.descendant(of: find.byType(SheenPressable), matching: find.byType(Transform)).first)
    .transform
    .storage[0];

/// The pressable's own dimming, the outermost opacity under it.
double _pressOpacity(WidgetTester t) =>
    t.widget<Opacity>(find.descendant(of: find.byType(SheenPressable), matching: find.byType(Opacity)).first).opacity;

/// Lets the spring run; a loading spinner turns for ever, so no pumpAndSettle.
Future<void> _springBack(WidgetTester t) async {
  await t.pump();
  await t.pump(_settle);
}

void main() {
  group('a press that turns disabled before the finger lifts', () {
    testWidgets('loading on during a hold: the lift springs the button back, and the hold fires nothing', (t) async {
      var held = 0;
      Widget button({required bool loading}) =>
          host(SheenPrimaryButton.hold(label: _label, holdDuration: _hold, loading: loading, onHeld: () => held++));

      await t.pumpWidget(button(loading: false));
      final finger = await t.startGesture(t.getCenter(_button));
      await t.pump(_second);
      await t.pump(SheenMotion.pressDown);
      expect(_pressScale(t), lessThan(1));
      await t.pumpWidget(button(loading: true));
      await t.pump(_second ~/ 2 - SheenMotion.pressDown);
      await finger.up();
      await _springBack(t);
      expect(_pressScale(t), closeTo(1, 1e-3), reason: 'the lift ends the press');
      await t.pump(_hold);
      expect(held, 0);
      await t.pumpWidget(button(loading: false));
      await t.pumpAndSettle();
      expect(_pressScale(t), closeTo(1, 1e-3), reason: 'and it stays at rest once loading ends');
      expect(held, 0);
    });

    testWidgets('a SheenDisabled around the button during a hold: the lift springs it back', (t) async {
      var held = 0;
      final key = GlobalKey();
      Widget tree({required bool disabled}) {
        final button = SheenPrimaryButton.hold(key: key, label: _label, holdDuration: _hold, onHeld: () => held++);
        return host(disabled ? SheenDisabled(child: button) : button);
      }

      await t.pumpWidget(tree(disabled: false));
      final finger = await t.startGesture(t.getCenter(_button));
      await t.pump(_second);
      await t.pump(SheenMotion.pressDown);
      expect(_pressScale(t), lessThan(1));
      await t.pumpWidget(tree(disabled: true));
      expect(find.byType(SheenDisabled), findsOneWidget);
      await t.pump(_second ~/ 2 - SheenMotion.pressDown);
      await finger.up();
      await t.pumpAndSettle();
      expect(_pressScale(t), closeTo(1, 1e-3));
      expect(held, 0);
    });

    testWidgets('Reduce Motion: the dimming ends with the lift', (t) async {
      Widget button({required bool loading}) => host(
        SheenPrimaryButton.hold(label: _label, holdDuration: _hold, loading: loading, onHeld: () {}),
        reduceMotion: true,
      );

      await t.pumpWidget(button(loading: false));
      final finger = await t.startGesture(t.getCenter(_button));
      await t.pump(_second);
      expect(_pressOpacity(t), lessThan(1));
      await t.pumpWidget(button(loading: true));
      await finger.up();
      await t.pump();
      expect(_pressOpacity(t), 1);
      await t.pump(kPressTimeout);
    });

    testWidgets('a tap button whose onTap turns null mid-press springs back on the lift', (t) async {
      Widget pressable(VoidCallback? onTap) =>
          host(SheenPressable(onTap: onTap, child: const SizedBox(width: 100, height: 50)));

      await t.pumpWidget(pressable(() {}));
      final finger = await t.startGesture(t.getCenter(find.byType(SheenPressable)));
      await t.pump(kPressTimeout);
      await t.pump(SheenMotion.pressDown);
      expect(_pressScale(t), lessThan(1));
      await t.pumpWidget(pressable(null));
      await finger.up();
      await t.pumpAndSettle();
      expect(_pressScale(t), closeTo(1, 1e-3));
    });

    testWidgets('a disabled press still shows no feedback', (t) async {
      await t.pumpWidget(host(const SheenPressable(onTap: null, child: SizedBox(width: 100, height: 50))));
      final finger = await t.startGesture(t.getCenter(find.byType(SheenPressable)));
      await t.pump(kPressTimeout);
      await t.pump(SheenMotion.pressDown);
      expect(_pressScale(t), 1);
      await finger.up();
      await t.pumpAndSettle();
      expect(_pressScale(t), 1);
    });
  });
}
