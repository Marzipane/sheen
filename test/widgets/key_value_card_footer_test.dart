import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _rows = [SheenKeyValue('Address', 'Cluster D'), SheenKeyValue('Total', 'AED 602.14')];

const _header = SizedBox(key: ValueKey('header'), height: 40);

/// The card at 361 wide in a column, as on a page, so it takes its content's height.
Widget _card({SheenKeyValueLook look = SheenKeyValueLook.standard, Widget? header, Widget? footer}) => Column(
  mainAxisSize: MainAxisSize.min,
  children: [
    SizedBox(
      width: 361,
      child: SheenKeyValueCard(rows: _rows, look: look, header: header, footer: footer),
    ),
  ],
);

Widget _seeAll({bool expand = true}) => SheenSecondaryButton(label: 'See all', onPressed: () {}, expand: expand);

Rect _cardRect(WidgetTester t) => t.getRect(find.byType(SheenKeyValueCard));

Rect _rowOf(WidgetTester t, String value) =>
    t.getRect(find.ancestor(of: find.text(value), matching: find.byType(SheenPressable)));

Rect _footerRect(WidgetTester t) => t.getRect(find.byType(SheenSecondaryButton));

void main() {
  // the web card the footer comes from: 16 around it and 12 between its parts; the tight card: 12 above and below,
  // 14 at the sides and 8 between its parts
  for (final (look, gap, side, bottom) in [
    (SheenKeyValueLook.standard, 12.0, 16.0, 16.0),
    (SheenKeyValueLook.tight, 8.0, 14.0, 12.0),
  ]) {
    group('SheenKeyValueCard.footer, $look', () {
      testWidgets('sits inside the card under the last row, ${gap.round()} below it, ${side.round()} from each side, '
          '${bottom.round()} above the card\'s bottom', (t) async {
        await t.pumpWidget(host(_card(look: look, footer: _seeAll())));
        final card = _cardRect(t), last = _rowOf(t, 'AED 602.14'), footer = _footerRect(t);
        expect(footer.top - last.bottom, gap);
        expect(footer.left - card.left, side);
        expect(card.right - footer.right, side);
        expect(card.bottom - footer.bottom, bottom);
        expect(footer.height, SheenControlSize.button);
      });

      testWidgets('a footer narrower than the card keeps to the start, right to left too', (t) async {
        await t.pumpWidget(host(_card(look: look, footer: _seeAll(expand: false))));
        var card = _cardRect(t), footer = _footerRect(t);
        expect(footer.left - card.left, side);
        expect(card.right - footer.right, greaterThan(side));
        await t.pumpWidget(
          host(
            _card(look: look, footer: _seeAll(expand: false)),
            direction: TextDirection.rtl,
          ),
        );
        card = _cardRect(t);
        footer = _footerRect(t);
        expect(card.right - footer.right, side);
        expect(footer.left - card.left, greaterThan(side));
        expect(footer.top - _rowOf(t, 'AED 602.14').bottom, gap);
      });

      testWidgets('with a header on top the rows sit under it and the footer under them', (t) async {
        await t.pumpWidget(host(_card(look: look, header: _header, footer: _seeAll())));
        final card = _cardRect(t), header = t.getRect(find.byKey(const ValueKey('header')));
        expect(header.top, card.top);
        expect(_rowOf(t, 'Cluster D').top, greaterThanOrEqualTo(header.bottom));
        final footer = _footerRect(t);
        expect(footer.top - _rowOf(t, 'AED 602.14').bottom, gap);
        expect(card.bottom - footer.bottom, bottom);
      });

      testWidgets('the rows keep their places with a footer, and a card without one keeps its size', (t) async {
        await t.pumpWidget(host(_card(look: look)));
        final plain = _cardRect(t), first = _rowOf(t, 'Cluster D'), last = _rowOf(t, 'AED 602.14');
        // the inset under the rows, as before: 6 under the standard rows' 10, 12 in a tight card
        expect(plain.bottom - last.bottom, look == SheenKeyValueLook.standard ? 6 : 12);
        expect(find.byType(SheenSecondaryButton), findsNothing);
        await t.pumpWidget(host(_card(look: look, footer: _seeAll())));
        final card = _cardRect(t);
        expect(_rowOf(t, 'Cluster D').topLeft - card.topLeft, first.topLeft - plain.topLeft);
        expect(_rowOf(t, 'AED 602.14').size, last.size);
        expect(card.height, last.bottom - plain.top + gap + SheenControlSize.button + bottom);
      });
    });
  }
}
