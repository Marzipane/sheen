import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// Two saved cards as a pay step lists them, the second one picked, at a phone's width.
Widget _cards() => SingleChildScrollView(
  child: SizedBox(
    width: 361,
    child: SheenChoiceGroup<int>(
      current: 1,
      onPick: (_) {},
      choices: const [
        SheenChoice(
          value: 0,
          title: 'Visa •••• 9995',
          detail: 'Expires 12/29 · saved in Stripe',
          icon: SheenIcons.card,
        ),
        SheenChoice(
          value: 1,
          title: 'Mastercard •••• 8810',
          detail: 'Expires 08/30 · saved in Stripe',
          icon: SheenIcons.card,
        ),
      ],
    ),
  ),
);

void main() {
  setUpAll(loadPhoneFonts);

  testWidgets('at the largest text no word of a choice breaks: the check goes under the words instead', (t) async {
    await t.pumpWidget(host(_cards(), textScale: largestTextScale, theme: phoneFontTheme));
    expect(wordsSplit(t, find.byType(SheenChoiceGroup<int>)), isEmpty);
  });

  testWidgets('at the default size the check stays at the end of its row, beside the words', (t) async {
    await t.pumpWidget(host(_cards(), theme: phoneFontTheme));
    final row = find.ancestor(of: find.text('Mastercard •••• 8810'), matching: find.byType(SheenListRow));
    final check = t.getRect(find.descendant(of: row, matching: find.byType(Visibility)));
    expect(check.center.dy, closeTo(t.getRect(row).center.dy, 1));
    expect(check.left, greaterThan(t.getRect(find.text('Mastercard •••• 8810')).right));
  });
}
