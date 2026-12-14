import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// The leading widget, as wide as a glyph tile.
const _lead = SizedBox(key: ValueKey('lead'), width: 30, height: 30);

/// The trailing widget, 80 wide at every text size, so the room left to the text is known.
const _end = SizedBox(key: ValueKey('end'), width: 80, height: 26);

final _leadF = find.byKey(const ValueKey('lead'));
final _endF = find.byKey(const ValueKey('end'));
final _rowF = find.byType(SheenTileRow);

/// The text column: the caption, title and subtitle.
/// The title: its words keep under 5.5 times the text size, so the room alone decides where the trailing widget goes.
const _title = 'Team call';

final _textF = find.ancestor(of: find.text(_title), matching: find.byType(Column)).first;

/// The row width at which the text column keeps exactly 5.5 times the 17-point text size at [scale]: the 30-point
/// leading widget, 12, the text, 12 and the 80-point trailing widget.
double _edge(double scale) => 30 + 12 + 5.5 * 17 * scale + 12 + 80;

Widget _row(double width, {SheenTrailingWrap? wrap, Widget? trailing = _end, String title = _title}) => SizedBox(
  width: width,
  child: wrap == null
      ? SheenTileRow(leading: _lead, caption: 'Today', title: title, subtitle: '10:00 to 11:00', trailing: trailing)
      : SheenTileRow(
          leading: _lead,
          caption: 'Today',
          title: title,
          subtitle: '10:00 to 11:00',
          trailing: trailing,
          trailingWrap: wrap,
        ),
);

/// The places of the row, its leading widget, its text and its trailing widget.
List<Rect> _parts(WidgetTester t) => [
  t.getRect(_rowF),
  t.getRect(_leadF),
  t.getRect(_textF),
  if (_endF.evaluate().isNotEmpty) t.getRect(_endF),
];

/// Expects the trailing widget at the end of the row's first line, centred on it, as a plain row of the three has it.
void _expectInline(WidgetTester t, TextDirection direction) {
  final [row, lead, text, end] = _parts(t);
  final ltr = direction == TextDirection.ltr;
  expect(ltr ? end.right : end.left, ltr ? row.right : row.left);
  expect(end.center.dy, closeTo(row.center.dy, .01));
  expect(text.center.dy, closeTo(row.center.dy, .01));
  expect(lead.center.dy, closeTo(row.center.dy, .01));
  expect(ltr ? end.left - text.right : text.left - end.right, 12);
  expect(row.height, text.height);
}

/// Expects the trailing widget on a line of its own under the row's first line, at the end and 6 below.
void _expectWrapped(WidgetTester t, TextDirection direction) {
  final [row, lead, text, end] = _parts(t);
  final ltr = direction == TextDirection.ltr;
  final line = row.top + [lead.height, text.height].reduce((a, b) => a > b ? a : b);
  expect(end.top, closeTo(line + 6, .01));
  expect(ltr ? end.right : end.left, ltr ? row.right : row.left);
  expect(row.bottom, end.bottom);
  // the text takes the room up to the row's end, 12 after the leading widget
  expect(ltr ? text.left - lead.right : lead.left - text.right, 12);
  expect(ltr ? text.right : text.left, ltr ? row.right : row.left);
  expect(ltr ? lead.left : lead.right, ltr ? row.left : row.right);
  // the leading widget and the text stay centred on the first line
  expect(lead.center.dy, closeTo((row.top + line) / 2, .01));
  expect(text.center.dy, closeTo((row.top + line) / 2, .01));
}

void main() {
  testWidgets('SheenTrailingWrap.inline, the default, keeps the trailing widget at the end of the row however narrow', (
    t,
  ) async {
    await t.pumpWidget(host(_row(_edge(1) - 20)));
    _expectInline(t, TextDirection.ltr);
    await t.pumpWidget(host(_row(_edge(1) - 20, wrap: SheenTrailingWrap.inline)));
    _expectInline(t, TextDirection.ltr);
  });

  group('SheenTrailingWrap.wrap', () {
    testWidgets('with room for 5.5 times the text size, the row lays out as an inline one does', (t) async {
      for (final width in [361.0, _edge(1)]) {
        await t.pumpWidget(host(_row(width)));
        final inline = _parts(t);
        await t.pumpWidget(host(_row(width, wrap: SheenTrailingWrap.wrap)));
        expect(_parts(t), inline, reason: '$width');
        _expectInline(t, TextDirection.ltr);
      }
    });

    testWidgets('once the text would get less, the trailing widget moves under the row, at the end, 6 below', (
      t,
    ) async {
      await t.pumpWidget(host(_row(_edge(1) - .5, wrap: SheenTrailingWrap.wrap)));
      _expectWrapped(t, TextDirection.ltr);
      await t.pumpWidget(host(_row(200, wrap: SheenTrailingWrap.wrap)));
      _expectWrapped(t, TextDirection.ltr);
    });

    testWidgets('right to left, the end is the left', (t) async {
      await t.pumpWidget(host(_row(_edge(1), wrap: SheenTrailingWrap.wrap), direction: TextDirection.rtl));
      _expectInline(t, TextDirection.rtl);
      await t.pumpWidget(host(_row(_edge(1) - .5, wrap: SheenTrailingWrap.wrap), direction: TextDirection.rtl));
      _expectWrapped(t, TextDirection.rtl);
    });

    testWidgets('a word wider than the room beside the trailing widget moves it under, so the word keeps to a line', (
      t,
    ) async {
      // 60 past the edge: more than 5.5 times the text size, less than the one long word of the title
      await t.pumpWidget(host(_row(_edge(1) + 60, wrap: SheenTrailingWrap.wrap, title: 'Teammeetings')));
      expect(t.getRect(_endF).top, greaterThan(t.getRect(find.text('Teammeetings')).bottom));
      expect(wordsSplit(t, _rowF), isEmpty);
    });

    testWidgets('the threshold grows with the text size', (t) async {
      // 5.5 times 34 points at twice the text size
      await t.pumpWidget(host(_row(_edge(2), wrap: SheenTrailingWrap.wrap), textScale: 2));
      _expectInline(t, TextDirection.ltr);
      await t.pumpWidget(host(_row(_edge(2) - .5, wrap: SheenTrailingWrap.wrap), textScale: 2));
      _expectWrapped(t, TextDirection.ltr);
      // a width that keeps the widget inline at the default size
      await t.pumpWidget(host(_row(_edge(2) - .5, wrap: SheenTrailingWrap.wrap)));
      _expectInline(t, TextDirection.ltr);
    });

    testWidgets('a row with no trailing widget lays out as an inline one does', (t) async {
      await t.pumpWidget(host(_row(200, trailing: null)));
      final inline = _parts(t);
      await t.pumpWidget(host(_row(200, wrap: SheenTrailingWrap.wrap, trailing: null)));
      expect(_parts(t), inline);
    });

    testWidgets('a tap reaches the trailing widget on its own line', (t) async {
      var taps = 0;
      final button = SheenSecondaryButton(label: 'Open', onPressed: () => taps++);
      await t.pumpWidget(host(_row(200, wrap: SheenTrailingWrap.wrap, trailing: button)));
      final row = t.getRect(_rowF), open = t.getRect(find.byType(SheenSecondaryButton));
      expect(open.right, row.right);
      expect(open.top, greaterThan(t.getRect(_textF).bottom));
      await t.tap(find.text('Open'));
      expect(taps, 1);
    });
  });
}
