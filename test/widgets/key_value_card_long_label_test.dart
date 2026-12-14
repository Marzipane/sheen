import 'package:flutter/rendering.dart';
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

/// Where a text's glyphs paint, on screen: its box can be wider than its words.
Rect _inkOf(WidgetTester t, String text) {
  final paragraph = t.renderObject<RenderParagraph>(find.text(text));
  final boxes = paragraph.getBoxesForSelection(TextSelection(baseOffset: 0, extentOffset: text.length));
  final local = boxes.map((b) => b.toRect()).reduce((a, b) => a.expandToInclude(b));
  return local.shift(paragraph.localToGlobal(Offset.zero));
}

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

  testWidgets('in a right-to-left app a label in Latin script starts at the start edge, as an Arabic label does', (
    t,
  ) async {
    await t.pumpWidget(
      host(
        const SizedBox(
          width: 430,
          child: SheenKeyValueCard(rows: [SheenKeyValue('Free trainings left', '1'), SheenKeyValue('المتبقية', '2')]),
        ),
        direction: TextDirection.rtl,
      ),
    );
    final latin = _inkOf(t, 'Free trainings left');
    final arabic = _inkOf(t, 'المتبقية');
    expect(latin.right, moreOrLessEquals(arabic.right, epsilon: 1), reason: 'the Latin label left the start edge');
  });
}
