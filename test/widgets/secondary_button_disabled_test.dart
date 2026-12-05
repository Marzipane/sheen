import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

double opacityOf(WidgetTester t, Type button) =>
    t.widget<Opacity>(find.descendant(of: find.byType(button), matching: find.byType(Opacity)).first).opacity;

void main() {
  testWidgets('a disabled secondary button is dimmed like a disabled primary button', (t) async {
    await t.pumpWidget(
      host(
        const Column(
          children: [
            SheenSecondaryButton(label: 'Later', onPressed: null),
            SheenPrimaryButton(label: 'Continue', onPressed: null),
          ],
        ),
      ),
    );
    expect(opacityOf(t, SheenSecondaryButton), SheenOpacity.disabled);
    expect(opacityOf(t, SheenPrimaryButton), SheenOpacity.disabled);
  });

  testWidgets('an enabled secondary button is not dimmed', (t) async {
    await t.pumpWidget(host(SheenSecondaryButton(label: 'Later', onPressed: () {})));
    expect(opacityOf(t, SheenSecondaryButton), 1);
  });

  testWidgets('a disabled secondary button takes no tap and a screen reader hears it as disabled', (t) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(host(const SheenSecondaryButton(label: 'Later', onPressed: null)));
    await t.tap(find.text('Later'), warnIfMissed: false);
    expect(
      t.getSemantics(find.byType(SheenPressable)),
      isSemantics(label: 'Later', isButton: true, hasEnabledState: true, isEnabled: false),
    );
    handle.dispose();
  });
}
