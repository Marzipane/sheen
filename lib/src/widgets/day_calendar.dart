import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

import 'month_grid.dart';

/// The space between the columns and between the rows of a [SheenDayCalendar], as sheen's web calendar has it.
const double _gap = SheenSpace.xs;

/// The size of a [SheenDayCalendar]'s weekday heads, and their line height as a multiple of it (the line height
/// sheen's web pages set).
const double _headSize = 11, _headLineHeight = 1.5;

/// The space under the weekday heads, before the grid's own gap.
const double _headBelow = SheenSpace.xs;

/// The height of a day, and the corner radius of its capsule: half of it.
const double _dayHeight = 36, _dayRadius = _dayHeight / 2;

/// A marked day's line, drawn as CSS draws `box-shadow: inset 0 -3px 0 -1px`: the day's capsule less a copy of it
/// grown by 1 ([_markSpread] is the shadow's spread) and lifted by 3 ([_markOffset]), which leaves a line 2 thick
/// along the capsule's foot that thins up its round ends.
const double _markOffset = -3, _markSpread = -1;

/// One month to pick one day from: the [picked] day an inverted capsule, days off ([isDayOff]) in the tertiary text
/// colour and inert, marked days ([isMarked]) with an accent line along their foot. No month arrows: show the months
/// one under another, or move [month] yourself.
///
/// Seven columns 4 apart under weekday heads in 11-point semibold in [SheenColors.textTertiary]; each day 36 high
/// with 18-point corners, its figure in 13-point tabular figures in the text colour. The picked day fills its cell
/// with [SheenColors.text] and sets its figure in [SheenColors.background], bold. A marked day draws a 2-point line in
/// [SheenColors.accent] that follows the foot of its capsule. In right-to-left text the week starts at the right.
///
/// A screen reader hears each day as a button with [dayLabel] (the day number when null), the picked one selected and
/// a day off not enabled; say what a mark means in [dayLabel].
///
/// ```dart
/// SheenDayCalendar(
///   month: DateTime(2026, 10),
///   picked: day,
///   isDayOff: (d) => d.weekday == DateTime.friday,
///   isMarked: (d) => busy.contains(d),
///   weekdayLabels: const ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
///   onDay: (d) => setState(() => day = d),
/// )
/// ```
///
/// {@category Selection}
class SheenDayCalendar extends StatelessWidget {
  /// One month around [month], with [picked] marked.
  const SheenDayCalendar({
    super.key,
    required this.month,
    required this.weekdayLabels,
    required this.onDay,
    this.picked,
    this.isDayOff,
    this.isMarked,
    this.dayLabel,
    this.firstDayOfWeek = DateTime.monday,
  }) : assert(weekdayLabels.length == 7),
       assert(firstDayOfWeek >= DateTime.monday && firstDayOfWeek <= DateTime.sunday);

  /// Any day of the month to show.
  final DateTime month;

  /// The picked day, drawn as an inverted capsule; none when null.
  final DateTime? picked;

  /// Whether a day is off: drawn in the tertiary text colour, and it takes no tap. Every day is on when null.
  final bool Function(DateTime day)? isDayOff;

  /// Whether a day carries a mark, such as a day with something booked: an accent line along its foot. None when
  /// null.
  final bool Function(DateTime day)? isMarked;

  /// Seven narrow weekday names, **Monday first** whatever [firstDayOfWeek] is (the calendar rotates them).
  final List<String> weekdayLabels;

  /// Called with the tapped day.
  final ValueChanged<DateTime> onDay;

  /// The full spoken date for screen readers; defaults to the day number.
  final String Function(DateTime day)? dayLabel;

  /// The weekday the rows start on: `DateTime.monday` (the default) to `DateTime.sunday`, as on
  /// [SheenDateRangeCalendar]. `MaterialLocalizations.firstDayOfWeekIndex` or `intl` can tell you the locale's.
  final int firstDayOfWeek;

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    final on = picked == null ? null : DateTime(picked!.year, picked!.month, picked!.day);
    final headStyle = t.type
        .sized(t.type.caption, _headSize)
        .copyWith(fontWeight: SheenWeight.semibold, color: t.colors.textTertiary, height: _headLineHeight);
    final dayStyle = t.type.footnote.copyWith(color: t.colors.text, fontFeatures: const [FontFeature.tabularFigures()]);

    Widget cell(DateTime day) {
      final isOn = day == on;
      final off = isDayOff?.call(day) ?? false;
      final marked = isMarked?.call(day) ?? false;
      void pick() {
        HapticFeedback.selectionClick();
        onDay(day);
      }

      return Semantics(
        container: true,
        button: true,
        enabled: !off,
        selected: isOn,
        label: dayLabel?.call(day) ?? '${day.day}',
        onTap: off ? null : pick,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: off ? null : pick,
          child: SizedBox(
            key: ValueKey('sheen-day-calendar-${day.day}'),
            height: _dayHeight,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: isOn ? t.colors.text : null,
                borderRadius: BorderRadius.circular(_dayRadius),
              ),
              child: CustomPaint(
                painter: marked ? _MarkPainter(t.colors.accent) : null,
                // at a large text size a figure shrinks to fit its cell rather than break across lines or overflow it
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${day.day}',
                      maxLines: 1,
                      softWrap: false,
                      style: isOn
                          ? dayStyle.copyWith(color: t.colors.background, fontWeight: SheenWeight.bold)
                          : off
                          ? dayStyle.copyWith(color: t.colors.textTertiary)
                          : dayStyle,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    final grid = SheenMonthGrid(
      month: month,
      firstDayOfWeek: firstDayOfWeek,
      weekdayLabels: weekdayLabels,
      head: (label) => SheenSkeletonBlock(
        fit: SheenSkeletonFit.width,
        child: Text(label, textAlign: TextAlign.center, style: headStyle),
      ),
      // the heads' own 4 under them, then the grid's gap
      headGap: _headBelow + _gap,
      rowGap: _gap,
      columnGap: _gap,
      blank: const SizedBox(height: _dayHeight),
      day: cell,
    );
    // inside a SheenSkeletonScope the weekday heads are blocks as wide as their columns and the days stay drawn; the
    // month then takes no taps and says nothing
    final skeleton = SheenSkeletonScope.pulseOf(context) != null;
    return skeleton ? ExcludeSemantics(child: IgnorePointer(child: grid)) : grid;
  }
}

/// Paints a marked day's line: the day's capsule less its copy grown by 1 and lifted by 3.
class _MarkPainter extends CustomPainter {
  const _MarkPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final box = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(_dayRadius));
    final hole = RRect.fromRectAndRadius(
      (Offset.zero & size).inflate(-_markSpread).shift(const Offset(0, _markOffset)),
      const Radius.circular(_dayRadius - _markSpread),
    );
    // the difference itself, one outline along the foot: the hole covers the capsule's top and sides, so nothing is
    // drawn there, not even the soft edge a clip leaves around a shape it cuts
    canvas.drawPath(
      Path.combine(PathOperation.difference, Path()..addRRect(box), Path()..addRRect(hole)),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.color != color;
}
