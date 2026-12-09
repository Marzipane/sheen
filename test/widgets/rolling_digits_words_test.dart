import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _style = TextStyle(fontSize: 18);

/// The one-character texts the roll sets, one per slot.
Finder get _slots => find.byWidgetPredicate((w) => w is Text && (w.data?.characters.length ?? 0) == 1);

void main() {
  group('SheenRollingDigits with words between its numbers', () {
    for (final (text, direction) in [
      ('Tue 27 Oct · 12:00 PM', TextDirection.ltr),
      ('الثلاثاء 27 أكتوبر · 12:00 م', TextDirection.rtl),
    ]) {
      testWidgets('shows "$text" whole, in one text, with no letter on its own (${direction.name})', (t) async {
        final handle = t.ensureSemantics();
        await t.pumpWidget(host(const SheenRollingDigits('', style: _style), direction: direction));
        await t.pumpWidget(host(SheenRollingDigits(text, style: _style), direction: direction));
        expect(find.text(text), findsOneWidget);
        expect(_slots, findsNothing);
        // laid out in the page's direction, so the bidi algorithm orders its words
        final shown = t.widget<Text>(find.text(text));
        expect(shown.style, _style);
        expect(Directionality.of(t.element(find.text(text))), direction);
        expect(find.bySemanticsLabel(text), findsOneWidget);
        handle.dispose();
      });
    }

    testWidgets('a price or a time still rolls digit by digit', (t) async {
      await t.pumpWidget(host(const SheenRollingDigits('USD 2,770.80', style: _style)));
      expect(find.text('USD '), findsOneWidget);
      expect(find.text('7'), findsNWidgets(2));
      await t.pumpWidget(host(const SheenRollingDigits('12:48', style: _style)));
      expect(find.text('12:48'), findsNothing);
      expect(find.text(':'), findsOneWidget);
    });

    testWidgets('a SheenActionBar shows an Arabic date and time whole', (t) async {
      const value = 'الثلاثاء 27 أكتوبر · 12:00 م';
      await t.pumpWidget(
        host(
          SizedBox(
            width: 360,
            child: SheenActionBar(value: value, caption: 'أسبوعي', actionLabel: 'متابعة', onAction: () {}),
          ),
          direction: TextDirection.rtl,
        ),
      );
      expect(find.text(value), findsOneWidget);
      expect(find.descendant(of: find.byType(SheenRollingDigits), matching: _slots), findsNothing);
    });
  });
}
