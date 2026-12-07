import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// A receipt's breakdown: two lines, an indented line under the second, a promo in the success colour, the total.
const _rows = [
  SheenKeyValue('Cleaning', 'AED 210.00'),
  SheenKeyValue('Extras', 'AED 40.00'),
  SheenKeyValue('Inside the oven', 'AED 25.00', kind: SheenKeyValueKind.sub),
  SheenKeyValue('Promo', '−AED 20.00', tone: SheenTone.success),
  SheenKeyValue('Total', 'AED 230.00', kind: SheenKeyValueKind.total),
];

Widget _card({
  List<SheenKeyValue> rows = _rows,
  SheenKeyValueLook look = SheenKeyValueLook.price,
  TextDirection direction = TextDirection.ltr,
  Brightness brightness = Brightness.light,
  bool skeleton = false,
}) {
  // in a column, as in a page's flow, so the card is as tall as its rows
  final card = Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox(
        width: 361,
        child: SheenKeyValueCard(rows: rows, look: look),
      ),
    ],
  );
  return host(
    skeleton ? SheenSkeletonScope(label: 'Loading', child: card) : card,
    direction: direction,
    brightness: brightness,
  );
}

TextStyle _style(WidgetTester t, String text) => t.widget<Text>(find.text(text)).style!;

/// The row that holds [text]: its pressable.
Finder _row(String text) => find.ancestor(of: find.text(text), matching: find.byType(SheenPressable)).first;

SheenColors _colors(Brightness b) => b == Brightness.light ? SheenColors.light() : SheenColors.dark();

