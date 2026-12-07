import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

/// One month as a grid of weeks under a row of weekday heads, the grid a [SheenDateRangeCalendar] and a
/// [SheenDayCalendar] share: [month]'s days in seven columns from [firstDayOfWeek], each drawn by [day], the cells
/// before the first and after the last day by [blank]. Right to left the columns mirror.
///
/// sheen's own part: the package does not export it.
///
/// {@category Selection}
class SheenMonthGrid extends StatelessWidget {
  /// The grid of [month].
  const SheenMonthGrid({
    super.key,
    required this.month,
    required this.firstDayOfWeek,
    required this.weekdayLabels,
    required this.head,
    required this.headGap,
    required this.rowGap,
    required this.day,
    required this.blank,
    this.columnGap = 0,
  }) : assert(weekdayLabels.length == 7),
       assert(firstDayOfWeek >= DateTime.monday && firstDayOfWeek <= DateTime.sunday);

  /// Any day of the month to show.
  final DateTime month;

  /// The weekday the rows start on, `DateTime.monday` to `DateTime.sunday`.
  final int firstDayOfWeek;

  /// Seven weekday names, Monday first whatever [firstDayOfWeek] is (the grid rotates them).
  final List<String> weekdayLabels;

  /// Draws one weekday head from its name.
  final Widget Function(String label) head;

  /// The space between the heads and the first row of days.
  final double headGap;

  /// The space between two rows of days.
  final double rowGap;

  /// The space between two columns.
  final double columnGap;

  /// Draws the cell of [day]; it fills its column's width.
  final Widget Function(DateTime day) day;

  /// The cell before the first day and after the last one, as tall as a day's.
  final Widget blank;

  /// The number of days in [month].
  static int daysIn(DateTime month) => DateTime(month.year, month.month + 1, 0).day;

  /// Seven cells as a row, [columnGap] apart.
  Widget _row(List<Widget> cells) => Row(
    children: [
      for (var c = 0; c < cells.length; c++) ...[
        if (c > 0 && columnGap > 0) SizedBox(width: columnGap),
        Expanded(child: cells[c]),
      ],
    ],
  );

  @override
  Widget build(BuildContext context) {
    final first = DateTime(month.year, month.month);
    final days = daysIn(month);
    final lead = (first.weekday - firstDayOfWeek + 7) % 7;
    final rows = ((lead + days) / 7).ceil();
    Widget cell(int index) {
      final n = index - lead + 1;
      return n < 1 || n > days ? blank : day(DateTime(month.year, month.month, n));
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _row([for (var i = 0; i < 7; i++) head(weekdayLabels[(firstDayOfWeek - 1 + i) % 7])]),
        SizedBox(height: headGap),
        for (var r = 0; r < rows; r++) ...[
          if (r > 0) SizedBox(height: rowGap),
          _row([for (var c = 0; c < 7; c++) cell(r * 7 + c)]),
        ],
      ],
    );
  }
}
