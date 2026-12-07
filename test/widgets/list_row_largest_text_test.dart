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

      testWidgets('a value before the pill gives way to it, and nothing runs past the row', (t) async {
        _smallPhone(t);
        await t.pumpWidget(
          host(
            _list(_row(value: '12')),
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
