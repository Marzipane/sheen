import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// A pro's training card: a label longer than the row at the largest text, and a one-figure value.
Widget _card(String label) => SingleChildScrollView(
  child: SizedBox(
    width: 361,
    child: SheenKeyValueCard(look: SheenKeyValueLook.tight, rows: [SheenKeyValue(label, '1')]),
  ),
);

void main() {
  setUpAll(loadPhoneFonts);

  for (final (label, direction) in [
    ('Free trainings left', TextDirection.ltr),
    ('التدريبات المجانية المتبقية', TextDirection.rtl),
  ]) {
    testWidgets(
      'at the largest text in ${direction.name} a label wider than the row wraps beside its short value, which keeps its own place',
      (t) async {
        await t.pumpWidget(
          host(_card(label), textScale: largestTextScale, theme: phoneFontTheme, direction: direction),
        );
        expect(t.takeException(), isNull);
        final labelBox = t.getRect(find.text(label));
        final value = t.getRect(find.text('1'));
        expect(labelBox.overlaps(value), isFalse, reason: 'the value "1" runs into the label');
        // the short value keeps its own place on the label's first line, and the label wraps in the rest
        expect((value.top - labelBox.top).abs(), lessThan(value.height / 2), reason: 'the value went under its label');
        expect(labelBox.height, greaterThan(value.height * 1.5), reason: 'the label kept one line');
        expect(wordsSplit(t, find.byType(SheenKeyValueCard)), isEmpty);
        final card = t.getRect(find.byType(SheenKeyValueCard));
        expect(labelBox.left, greaterThanOrEqualTo(card.left));
        expect(labelBox.right, lessThanOrEqualTo(card.right));
      },
    );
  }
}