void main() {
  group('SheenKeyValueLook.price', () {
    testWidgets('the tight card with rows 7 above and below at 14.5 points, the values semibold, 1-point lines', (
      t,
    ) async {
      await t.pumpWidget(_card());
      expect(t.widget<SheenCard>(find.byType(SheenCard)).radius, SheenRadius.card);
      final card = t.getRect(find.byType(SheenKeyValueCard));
      final first = t.getRect(_row('Cleaning'));
      final label = t.getRect(find.text('Cleaning'));
      // SheenCardInset.tight: 14 at the sides, 12 above and below
      expect(label.left - card.left, 14);
      expect(card.right - t.getRect(find.text('AED 210.00')).right, 14);
      expect(first.top - card.top, 12);
      expect(card.bottom - t.getRect(_row('Total')).bottom, 12);
      // the row lays out at its text's height and 7 above and below it
      expect(label.top - first.top, 7);
      expect(first.height, label.height + 14);
      expect(_style(t, 'Cleaning').fontSize, 14.5);
      expect(_style(t, 'Cleaning').color, SheenColors.light().textSecondary);
      expect(_style(t, 'AED 210.00').fontSize, 14.5);
      expect(_style(t, 'AED 210.00').fontWeight, SheenWeight.semibold);
      final lines = t
          .widgetList<DecoratedBox>(
            find.descendant(of: find.byType(SheenKeyValueCard), matching: find.byType(DecoratedBox)),
          )
          .map((d) => d.decoration)
          .whereType<BoxDecoration>()
          .where((d) => d.border != null)
          .map((d) => (d.border! as Border).top)
          .toList();
      expect(lines, hasLength(4));
      expect(lines.map((l) => (l.width, l.color)).toSet(), {(1.0, SheenColors.light().separator)});
    });

    testWidgets('a row with onTap keeps a tap area at least SheenSpace.hit high', (t) async {
      await t.pumpWidget(
        _card(
          rows: [
            const SheenKeyValue('Cleaning', 'AED 210.00'),
            SheenKeyValue('Promo code', 'Change', onTap: () {}),
          ],
        ),
      );
      expect(t.getSize(_row('Promo code')).height, greaterThanOrEqualTo(SheenSpace.hit));
      expect(t.getSize(_row('Cleaning')).height, lessThan(SheenSpace.hit));
    });
  });

  group('SheenKeyValueKind.total', () {
    testWidgets('the label and the value at 17 points, bold, in the text colour, light and dark', (t) async {
      for (final b in Brightness.values) {
        await t.pumpWidget(_card(brightness: b));
        for (final text in ['Total', 'AED 230.00']) {
          final s = _style(t, text);
          expect((s.fontSize, s.fontWeight, s.color), (17, SheenWeight.bold, _colors(b).text), reason: '$b $text');
        }
        final row = t.getRect(_row('Total'));
        expect(t.getRect(find.text('Total')).top - row.top, 7, reason: '$b');
      }
    });

    testWidgets('in a standard card too: 17, bold, the text colour', (t) async {
      await t.pumpWidget(_card(look: SheenKeyValueLook.standard));
      final s = _style(t, 'Total');
      expect((s.fontSize, s.fontWeight, s.color), (17, SheenWeight.bold, SheenColors.light().text));
    });
  });

  group('SheenKeyValueKind.sub', () {
    for (final dir in TextDirection.values) {
      testWidgets('13 points in the secondary colour, the label 14 in from the start (${dir.name})', (t) async {
        await t.pumpWidget(_card(direction: dir));
        final c = SheenColors.light();
        for (final text in ['Inside the oven', 'AED 25.00']) {
          final s = _style(t, text);
          expect((s.fontSize, s.color), (13, c.textSecondary), reason: text);
        }
        final card = t.getRect(find.byType(SheenKeyValueCard));
        final sub = t.getRect(find.text('Inside the oven'));
        final value = t.getRect(find.text('AED 25.00'));
        final plain = t.getRect(find.text('Extras'));
        if (dir == TextDirection.ltr) {
          expect(sub.left - card.left, 14 + 14);
          expect(sub.left - plain.left, 14);
          expect(card.right - value.right, 14);
        } else {
          expect(card.right - sub.right, 14 + 14);
          expect(plain.right - sub.right, 14);
          expect(value.left - card.left, 14);
        }
        expect(sub.top - t.getRect(_row('Inside the oven')).top, 7);
      });
    }
  });

  group('SheenKeyValue.tone', () {
    testWidgets('the value takes the tone\'s colour, the label stays secondary, light and dark', (t) async {
      for (final b in Brightness.values) {
        await t.pumpWidget(_card(brightness: b));
        expect(_style(t, '−AED 20.00').color, _colors(b).success, reason: '$b');
        expect(_style(t, '−AED 20.00').fontWeight, SheenWeight.semibold, reason: '$b');
        expect(_style(t, 'Promo').color, _colors(b).textSecondary, reason: '$b');
      }
    });

    testWidgets('it wins over a total\'s, a sub row\'s and a link\'s colour', (t) async {
      await t.pumpWidget(
        _card(
          rows: [
            const SheenKeyValue('Total', 'AED 0.00', kind: SheenKeyValueKind.total, tone: SheenTone.success),
            const SheenKeyValue('Of which', 'AED 5.00', kind: SheenKeyValueKind.sub, tone: SheenTone.danger),
            SheenKeyValue('Refund', 'AED 9.00', tone: SheenTone.warning, onTap: () {}),
          ],
        ),
      );
      final c = SheenColors.light();
      expect(_style(t, 'AED 0.00').color, c.success);
      expect(_style(t, 'AED 0.00').fontSize, 17);
      expect(_style(t, 'AED 5.00').color, c.danger);
      expect(_style(t, 'AED 9.00').color, c.warning);
    });
  });

  testWidgets('every default keeps today\'s rows: a regular kind, no tone, the standard and tight looks', (t) async {
    const plain = SheenKeyValue('Payment', 'AED 33.58');
    expect(plain.kind, SheenKeyValueKind.regular);
    expect(plain.tone, isNull);
    expect(const SheenKeyValueCard(rows: [plain]).look, SheenKeyValueLook.standard);
    final c = SheenColors.light();
    for (final (look, size, pad) in [(SheenKeyValueLook.standard, 14.0, 10.0), (SheenKeyValueLook.tight, 15.0, 11.0)]) {
      await t.pumpWidget(
        _card(
          look: look,
          rows: [
            plain,
            SheenKeyValue('Link', 'Open', onTap: () {}),
          ],
        ),
      );
      expect(_style(t, 'Payment').fontSize, size, reason: '$look');
      expect(_style(t, 'AED 33.58').color, c.text, reason: '$look');
      expect(_style(t, 'Open').color, c.accentText, reason: '$look');
      // the rows keep their 44-point box, the text at least the look's room below its top
      expect(t.getSize(_row('Payment')).height, greaterThanOrEqualTo(SheenSpace.hit), reason: '$look');
      expect(
        t.getRect(find.text('Payment')).top - t.getRect(_row('Payment')).top,
        greaterThanOrEqualTo(pad),
        reason: '$look',
      );
    }
  });

  testWidgets('a screen reader hears each row as "label, value", the kind and tone left out', (t) async {
    final h = t.ensureSemantics();
    await t.pumpWidget(_card());
    expect(find.bySemanticsLabel(RegExp('^Inside the oven, AED 25.00')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('^Promo, −AED 20.00')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('^Total, AED 230.00')), findsOneWidget);
    h.dispose();
  });

  for (final dir in TextDirection.values) {
    testWidgets('inside a SheenSkeletonScope: the card keeps its size, each text a block, the sub label 14 in '
        '(${dir.name})', (t) async {
      final h = t.ensureSemantics();
      await t.pumpWidget(_card(direction: dir));
      final live = t.getSize(find.byType(SheenKeyValueCard));
      final sub = t.getRect(find.text('Inside the oven'));
      await t.pumpWidget(_card(direction: dir, skeleton: true));
      expect(t.getSize(find.byType(SheenKeyValueCard)), live);
      for (final text in ['Inside the oven', 'AED 25.00', 'Total', 'AED 230.00', '−AED 20.00']) {
        final block = find.ancestor(of: find.text(text), matching: find.byKey(const ValueKey('sheen-skeleton-block')));
        expect(block, findsOneWidget, reason: text);
        expect(t.getSize(block.first), t.getSize(find.text(text)), reason: text);
      }
      final block = t.getRect(
        find.ancestor(of: find.text('Inside the oven'), matching: find.byKey(const ValueKey('sheen-skeleton-block'))),
      );
      expect(block, sub);
      expect(find.bySemanticsLabel(RegExp('^Total, AED 230.00')), findsNothing);
      h.dispose();
    });
  }
}
