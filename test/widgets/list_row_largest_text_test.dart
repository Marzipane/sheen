import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// The largest text size of a phone's accessibility settings.
const _largest = 3.1;

/// A small phone's list: 375 wide less the page's 16 at each side. Its comfortable first-line rows give their text
/// 265: 343 less the group's 2 and the row's 16 at each side, the 30-point tile and the 12 after it.
const _listWidth = 343.0;

const _title = 'Weekly report';
const _sub = 'Monday, 3 items';

/// A comfortable first-line row with the value "12" and a "Confirmed" pill in a 300-point list at the standard size,
/// left to right: the row, the value and the pill side by side under the text. 0.6.21's rects, with the title and the
/// value on the web row's line of 1.5 since 0.6.34: the title's line 4 taller, the value as tall as the pill.
const _fitRow = Rect.fromLTRB(2, 0, 298, 102),
    _fitValue = Rect.fromLTRB(60, 62, 94, 88),
    _fitPill = Rect.fromLTRB(106, 62, 243, 88);

/// [r] mirrored on the 800-point test screen, as a right-to-left page sets it.
Rect _mirror(Rect r) => Rect.fromLTRB(800 - r.right, r.top, 800 - r.left, r.bottom);

Finder _chevron() => find.byWidgetPredicate((w) => w is SheenIcon && w.name == SheenIcons.chevron);

Widget _row({String pill = 'Confirmed', String? value, VoidCallback? onTap}) => SheenListRow(
  title: _title,
  subtitle: _sub,
  icon: SheenIcons.document,
  value: value,
  density: SheenRowDensity.comfortable,
  trailingAlign: SheenRowTrailingAlign.firstLine,
  trailing: SheenStatusPill(label: pill, tone: SheenTone.success, size: SheenPillSize.medium),
  onTap: onTap,
);

Widget _list(Widget row) => Padding(
  padding: const EdgeInsets.symmetric(horizontal: 16),
  child: SizedBox(
    width: _listWidth,
    child: SheenListGroup(children: [row]),
  ),
);

/// [_list] on a page that scrolls, as a list taller than the phone sits: a row with a value and a pill under its text
/// at the largest text is taller than a small phone.
Widget _scrolling(Widget row) => SingleChildScrollView(child: _list(row));

/// A small phone: 375 by 667 points.
void _smallPhone(WidgetTester t) {
  t.view
    ..devicePixelRatio = 2
    ..physicalSize = const Size(375 * 2, 667 * 2);
  addTearDown(t.view.reset);
}

/// The row's text column: from the title's start to the row's end less its side, mirrored right to left.
Rect _column(WidgetTester t, TextDirection direction) {
  final row = t.getRect(find.byType(SheenListRow));
  final title = t.getRect(find.text(_title));
  return direction == TextDirection.ltr
      ? Rect.fromLTRB(title.left, row.top, row.right - 16, row.bottom)
      : Rect.fromLTRB(row.left + 16, row.top, title.right, row.bottom);
}

