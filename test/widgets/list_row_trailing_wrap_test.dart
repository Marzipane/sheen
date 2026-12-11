import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

Widget _row({SheenTrailingWrap wrap = SheenTrailingWrap.wrap}) => SingleChildScrollView(
  child: SizedBox(
    width: 361,
    child: SheenListRow(
      icon: SheenIcons.chat,
      title: 'WhatsApp updates',
      subtitle: 'Booking and visit-day news',
      trailing: SheenSwitch(value: true, semanticLabel: 'WhatsApp updates', onChanged: (_) {}),
      trailingWrap: wrap,
    ),
  ),
);

void main() {
  setUpAll(loadPhoneFonts);

  testWidgets('at the largest text a wrapping row moves its switch under the title, and no word splits', (t) async {
    await t.pumpWidget(host(_row(), textScale: largestTextScale, theme: phoneFontTheme));
    expect(wordsSplit(t, find.byType(SheenListRow)), isEmpty);
    expect(
      t.getRect(find.byType(SheenSwitch)).top,
      greaterThanOrEqualTo(t.getRect(find.text('WhatsApp updates')).bottom),
    );
  });

  testWidgets('at the default size a wrapping row looks as an inline one: the switch at the end, centred', (t) async {
    await t.pumpWidget(host(_row(wrap: SheenTrailingWrap.inline), theme: phoneFontTheme));
    final inline = t.getRect(find.byType(SheenSwitch));
    final title = t.getRect(find.text('WhatsApp updates'));
    await t.pumpWidget(host(_row(), theme: phoneFontTheme));
    expect(t.getRect(find.byType(SheenSwitch)), inline);
    expect(t.getRect(find.text('WhatsApp updates')), title);
  });

  testWidgets('right to left the moved switch keeps to the row end, the left', (t) async {
    await t.pumpWidget(host(_row(), textScale: largestTextScale, theme: phoneFontTheme, direction: TextDirection.rtl));
    expect(t.getRect(find.byType(SheenSwitch)).center.dx, lessThan(t.getRect(find.byType(SheenListRow)).center.dx));
  });
}
