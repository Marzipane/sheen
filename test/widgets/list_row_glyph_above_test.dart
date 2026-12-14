import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// A row with a glyph tile, [title] in bold and a switch at its end that may go under, [width] wide.
Widget _row(double width, String title) => SingleChildScrollView(
  child: SizedBox(
    width: width,
    child: SheenListRow(
      icon: SheenIcons.card,
      title: title,
      titleWeight: SheenWeight.bold,
      trailing: SheenSwitch(value: true, semanticLabel: title, onChanged: (_) {}),
      trailingWrap: SheenTrailingWrap.wrap,
    ),
  ),
);

/// The glyph tile: the row's first icon.
Rect _glyph(WidgetTester t) => t.getRect(find.byType(SheenIcon).first);

void main() {
  setUpAll(loadPhoneFonts);

  for (final (title, width) in [('Mastercard •••• 8810', 340.0), ('Professionals', 360.0)]) {
    testWidgets('at the largest text "$title", too wide beside the glyph, goes under it at full width, whole', (
      t,
    ) async {
      await t.pumpWidget(host(_row(width, title), textScale: largestTextScale, theme: phoneFontTheme));
      expect(wordsSplit(t, find.byType(SheenListRow)), isEmpty);
      final text = t.getRect(find.text(title));
      expect(_glyph(t).bottom, lessThanOrEqualTo(text.top), reason: 'the glyph sits above the words');
      expect(text.left, lessThan(_glyph(t).right), reason: 'the words start at the row start, under the glyph');
    });
  }

  testWidgets('right to left the glyph above keeps to the row start, the right', (t) async {
    await t.pumpWidget(
      host(
        _row(340, 'Mastercard •••• 8810'),
        textScale: largestTextScale,
        theme: phoneFontTheme,
        direction: TextDirection.rtl,
      ),
    );
    final row = t.getRect(find.byType(SheenListRow));
    expect(_glyph(t).center.dx, greaterThan(row.center.dx));
    expect(_glyph(t).bottom, lessThanOrEqualTo(t.getRect(find.text('Mastercard •••• 8810')).top));
  });

  testWidgets('a short title keeps the glyph beside it, at the largest text too', (t) async {
    await t.pumpWidget(host(_row(340, 'Hours'), textScale: largestTextScale, theme: phoneFontTheme));
    final text = t.getRect(find.text('Hours'));
    expect(_glyph(t).right, lessThanOrEqualTo(text.left));
    expect(_glyph(t).center.dy, closeTo(text.center.dy, 1));
  });
}
