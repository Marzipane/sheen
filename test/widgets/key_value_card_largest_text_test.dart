import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// A phone-wide card, in a scroll view as a page holds it, of a receipt's rows: short labels with amounts, and a long name.
Widget _card({SheenKeyValueLook look = SheenKeyValueLook.standard}) => SingleChildScrollView(
  child: SizedBox(
    width: 361,
    child: SheenKeyValueCard(
      look: look,
      rows: const [
        SheenKeyValue('3 h × 2 pros', 'AED 195.00'),
        SheenKeyValue('Supplier', 'Northwind Cleaning Services LLC'),
        SheenKeyValue('Customer', 'Fatima Al Mansoori'),
        SheenKeyValue('Total', 'AED 212.27', kind: SheenKeyValueKind.total),
      ],
    ),
  ),
);

void main() {
  setUpAll(loadPhoneFonts);

  for (final look in SheenKeyValueLook.values) {
    testWidgets('at the largest text a ${look.name} card splits no label and no value inside a word', (t) async {
      await t.pumpWidget(
        host(
          _card(look: look),
          textScale: largestTextScale,
          theme: phoneFontTheme,
        ),
      );
      expect(wordsSplit(t, find.byType(SheenKeyValueCard)), isEmpty);
    });
  }

  testWidgets('at the largest text a value too wide beside its label goes under it, at the far side', (t) async {
    await t.pumpWidget(host(_card(), textScale: largestTextScale, theme: phoneFontTheme));
    final label = t.getRect(find.text('Supplier'));
    final value = t.getRect(find.text('Northwind Cleaning Services LLC'));
    expect(value.top, greaterThanOrEqualTo(label.bottom));
    expect(value.right, closeTo(t.getRect(find.text('AED 195.00')).right, 0.5));
  });

  testWidgets('at the default size a label and its value share their line, as before', (t) async {
    await t.pumpWidget(host(_card(), theme: phoneFontTheme));
    for (final (label, value) in [('3 h × 2 pros', 'AED 195.00'), ('Supplier', 'Northwind Cleaning Services LLC')]) {
      expect(t.getRect(find.text(value)).top, t.getRect(find.text(label)).top);
    }
  });
}