void main() {
  for (final direction in TextDirection.values) {
    group('largest text, ${direction.name}', () {
      testWidgets('a pill wider than the text column fits under the title, its label wrapped', (t) async {
        _smallPhone(t);
        await t.pumpWidget(host(_list(_row()), textScale: _largest, direction: direction));
        expect(t.takeException(), isNull);
        final column = _column(t, direction);
        final pill = t.getRect(find.byType(SheenStatusPill));
        expect(pill.width, lessThanOrEqualTo(column.width));
        expect(pill.left, greaterThanOrEqualTo(column.left));
        expect(pill.right, lessThanOrEqualTo(column.right));
        expect(pill.top, greaterThan(t.getRect(find.text(_sub)).bottom), reason: 'the pill sits under the text');
        // the label stays whole inside the pill, over more lines
        final label = t.getRect(find.text('Confirmed'));
        expect(label.left, greaterThanOrEqualTo(pill.left));
        expect(label.right, lessThanOrEqualTo(pill.right));
        expect(label.bottom, lessThanOrEqualTo(pill.bottom));
        expect(t.renderObject<RenderParagraph>(find.text('Confirmed')).didExceedMaxLines, isFalse);
      });

      testWidgets('a tappable row keeps its pill and chevron on screen and takes a tap on the pill', (t) async {
        _smallPhone(t);
        var taps = 0;
        await t.pumpWidget(
          host(
            _list(_row(onTap: () => taps++)),
            textScale: _largest,
            direction: direction,
          ),
        );
        expect(t.takeException(), isNull);
        final row = t.getRect(find.byType(SheenListRow));
        final screen = Offset.zero & t.view.physicalSize / t.view.devicePixelRatio;
        for (final part in [find.byType(SheenStatusPill), _chevron()]) {
          final rect = t.getRect(part);
          expect(row.left <= rect.left && rect.right <= row.right, isTrue, reason: '$part inside the row');
          expect(screen.contains(rect.topLeft) && screen.contains(rect.bottomRight), isTrue, reason: '$part on screen');
        }
        await t.tap(find.byType(SheenStatusPill));
        expect(taps, 1);
      });

      testWidgets('a value before the pill keeps a line of its own, and nothing runs past the row', (t) async {
        _smallPhone(t);
        await t.pumpWidget(
          host(
            _scrolling(_row(value: '12')),
            textScale: _largest,
            direction: direction,
          ),
        );
        expect(t.takeException(), isNull);
        final column = _column(t, direction);
        final pill = t.getRect(find.byType(SheenStatusPill));
        expect(pill.left, greaterThanOrEqualTo(column.left));
        expect(pill.right, lessThanOrEqualTo(column.right));
      });

      // a narrow list gives the value and the pill a line each under the text when they don't fit side by side: the
      // value a block, the pill 5 under it at the start
      for (final value in ['12', 'AED 212.27']) {
        testWidgets('a value and a pill too wide to share a line take a line each, the value first ($value)', (
          t,
        ) async {
          _smallPhone(t);
          await t.pumpWidget(
            host(
              _scrolling(_row(value: value)),
              textScale: _largest,
              direction: direction,
            ),
          );
          expect(t.takeException(), isNull);
          final column = _column(t, direction);
          // the title's longest word ("Weekly", six squares of the test font's 52.7) is wider than the 265 beside the
          // tile, so the tile goes above and the text takes the row's 307
          expect(column.width, 307);
          final shown = t.getRect(find.text(value));
          final pill = t.getRect(find.byType(SheenStatusPill));
          final paragraph = t.renderObject<RenderParagraph>(find.text(value));
          final natural = paragraph.getMaxIntrinsicWidth(double.infinity);
          if (natural <= column.width) {
            // whole
            expect(shown.width, natural);
            expect(paragraph.didExceedMaxLines, isFalse);
          } else {
            // wider than the column alone: it wraps over more lines within the column, every letter shown
            expect(shown.width, lessThanOrEqualTo(column.width + .01));
            expect(paragraph.didExceedMaxLines, isFalse);
            // taller than its one line at an unbounded width
            expect(shown.height, greaterThan(paragraph.getMinIntrinsicHeight(double.infinity)));
          }
          for (final part in [shown, pill]) {
            expect(part.left, greaterThanOrEqualTo(column.left - .01));
            expect(part.right, lessThanOrEqualTo(column.right + .01));
          }
          // both at the start, under the text, the pill 5 under the value
          expect(shown.top, greaterThan(t.getRect(find.text(_sub)).bottom));
          expect(pill.top - shown.bottom, moreOrLessEquals(5, epsilon: .01));
          if (direction == TextDirection.ltr) {
            expect(shown.left, column.left);
            expect(pill.left, column.left);
          } else {
            expect(shown.right, column.right);
            expect(pill.right, column.right);
          }
        });
      }

      testWidgets('a value and a pill that fit side by side under the text keep one line', (t) async {
        // 300 wide is a narrow list at the standard size: its rows' text columns are 222 wide
        await t.pumpWidget(
          host(
            SizedBox(
              width: 300,
              child: SheenListGroup(children: [_row(value: '12')]),
            ),
            direction: direction,
          ),
        );
        expect(t.takeException(), isNull);
        final column = _column(t, direction);
        final shown = t.getRect(find.text('12'));
        final pill = t.getRect(find.byType(SheenStatusPill));
        expect(shown.top, greaterThan(t.getRect(find.text(_sub)).bottom));
        // one line: centred on each other, 12 apart, from the start
        expect(shown.center.dy, pill.center.dy);
        if (direction == TextDirection.ltr) {
          expect(shown.left, column.left);
          expect(pill.left - shown.right, 12);
        } else {
          expect(shown.right, column.right);
          expect(shown.left - pill.right, 12);
        }
        // the rects 0.6.34 gives them, on an 800-point test screen
        final ltr = direction == TextDirection.ltr;
        expect(t.getRect(find.byType(SheenListRow)), ltr ? _fitRow : _mirror(_fitRow));
        expect(shown, ltr ? _fitValue : _mirror(_fitValue));
        expect(pill, ltr ? _fitPill : _mirror(_fitPill));
      });

      testWidgets('the loading skeleton of such a row fits as well', (t) async {
        _smallPhone(t);
        await t.pumpWidget(
          host(
            SheenSkeletonScope(
              label: 'Loading',
              child: _list(_row(pill: 'Loading…')),
            ),
            textScale: _largest,
            direction: direction,
          ),
        );
        expect(t.takeException(), isNull);
        final column = _column(t, direction);
        final pill = t.getRect(find.byType(SheenStatusPill));
        expect(pill.left, greaterThanOrEqualTo(column.left));
        expect(pill.right, lessThanOrEqualTo(column.right));
      });
    });
  }

  testWidgets('a pill that fits keeps its size and its label one line', (t) async {
    const alone = SheenStatusPill(label: 'Confirmed', tone: SheenTone.success, size: SheenPillSize.medium);
    await t.pumpWidget(host(const UnconstrainedBox(child: alone)));
    final natural = t.getSize(find.byType(SheenStatusPill));
    // 300 wide is a narrow list at the standard size: the pill moves under the text and has room there
    await t.pumpWidget(host(SizedBox(width: 300, child: SheenListGroup(children: [_row()]))));
    expect(t.takeException(), isNull);
    expect(t.getSize(find.byType(SheenStatusPill)), natural);
  });
}
