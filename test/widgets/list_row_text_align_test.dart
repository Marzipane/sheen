import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _title = 'Reminders';

/// A title long enough to wrap onto more lines than one.
const _longTitle = 'Reminders before every visit of the week ahead';

/// A subtitle long enough to wrap onto more lines than one.
const _longSubtitle = 'Before each visit, and when a plan changes or a visit moves to another day';

/// A row to test, the texts it shows and how far its text column starts from the row's start.
typedef _Case = ({String name, Widget row, List<String> texts, double start});

final _cases = <_Case>[
  (name: 'a list row with a title alone', row: const SheenListRow(title: _title), texts: const [_title], start: 14),
  (
    name: 'a list row with a long title and a subtitle',
    row: const SheenListRow(title: _longTitle, subtitle: _longSubtitle),
    texts: const [_longTitle, _longSubtitle],
    start: 14,
  ),
  (
    name: 'a list row with a value',
    row: const SheenListRow(title: _title, value: '3 items'),
    texts: const [_title],
    start: 14,
  ),
  (
    name: 'a first-line list row with a value and a subtitle',
    row: const SheenListRow(
      title: _title,
      subtitle: _longSubtitle,
      value: '3 items',
      trailingAlign: SheenRowTrailingAlign.firstLine,
    ),
    texts: const [_title, _longSubtitle],
    start: 14,
  ),
  (
    name: 'a tile row with a caption, a long title and a subtitle',
    row: const SheenTileRow(icon: SheenIcons.calendar, caption: 'Today', title: _longTitle, subtitle: _longSubtitle),
    texts: const ['Today', _longTitle, _longSubtitle],
    // the 30-point tile and the 12 after it
    start: 42,
  ),
];

/// The start edge of the words of each line of [text] on the screen: their left, or their right in right-to-left
/// text. The space that ends a wrapped line hangs past its edge, so it does not count.
List<double> _lineStarts(WidgetTester t, String text, TextDirection direction) {
  final paragraph = t.renderObject<RenderParagraph>(find.text(text));
  final dx = paragraph.localToGlobal(Offset.zero).dx;
  final ltr = direction == TextDirection.ltr;
  final starts = <double, double>{};
  for (final word in RegExp(r'\S+').allMatches(text)) {
    for (final box in paragraph.getBoxesForSelection(TextSelection(baseOffset: word.start, extentOffset: word.end))) {
      final start = ltr ? box.left : box.right;
      starts.update(box.top, (s) => ltr ? math.min(s, start) : math.max(s, start), ifAbsent: () => start);
    }
  }
  return [for (final s in starts.values) dx + s];
}

/// Where the text column of [c] starts on the screen.
double _columnStart(WidgetTester t, _Case c, TextDirection direction) {
  final row = t.getRect(find.byWidget(c.row));
  return direction == TextDirection.ltr ? row.left + c.start : row.right - c.start;
}

Widget _inGroup(Widget row) => row is SheenListRow ? SheenListGroup(children: [row]) : row;

/// [row] in a list at 361 wide inside a centred text style.
Widget _centred(Widget row) => DefaultTextStyle.merge(
  textAlign: TextAlign.center,
  child: SizedBox(width: 361, child: _inGroup(row)),
);

/// [row] in a list at 361 wide on a plain page.
Widget _plain(Widget row) => SizedBox(width: 361, child: _inGroup(row));

/// [row] in a list among a status screen's details.
Widget _status(Widget row) => SizedBox(
  width: 390,
  height: 844,
  child: SheenStatusScreen(
    icon: SheenIcons.calendar,
    title: 'Plan saved',
    message: 'We will remind you before each visit.',
    details: [_inGroup(row)],
  ),
);

void main() {
  for (final direction in TextDirection.values) {
    for (final c in _cases) {
      group('${c.name}, ${direction.name}', () {
        testWidgets('inside a centred text style its texts start at their column\'s start, where they start on a plain '
            'page', (t) async {
          await t.pumpWidget(host(_plain(c.row), direction: direction));
          final plain = {for (final text in c.texts) text: _lineStarts(t, text, direction)};
          await t.pumpWidget(host(_centred(c.row), direction: direction));
          final start = _columnStart(t, c, direction);
          for (final text in c.texts) {
            final lines = _lineStarts(t, text, direction);
            expect(lines, everyElement(closeTo(start, .01)), reason: text);
            expect(lines, plain[text], reason: text);
          }
          // the long texts wrap, so a centred line would show
          if (c.texts.contains(_longSubtitle)) expect(_lineStarts(t, _longSubtitle, direction).length, greaterThan(1));
        });

        testWidgets('among a status screen\'s details its texts start at their column\'s start', (t) async {
          await t.pumpWidget(host(_status(c.row), direction: direction));
          final start = _columnStart(t, c, direction);
          for (final text in c.texts) {
            expect(_lineStarts(t, text, direction), everyElement(closeTo(start, .01)), reason: text);
          }
        });
      });
    }
  }
}
