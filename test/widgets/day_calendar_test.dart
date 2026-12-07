import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _labels = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];

/// December 2026 starts on a Tuesday and has 31 days.
final _month = DateTime(2026, 12);

Widget _calendar({
  double width = 328,
  DateTime? picked,
  bool Function(DateTime day)? isDayOff,
  bool Function(DateTime day)? isMarked,
  ValueChanged<DateTime>? onDay,
  String Function(DateTime day)? dayLabel,
  int firstDayOfWeek = DateTime.monday,
  TextDirection direction = TextDirection.ltr,
  Brightness brightness = Brightness.light,
}) => host(
  SizedBox(
    width: width,
    child: SheenDayCalendar(
      month: _month,
      picked: picked,
      isDayOff: isDayOff,
      isMarked: isMarked,
      weekdayLabels: _labels,
      firstDayOfWeek: firstDayOfWeek,
      dayLabel: dayLabel,
      onDay: onDay ?? (_) {},
    ),
  ),
  direction: direction,
  brightness: brightness,
);

Finder _day(int n) => find.byKey(ValueKey('sheen-day-calendar-$n'));

SheenColors _colors(Brightness b) => b == Brightness.light ? SheenColors.light() : SheenColors.dark();

void main() {
  group('SheenDayCalendar', () {
    testWidgets('7 columns 4 apart, days 36 high in rows 4 apart', (t) async {
      await t.pumpWidget(_calendar());
      final cell = (328 - 6 * 4) / 7;
      // Tuesday the 1st sits in the second column with Monday first
      final one = t.getRect(_day(1));
      expect(one.width, moreOrLessEquals(cell, epsilon: .01));
      expect(one.height, 36);
      expect(one.left, moreOrLessEquals(cell + 4, epsilon: .01));
      expect(t.getRect(_day(2)).left - one.right, moreOrLessEquals(4, epsilon: .01));
      // the 7th is a Monday: the first column of the next row
      final seven = t.getRect(_day(7));
      expect(seven.left, 0);
      expect(seven.top - one.bottom, 4);
      expect(t.getRect(_day(6)).right, moreOrLessEquals(328, epsilon: .01));
    });

    testWidgets('weekday heads 11 semibold in the tertiary text colour, centred over their column, 8 above the days', (
      t,
    ) async {
      await t.pumpWidget(_calendar());
      final c = SheenColors.light();
      final style = t.widget<Text>(find.text('Mo')).style!;
      expect(style.fontSize, 11);
      expect(style.fontWeight, SheenWeight.semibold);
      expect(style.color, c.textTertiary);
      final cell = (328 - 6 * 4) / 7;
      expect(t.getRect(find.text('Tu')).center.dx, moreOrLessEquals(cell + 4 + cell / 2, epsilon: .5));
      // the heads' own 4 below them and the grid's 4
      expect(t.getRect(_day(1)).top - t.getRect(find.text('Tu')).bottom, 8);
    });

    testWidgets('the first weekday comes from firstDayOfWeek and the heads rotate with it', (t) async {
      await t.pumpWidget(_calendar(firstDayOfWeek: DateTime.sunday));
      final cell = (328 - 6 * 4) / 7;
      expect(t.getRect(find.text('Su')).left, lessThan(t.getRect(find.text('Mo')).left));
      // Tuesday is the third column when the week starts on Sunday
      expect(t.getRect(_day(1)).left, moreOrLessEquals(2 * (cell + 4), epsilon: .01));
    });

    testWidgets('right to left the columns mirror: the week starts at the right', (t) async {
      await t.pumpWidget(_calendar(direction: TextDirection.rtl));
      final cell = (328 - 6 * 4) / 7;
      final box = t.getRect(find.byType(SheenDayCalendar));
      expect(t.getRect(_day(7)).right, moreOrLessEquals(box.right, epsilon: .01));
      expect(t.getRect(_day(1)).right, moreOrLessEquals(box.right - cell - 4, epsilon: .01));
      expect(t.getRect(_day(6)).left, moreOrLessEquals(box.left, epsilon: .01));
      expect(t.getRect(find.text('Mo')).center.dx, greaterThan(t.getRect(find.text('Su')).center.dx));
    });

    for (final b in Brightness.values) {
      testWidgets('days 13 in tabular figures in the text colour; the picked one an inverted capsule ($b)', (t) async {
        await t.pumpWidget(_calendar(picked: DateTime(2026, 12, 28), brightness: b));
        final c = _colors(b);
        final plain = t.widget<Text>(find.text('27')).style!;
        expect(plain.fontSize, 13);
        expect(plain.fontFeatures, contains(const FontFeature.tabularFigures()));
        expect(plain.color, c.text);
        expect(plain.fontWeight, isNot(SheenWeight.bold));
        final on = t.widget<Text>(find.text('28')).style!;
        expect(on.fontSize, 13);
        expect(on.color, c.background);
        expect(on.fontWeight, SheenWeight.bold);
        // the whole cell, 36 high with 18-point corners, in the text colour
        final cell = t.getSize(_day(28));
        expect(
          t.renderObject(_day(28)),
          paints..rrect(rrect: RRect.fromLTRBR(0, 0, cell.width, 36, const Radius.circular(18)), color: c.text),
        );
        expect(t.renderObject(_day(27)), isNot(paints..rrect()));
      });

      testWidgets('a marked day draws the accent along the foot of its capsule, as inset 0 -3px 0 -1px ($b)', (
        t,
      ) async {
        await t.pumpWidget(_calendar(isMarked: (d) => d.day == 29, brightness: b));
        final c = _colors(b);
        final w = t.getSize(_day(29)).width;
        expect(
          t.renderObject(_day(29)),
          paints..path(
            color: c.accent,
            // 2 thick under the figures: the box less its copy grown by 1 and lifted by 3
            includes: [Offset(w / 2, 34.5), Offset(w / 2, 35.5)],
            // nothing above the line, and nothing past the capsule's top or sides that a clip would have to cut away
            excludes: [
              Offset(w / 2, 33.5),
              Offset(w / 2, 18),
              Offset(w / 2, 2),
              Offset(w / 2, -.5),
              const Offset(-.5, 18),
              Offset(w + .5, 18),
            ],
          ),
        );
        expect(t.renderObject(_day(28)), isNot(paints..path()));
      });

      testWidgets('a day off is in the tertiary text colour and takes no tap ($b)', (t) async {
        final tapped = <DateTime>[];
        await t.pumpWidget(_calendar(isDayOff: (d) => d.day == 30, onDay: tapped.add, brightness: b));
        final c = _colors(b);
        expect(t.widget<Text>(find.text('30')).style!.color, c.textTertiary);
        await t.tap(_day(30));
        expect(tapped, isEmpty);
        await t.tap(_day(29));
        expect(tapped, [DateTime(2026, 12, 29)]);
      });
    }

    testWidgets('a marked day draws its line alone: no accent at the top or the sides of its capsule, no seam', (
      t,
    ) async {
      const ratio = 3.0, shotKey = ValueKey('shot');
      await t.pumpWidget(
        host(
          RepaintBoundary(
            key: shotKey,
            child: SizedBox(
              width: 328,
              child: SheenDayCalendar(
                month: _month,
                isMarked: (d) => d.day == 29,
                weekdayLabels: _labels,
                onDay: (_) {},
              ),
            ),
          ),
        ),
      );
      final shot = find.byKey(shotKey);
      final cell = t.getRect(_day(29)).shift(-t.getTopLeft(shot));
      final capture = t.renderObject<RenderRepaintBoundary>(shot).toImage(pixelRatio: ratio);
      final (pixels, width) = (await t.runAsync(() async {
        final image = await capture;
        final data = await image.toByteData();
        final width = image.width;
        image.dispose();
        return (data!, width);
      }))!;
      // the colour of the device pixel under the point (x, y) of the shot, as 0xRRGGBBAA (premultiplied)
      int at(int x, int y) => pixels.getUint32((y * width + x) * 4);
      List<int> span(double from, double to) => [for (var i = (from * ratio).floor(); i < (to * ratio).ceil(); i++) i];

      final seams = <String>[];
      void clear(List<int> xs, List<int> ys, String where) {
        for (final y in ys) {
          for (final x in xs) {
            if (at(x, y) & 0xFF != 0) seams.add('$where ($x, $y): ${at(x, y).toRadixString(16)}');
          }
        }
      }

      // the top of the capsule and a point past it, and its round sides down to where the line starts
      clear(span(cell.left - 1, cell.right + 1), span(cell.top - 1, cell.top + 8), 'top');
      clear(span(cell.left - 1, cell.left + 4), span(cell.top, cell.top + 20), 'start side');
      clear(span(cell.right - 4, cell.right + 1), span(cell.top, cell.top + 20), 'end side');
      expect(seams, isEmpty);

      // the line's middle, 1 above the foot, is the accent
      final accent = SheenColors.light().accent.toARGB32();
      final foot = at((cell.center.dx * ratio).floor(), ((cell.top + 35) * ratio).floor());
      expect(foot & 0xFF, 0xFF);
      expect(foot >> 8, accent & 0xFFFFFF);
    });

    testWidgets('a picked day that is marked keeps both, as both rules draw on the same cell', (t) async {
      await t.pumpWidget(_calendar(picked: DateTime(2026, 12, 3), isMarked: (d) => d.day == 3));
      final c = SheenColors.light();
      expect(
        t.renderObject(_day(3)),
        paints
          ..rrect(color: c.text)
          ..path(color: c.accent),
      );
    });

    testWidgets('each day is a button with its date; the picked one selected, a day off not enabled', (t) async {
      final h = t.ensureSemantics();
      await t.pumpWidget(
        _calendar(picked: DateTime(2026, 12, 28), isDayOff: (d) => d.day == 30, dayLabel: (d) => 'December ${d.day}'),
      );
      expect(
        t.getSemantics(_day(28)),
        isSemantics(
          label: 'December 28',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasSelectedState: true,
          isSelected: true,
          hasTapAction: true,
        ),
      );
      expect(
        t.getSemantics(_day(27)),
        isSemantics(
          label: 'December 27',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasSelectedState: true,
          isSelected: false,
          hasTapAction: true,
        ),
      );
      expect(
        t.getSemantics(_day(30)),
        isSemantics(
          label: 'December 30',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
          hasSelectedState: true,
          isSelected: false,
        ),
      );
      h.dispose();
    });

    testWidgets('without a dayLabel a screen reader hears the day number', (t) async {
      final h = t.ensureSemantics();
      await t.pumpWidget(_calendar());
      expect(t.getSemantics(_day(12)).label, '12');
      h.dispose();
    });

    testWidgets('a tap reports the day', (t) async {
      final tapped = <DateTime>[];
      await t.pumpWidget(_calendar(onDay: tapped.add));
      await t.tap(_day(15));
      expect(tapped, [DateTime(2026, 12, 15)]);
    });
  });

  group('SheenDateRangeCalendar keeps its grid', () {
    testWidgets('heads 20 high and 6 above the days, rows 40 high and 4 apart, no space between columns', (t) async {
      await t.pumpWidget(
        host(
          SizedBox(
            width: 350,
            child: SheenDateRangeCalendar(
              month: _month,
              today: DateTime(2026, 12, 1),
              weekdayLabels: _labels,
              onDay: (_) {},
            ),
          ),
        ),
      );
      final box = t.getRect(find.byType(SheenDateRangeCalendar));
      final head = t.getRect(find.ancestor(of: find.text('Tu'), matching: find.byType(SizedBox)).first);
      expect(head.height, 20);
      expect(head.width, 50);
      final one = t.getRect(find.ancestor(of: find.text('1'), matching: find.byType(SizedBox)).first);
      expect(one.height, 40);
      expect(one.top - head.bottom, 6);
      expect(one.left, 50);
      final eight = t.getRect(find.ancestor(of: find.text('8'), matching: find.byType(SizedBox)).first);
      expect(eight.top - one.bottom, 4);
      expect(box.height, 20 + 6 + 5 * 40 + 4 * 4);
    });
  });
}
