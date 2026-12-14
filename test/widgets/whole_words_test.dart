import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// A booking's head row at the largest text on a phone: its date beside the calendar tile and its status pill, which
/// goes under the date, in a column 314 wide.
Widget _head({required String date, required String status}) => SingleChildScrollView(
  child: SizedBox(
    width: 314,
    child: SheenTileRow(
      icon: SheenIcons.calendar,
      title: date,
      subtitle: '3 h · 2 pros',
      trailing: SheenStatusPill(label: status, tone: SheenTone.success, size: SheenPillSize.medium),
      trailingWrap: SheenTrailingWrap.wrap,
    ),
  ),
);

void main() {
  setUpAll(loadPhoneFonts);

  testWidgets('in real fonts at the largest text, a one-word pill keeps its word on one line, within the row', (
    t,
  ) async {
    await t.pumpWidget(
      host(
        _head(date: 'Tue 14 Oct', status: 'Confirmed'),
        textScale: largestTextScale,
        theme: phoneFontTheme,
      ),
    );
    expect(wordsSplit(t, find.byType(SheenStatusPill)), isEmpty);
    expect(t.getRect(find.byType(SheenStatusPill)).width, lessThanOrEqualTo(314));
  });

  testWidgets('in real fonts at the largest text, right to left, an Arabic date keeps each word whole', (t) async {
    await t.pumpWidget(
      host(
        _head(date: 'الثلاثاء 14 أكتوبر · 10:00 ص', status: 'مؤكد'),
        textScale: largestTextScale,
        theme: phoneFontTheme,
        direction: TextDirection.rtl,
      ),
    );
    expect(wordsSplit(t, find.byType(SheenTileRow)), isEmpty);
  });

  testWidgets('at the default size the words keep their size', (t) async {
    await t.pumpWidget(
      host(
        _head(date: 'Tue 14 Oct', status: 'Confirmed'),
        theme: phoneFontTheme,
      ),
    );
    expect(t.getSize(find.text('Confirmed')).height, closeTo(13 * 1.5, .5));
  });
}
