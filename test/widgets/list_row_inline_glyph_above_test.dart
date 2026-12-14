import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// A settings row as an account page lists them: a glyph tile, the title, and a chevron, 361 wide (a 402-point phone
/// less its page's sides and the card's).
Widget _row(String title, {double width = 361}) => SingleChildScrollView(
  child: SizedBox(
    width: width,
    child: SheenListRow(icon: SheenIcons.bell, title: title, onTap: () {}),
  ),
);

/// The glyph tile: the row's first icon.
Rect _glyph(WidgetTester t) => t.getRect(find.byType(SheenIcon).first);

void main() {
  setUpAll(loadPhoneFonts);

  testWidgets(
    'a row with its trailing widget inline, at the largest text: "Notifications" goes under the glyph, whole',
    (t) async {
      await t.pumpWidget(host(_row('Notifications'), textScale: largestTextScale, theme: phoneFontTheme));
      expect(t.takeException(), isNull);
      expect(wordsSplit(t, find.byType(SheenListRow)), isEmpty);
      final text = t.getRect(find.text('Notifications'));
      expect(_glyph(t).bottom, lessThanOrEqualTo(text.top), reason: 'the glyph sits above the words');
      expect(text.left, lessThan(_glyph(t).right), reason: 'the words start at the row start, under the glyph');
    },
  );

  testWidgets('a title that fits beside the glyph at the largest text keeps it there, whole', (t) async {
    // "Addresses" fits beside the glyph in this font; on a phone whose font sets it wider it goes under, as above
    await t.pumpWidget(host(_row('Addresses'), textScale: largestTextScale, theme: phoneFontTheme));
    expect(wordsSplit(t, find.byType(SheenListRow)), isEmpty);
    expect(t.getRect(find.text('Addresses')).left, greaterThan(_glyph(t).right));
  });

  testWidgets('at the usual text size the glyph stays beside the title, centred on it', (t) async {
    await t.pumpWidget(host(_row('Notifications'), theme: phoneFontTheme));
    final text = t.getRect(find.text('Notifications'));
    expect(text.left, greaterThan(_glyph(t).right));
    expect(text.center.dy, moreOrLessEquals(_glyph(t).center.dy, epsilon: 1));
  });
}
