import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// A row with a glyph tile, a title, a value and a chevron, [width] wide, at the usual text size.
Widget _row(double width) => SingleChildScrollView(
  child: Align(
    alignment: Alignment.topLeft,
    child: SizedBox(
      width: width,
      child: SheenListRow(icon: SheenIcons.bell, title: 'Notifications', value: '3', onTap: () {}),
    ),
  ),
);

void main() {
  // measured on sheen 0.6.33 (v0.6.33): at the usual text size the glyph stays beside the title however narrow the
  // row, and the title breaks inside its column
  final layouts = <double, ({Rect row, Rect glyph, Rect title, Rect value})>{
    140: (
      row: const Rect.fromLTRB(0, 0, 140, 298),
      glyph: const Rect.fromLTRB(20, 140, 38, 158),
      title: const Rect.fromLTRB(56, 6, 69, 292),
      value: const Rect.fromLTRB(81, 138, 98, 160),
    ),
    160: (
      row: const Rect.fromLTRB(0, 0, 160, 298),
      glyph: const Rect.fromLTRB(20, 140, 38, 158),
      title: const Rect.fromLTRB(56, 6, 89, 292),
      value: const Rect.fromLTRB(101, 138, 118, 160),
    ),
    200: (
      row: const Rect.fromLTRB(0, 0, 200, 100),
      glyph: const Rect.fromLTRB(20, 41, 38, 59),
      title: const Rect.fromLTRB(56, 6, 129, 94),
      value: const Rect.fromLTRB(141, 39, 158, 61),
    ),
  };

  for (final MapEntry(key: width, value: was) in layouts.entries) {
    testWidgets('at the usual text size a $width-point inline row lays out as in 0.6.33, the glyph beside', (t) async {
      await t.pumpWidget(host(_row(width)));
      expect(t.getRect(find.byType(SheenListRow)), was.row);
      expect(t.getRect(find.byType(SheenIcon).first), was.glyph);
      expect(t.getRect(find.text('Notifications')), was.title);
      expect(t.getRect(find.text('3')), was.value);
    });
  }

  testWidgets(
    'at the usual text size a row too narrow for its tile, value and chevron side by side puts the tile above',
    (t) async {
      // 120 less the sides' 28: the tile, the value, the chevron and their gaps take 99 beside a title, and don't fit
      await t.pumpWidget(host(_row(120)));
      expect(t.takeException(), isNull, reason: 'the row overflowed');
      final row = t.getRect(find.byType(SheenListRow));
      final glyph = t.getRect(find.byType(SheenIcon).first);
      final title = t.getRect(find.text('Notifications'));
      expect(glyph.bottom, lessThanOrEqualTo(title.top), reason: 'the tile sits above the title');
      for (final part in [glyph, title, t.getRect(find.text('3'))]) {
        expect(part.left, greaterThanOrEqualTo(row.left));
        expect(part.right, lessThanOrEqualTo(row.right));
      }
    },
  );
}
