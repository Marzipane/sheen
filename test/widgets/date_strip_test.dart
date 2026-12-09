import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _block = ValueKey('sheen-skeleton-block');
const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _weekdaysAr = ['الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];

/// Monday 26 October 2026 and the [count] days from it.
List<DateTime> _days([int count = 5]) => [for (var i = 0; i < count; i++) DateTime(2026, 10, 26 + i)];

final _full = DateTime(2026, 10, 29);

Widget _strip({
  int count = 5,
  DateTime? picked,
  ValueChanged<DateTime>? onDay,
  bool marks = true,
  double width = 340,
  TextDirection direction = TextDirection.ltr,
  double textScale = 1,
  Brightness brightness = Brightness.light,
  List<String> weekdays = _weekdays,
  bool scoped = false,
}) {
  final strip = SizedBox(
    width: width,
    child: SheenDateStrip(
      days: _days(count),
      picked: picked ?? DateTime(2026, 10, 27),
      isDayOff: (d) => d == _full,
      markOf: marks ? (d) => d == _full ? 'Full' : null : null,
      weekdayLabels: weekdays,
      onDay: onDay ?? (_) {},
    ),
  );
  return host(
    scoped ? SheenSkeletonScope(label: 'Loading', child: strip) : strip,
    direction: direction,
    textScale: textScale,
    brightness: brightness,
  );
}

Finder _day(int dayOfMonth, [int month = 10]) => find.byKey(ValueKey('sheen-date-strip-2026-$month-$dayOfMonth'));

ShapeDecoration _face(WidgetTester t, Finder day) => t.widget<DecoratedBox>(day).decoration as ShapeDecoration;

TextStyle _styleOf(WidgetTester t, String text) => t.widget<Text>(find.text(text)).style!;

/// How much of a day shows: the opacity around its face.
double _opacityOf(WidgetTester t, Finder day) => t
    .widget<Opacity>(
      find
          .ancestor(
            of: find.ancestor(of: day, matching: find.byType(SheenSkeletonBlock)),
            matching: find.byType(Opacity),
          )
          .first,
    )
    .opacity;

void main() {
  group('SheenDateStrip', () {
    testWidgets('five equal days across, 8 apart, each with 16-point corners on the tonal fill', (t) async {
      await t.pumpWidget(_strip());
      final c = SheenColors.light();
      final rects = [for (var d = 26; d <= 30; d++) t.getRect(_day(d))];
      for (final r in rects) {
        expect(r.width, moreOrLessEquals((340 - 4 * 8) / 5, epsilon: .01));
      }
      for (var i = 1; i < rects.length; i++) {
        expect(rects[i].left - rects[i - 1].right, moreOrLessEquals(8, epsilon: .01));
      }
      expect(rects.first.left, 0);
      expect(rects.last.right, moreOrLessEquals(340, epsilon: .01));
      final mon = _face(t, _day(26));
      expect(mon.color, c.fillTonalOnMuted);
      expect(mon.shape, RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)));
    });

    testWidgets('a day: weekday 12 semibold over its number 20 bold in tabular figures, 8 above and 7 below', (
      t,
    ) async {
      await t.pumpWidget(_strip(marks: false));
      final weekday = _styleOf(t, 'Mon');
      expect(weekday.fontSize, 12);
      expect(weekday.fontWeight, SheenWeight.semibold);
      expect(weekday.height, 1.5);
      final number = _styleOf(t, '26');
      expect(number.fontSize, 20);
      expect(number.fontWeight, SheenWeight.bold);
      expect(number.height, 1.2);
      expect(number.fontFeatures, contains(const FontFeature.tabularFigures()));
      final day = t.getRect(_day(26));
      expect(t.getRect(find.text('Mon')).top - day.top, 8);
      expect(day.bottom - t.getRect(find.text('26')).bottom, 7);
      // one line of 12 at 1.5, 1 between, one line of 20 at 1.2
      expect(day.height, moreOrLessEquals(8 + 18 + 1 + 24 + 7, epsilon: .01));
    });

    testWidgets('a mark sits under its number in 10.5 in the danger colour, and every day keeps its room', (t) async {
      await t.pumpWidget(_strip());
      final mark = _styleOf(t, 'Full');
      expect(mark.fontSize, 10.5);
      expect(mark.color, SheenColors.light().danger);
      expect(t.getRect(find.text('Full')).top - t.getRect(find.text('29')).bottom, 1);
      final heights = {for (var d = 26; d <= 30; d++) t.getRect(_day(d)).height};
      expect(heights, hasLength(1));
      // 8, a line of 12 at 1.5, 1, a line of 20 at 1.2, 1, a line of 10.5 at 1.5 (the test font rounds it up), 7
      expect(heights.single, moreOrLessEquals(8 + 18 + 1 + 24 + 1 + 15.75 + 7, epsilon: .5));
    });

    testWidgets('the picked day is inverted: the text colour under its lines in the background colour', (t) async {
      for (final brightness in Brightness.values) {
        await t.pumpWidget(_strip(brightness: brightness));
        final c = brightness == Brightness.light ? SheenColors.light() : SheenColors.dark();
        expect(_face(t, _day(27)).color, c.text);
        expect(_styleOf(t, 'Tue').color, c.background);
        expect(_styleOf(t, '27').color, c.background);
        expect(_styleOf(t, '26').color, c.text);
      }
    });

    testWidgets('a tap picks the day; a day off shows at 45 % and takes no tap', (t) async {
      final picks = <DateTime>[];
      await t.pumpWidget(_strip(onDay: picks.add));
      await t.tap(_day(28));
      await t.tap(_day(29));
      expect(picks, [DateTime(2026, 10, 28)]);
      expect(_opacityOf(t, _day(29)), .45);
      expect(_opacityOf(t, _day(28)), 1);
    });

    testWidgets('a screen reader hears each day as a button: weekday, number and mark, picked selected, off disabled', (
      t,
    ) async {
      final handle = t.ensureSemantics();
      await t.pumpWidget(_strip());
      expect(
        t.getSemantics(_day(29)),
        containsSemantics(
          label: 'Thu 29, Full',
          isButton: true,
          isEnabled: false,
          isSelected: false,
          hasTapAction: false,
        ),
      );
      expect(
        t.getSemantics(_day(27)),
        containsSemantics(label: 'Tue 27', isButton: true, isEnabled: true, isSelected: true, hasTapAction: true),
      );
      handle.dispose();
    });

    testWidgets('more than five days scroll sideways, and the row opens on the picked day', (t) async {
      await t.pumpWidget(_strip(count: 14, picked: DateTime(2026, 11, 3)));
      // 3 Nov is the ninth day: the row opens with it as the last of the five across
      final picked = t.getRect(_day(3, 11));
      expect(picked.right, moreOrLessEquals(340, epsilon: .01));
      expect(t.getRect(find.byType(SheenDateStrip)).width, 340);
      await t.drag(find.byType(SheenDateStrip), const Offset(-1000, 0));
      await t.pumpAndSettle();
      expect(t.getRect(_day(8, 11)).right, moreOrLessEquals(340, epsilon: .01));
    });

    testWidgets('in right-to-left text the first day is at the right and the row scrolls the other way', (t) async {
      await t.pumpWidget(_strip(direction: TextDirection.rtl, weekdays: _weekdaysAr, count: 14));
      final strip = t.getRect(find.byType(SheenDateStrip));
      expect(t.getRect(_day(26)).right, moreOrLessEquals(strip.right, epsilon: .01));
      expect(t.getRect(_day(27)).right, lessThan(t.getRect(_day(26)).left));
      await t.drag(find.byType(SheenDateStrip), const Offset(2000, 0));
      await t.pumpAndSettle();
      expect(t.getRect(_day(8, 11)).left, moreOrLessEquals(strip.left, epsilon: .01));
    });

    for (final direction in TextDirection.values) {
      testWidgets('at the largest text fewer days fit across and nothing overflows (${direction.name})', (t) async {
        final weekdays = direction == TextDirection.rtl ? _weekdaysAr : _weekdays;
        // a small phone's column, and a narrower one where a day takes the whole row (the test font sets every
        // glyph a square, so the longest Arabic weekday, 8 letters, needs 298 at this scale)
        for (final width in [300.0, 343.0]) {
          await t.pumpWidget(_strip(direction: direction, weekdays: weekdays, textScale: 3.1, width: width, count: 7));
          expect(t.takeException(), isNull);
          // the row opens on the picked day, Tuesday 27
          final rect = t.getRect(_day(27));
          expect(rect.width, greaterThan((width - 4 * 8) / 5));
          // every line of a day is inside it, unclipped
          for (final text in [weekdays[1], '27']) {
            final p = t.renderObject<RenderParagraph>(find.descendant(of: _day(27), matching: find.text(text)));
            expect(p.didExceedMaxLines, isFalse, reason: '$text at $width');
            expect(rect.contains(t.getRect(find.text(text)).center), isTrue);
          }
          expect(t.getRect(find.byType(SheenDateStrip)).height, rect.height);
        }
      });
    }

    testWidgets('inside a SheenSkeletonScope each day is a block of its size and corners, with no taps', (t) async {
      final picks = <DateTime>[];
      await t.pumpWidget(_strip(scoped: true, onDay: picks.add));
      final blocks = find.descendant(of: find.byType(SheenDateStrip), matching: find.byKey(_block));
      expect(blocks, findsNWidgets(5));
      for (var d = 26; d <= 30; d++) {
        final block = find.ancestor(of: _day(d), matching: find.byKey(_block));
        expect(t.getRect(block), t.getRect(_day(d)));
        final shape =
            (t.widget<DecoratedBox>(find.descendant(of: block, matching: find.byType(DecoratedBox)).first).decoration
                as ShapeDecoration);
        expect(shape.shape, RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)));
        expect(shape.color, SheenColors.light().track);
      }
      // the day off is a block like the others, undimmed
      expect(_opacityOf(t, _day(29)), 1);
      await t.tap(_day(28), warnIfMissed: false);
      expect(picks, isEmpty);
    });
  });
}
