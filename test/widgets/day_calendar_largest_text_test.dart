import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// A month in a card on a small phone (343 wide less the card's 16 each side), in a scroll view as a page holds it.
Widget _month() => SingleChildScrollView(
  child: SizedBox(
    width: 311,
    child: SheenDayCalendar(
      month: DateTime(2026, 12),
      picked: DateTime(2026, 12, 12),
      weekdayLabels: const ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
      isMarked: (d) => d.day > 12,
      onDay: (_) {},
    ),
  ),
);

/// How many lines the figure [day] takes.
int _lines(WidgetTester t, int day) {
  final paragraph = t.renderObject<RenderParagraph>(
    find.descendant(of: find.byKey(ValueKey('sheen-day-calendar-$day')), matching: find.byType(RichText)),
  );
  final text = paragraph.text.toPlainText();
  return paragraph
      .getBoxesForSelection(TextSelection(baseOffset: 0, extentOffset: text.length))
      .map((box) => box.top.round())
      .toSet()
      .length;
}

void main() {
  setUpAll(loadPhoneFonts);

  testWidgets('at the largest text every day shows its whole figure on one line inside its cell', (t) async {
    await t.pumpWidget(host(_month(), textScale: largestTextScale, theme: phoneFontTheme));
    for (var day = 1; day <= 31; day++) {
      final cell = t.getRect(find.byKey(ValueKey('sheen-day-calendar-$day')));
      final figure = t.getRect(find.text('$day'));
      expect(_lines(t, day), 1, reason: 'day $day');
      expect(
        cell.contains(figure.topLeft) && cell.contains(figure.bottomRight - const Offset(.01, .01)),
        isTrue,
        reason: 'day $day: $figure outside $cell',
      );
    }
  });

  testWidgets('at the default size the figures keep their 13 points', (t) async {
    await t.pumpWidget(host(_month(), theme: phoneFontTheme));
    expect(t.getSize(find.text('28')).height, closeTo(t.getSize(find.text('1')).height, .01));
    expect(t.widget<Text>(find.text('28')).style?.fontSize, 13);
  });
}
