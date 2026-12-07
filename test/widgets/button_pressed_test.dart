import 'package:flutter/gestures.dart' show kPressTimeout;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// The shapes the primary button paints in [SheenColors.pressedOverlay].
final _overlay = find.descendant(
  of: find.byType(SheenPrimaryButton),
  matching: find.byWidgetPredicate(
    (w) =>
        w is DecoratedBox &&
        w.decoration is ShapeDecoration &&
        (w.decoration as ShapeDecoration).color == SheenColors.pressedOverlay,
  ),
);

void main() {
  test('the pressed overlay is black at 18 %, the same in both themes', () {
    expect(SheenColors.pressedOverlay, const Color.fromRGBO(0, 0, 0, .18));
  });

  testWidgets('a held primary button lays SheenColors.pressedOverlay over its glass, in its shape, in both looks', (
    t,
  ) async {
    for (final variant in SheenPrimaryVariant.values) {
      await t.pumpWidget(host(SheenPrimaryButton(label: 'Continue', onPressed: () {}, variant: variant)));
      expect(_overlay, findsNothing, reason: '$variant');
      final hold = await t.startGesture(t.getCenter(find.byType(SheenPrimaryButton)));
      await t.pump(kPressTimeout);
      expect(_overlay, findsOneWidget, reason: '$variant');
      final glass = find.descendant(of: find.byType(SheenPrimaryButton), matching: find.byType(SheenGlass));
      expect(t.getRect(_overlay), t.getRect(glass), reason: '$variant');
      expect((t.widget<DecoratedBox>(_overlay).decoration as ShapeDecoration).shape, const StadiumBorder());
      await hold.up();
      await t.pumpAndSettle();
      expect(_overlay, findsNothing, reason: '$variant');
    }
  });

  testWidgets('a disabled or loading primary button paints no overlay when held', (t) async {
    for (final button in [
      const SheenPrimaryButton(label: 'Continue', onPressed: null),
      SheenPrimaryButton(label: 'Continue', onPressed: () {}, loading: true),
    ]) {
      await t.pumpWidget(host(button));
      final hold = await t.startGesture(t.getCenter(find.byType(SheenPrimaryButton)));
      await t.pump(kPressTimeout);
      expect(_overlay, findsNothing, reason: 'loading: ${button.loading}');
      await hold.up();
      // the loading spinner turns for ever, so no pumpAndSettle here
      await t.pump(kPressTimeout);
    }
  });
}
