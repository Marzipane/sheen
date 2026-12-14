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

  testWidgets('a longest word wider than the room beside the box moves the box under it, even past 5.5 em', (t) async {
    // 361 wide: the room beside the box passes 5.5 em, but not the width of "conversation"
    await t.pumpWidget(
      host(
        SingleChildScrollView(
          child: SizedBox(
            width: 361,
            child: SheenListRow(
              title: 'Company and conversation',
              titleWeight: SheenWeight.bold,
              density: SheenRowDensity.comfortable,
              trailing: SheenCheckBox(
                value: false,
                semanticLabel: 'Company and conversation',
                tapTargetSize: SheenTapTargetSize.shrinkWrap,
                onChanged: (_) {},
              ),
              trailingWrap: SheenTrailingWrap.wrap,
            ),
          ),
        ),
        textScale: largestTextScale,
        theme: phoneFontTheme,
      ),
    );
    expect(wordsSplit(t, find.byType(SheenListRow)), isEmpty);
    expect(
      t.getRect(find.byType(SheenCheckBox)).top,
      greaterThanOrEqualTo(t.getRect(find.text('Company and conversation')).bottom),
    );
  });

  testWidgets('a word wider than the whole row breaks only then, and keeps the text size the reader chose', (t) async {
    // 300 wide: "conversation" is wider than the whole text column, the box already under it
    await t.pumpWidget(
      host(
        SingleChildScrollView(
          child: SizedBox(
            width: 300,
            child: SheenListRow(
              title: 'Company and conversation',
              titleWeight: SheenWeight.bold,
              density: SheenRowDensity.comfortable,
              trailing: SheenCheckBox(
                value: false,
                semanticLabel: 'Company and conversation',
                tapTargetSize: SheenTapTargetSize.shrinkWrap,
                onChanged: (_) {},
              ),
              trailingWrap: SheenTrailingWrap.wrap,
            ),
          ),
        ),
        textScale: largestTextScale,
        theme: phoneFontTheme,
      ),
    );
    expect(wordsSplit(t, find.byType(SheenListRow)), ['conversation']);
    expect(MediaQuery.textScalerOf(t.element(find.text('Company and conversation'))).scale(1), largestTextScale);
    expect(
      t.getRect(find.byType(SheenCheckBox)).top,
      greaterThanOrEqualTo(t.getRect(find.text('Company and conversation')).bottom),
    );
  });

  testWidgets('right to left the moved switch keeps to the row end, the left', (t) async {
    await t.pumpWidget(host(_row(), textScale: largestTextScale, theme: phoneFontTheme, direction: TextDirection.rtl));
    expect(t.getRect(find.byType(SheenSwitch)).center.dx, lessThan(t.getRect(find.byType(SheenListRow)).center.dx));
  });
}
