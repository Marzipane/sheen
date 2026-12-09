import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

/// How many days a [SheenDateStrip] shows across its width at once; more days scroll sideways.
const int _perView = 5;

/// The space between two days.
const double _gap = SheenSpace.s;

/// A day's corner radius.
const double _radius = 16;

/// The room above a day's weekday and below its last line.
const double _padTop = SheenSpace.s, _padBottom = 7;

/// The space between a day's lines.
const double _lineGap = 1;

/// The size of a day's weekday, of its number and of its mark.
const double _weekdaySize = 12, _numberSize = 20, _markSize = 10.5;

/// The line height of a day's weekday and mark, as a multiple of their size. The number keeps [SheenType.price]'s.
const double _line = 1.5;

/// How much of a day off shows.
const double _offOpacity = .45;

/// A row of days to pick one from, such as the next days a booking can start: five equal days across, 8 apart, each a
/// tile with 16-point corners on the tonal fill ([SheenColors.fillTonalOnMuted]) holding its weekday in 12-point
/// semibold over its number in 20-point bold tabular figures, and an optional short mark under them ([markOf]) in
/// 10.5 points in [SheenColors.danger], such as "Full".
///
/// The [picked] day is inverted: a [SheenColors.text] fill under its lines in [SheenColors.background]. A day off
/// ([isDayOff]) shows at 45 % and takes no tap. With more than five days the row scrolls sideways, opening on the
/// picked day; in right-to-left text it starts at the right. At large text sizes fewer days fit across, so each keeps
/// its words on one line.
///
/// A screen reader hears each day as a button with [dayLabel] (its weekday, number and mark when null), the picked
/// one selected and a day off not enabled.
///
/// Inside a [SheenSkeletonScope] each day is a block of its size and corners, and the row takes no taps and says
/// nothing.
///
/// ```dart
/// SheenDateStrip(
///   days: [for (var i = 0; i < 14; i++) DateTime(2026, 10, 26 + i)],
///   picked: day,
///   isDayOff: (d) => full.contains(d),
///   markOf: (d) => full.contains(d) ? 'Full' : null,
///   weekdayLabels: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
///   onDay: (d) => setState(() => day = d),
/// )
/// ```
///
/// {@category Selection}
class SheenDateStrip extends StatefulWidget {
  /// A strip of [days], with [picked] inverted.
  const SheenDateStrip({
    super.key,
    required this.days,
    required this.weekdayLabels,
    required this.onDay,
    this.picked,
    this.isDayOff,
    this.markOf,
    this.dayLabel,
  }) : assert(weekdayLabels.length == 7);

  /// The days, in the order to show them.
  final List<DateTime> days;

  /// The picked day, inverted; none when null.
  final DateTime? picked;

  /// Whether a day is off: shown at 45 % and it takes no tap. Every day is on when null.
  final bool Function(DateTime day)? isDayOff;

  /// A short mark under a day's number, such as "Full", or null for none. When any day has a mark, every day keeps
  /// the room for one, so the days stay one height.
  final String? Function(DateTime day)? markOf;

  /// Seven short weekday names, **Monday first**.
  final List<String> weekdayLabels;

  /// Called with the tapped day.
  final ValueChanged<DateTime> onDay;

  /// The full spoken date for screen readers; the weekday, the number and the mark when null.
  final String Function(DateTime day)? dayLabel;

  @override
  State<SheenDateStrip> createState() => _SheenDateStripState();
}

class _SheenDateStripState extends State<SheenDateStrip> {
  // made at the first layout, when the days' width is known, so the row opens on the picked day
  ScrollController? _scroll;

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  static bool _same(DateTime a, DateTime? b) => b != null && a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    final w = widget;
    final scaler = MediaQuery.textScalerOf(context);
    final weekdayStyle = t.type
        .sized(t.type.caption, _weekdaySize)
        .copyWith(fontWeight: SheenWeight.semibold, height: _line);
    final numberStyle = t.type.sized(t.type.price, _numberSize);
    final markStyle = t.type
        .sized(t.type.caption, _markSize)
        .copyWith(fontWeight: SheenWeight.semibold, height: _line, color: t.colors.danger);
    final marks = [for (final d in w.days) w.markOf?.call(d)];
    final marked = marks.any((m) => m != null);
    final direction = Directionality.of(context);

    // the height of one line of [style], and the width of the widest of [texts] in it, at the text scale
    double lineOf(TextStyle style) {
      final p = TextPainter(
        text: TextSpan(text: ' ', style: style),
        textScaler: scaler,
        textDirection: direction,
      )..layout();
      final h = p.height;
      p.dispose();
      return h;
    }

    double widest(Iterable<String> texts, TextStyle style) {
      var most = 0.0;
      for (final s in texts) {
        final p = TextPainter(
          text: TextSpan(text: s, style: style),
          textScaler: scaler,
          textDirection: direction,
          maxLines: 1,
        )..layout();
        most = math.max(most, p.width);
        p.dispose();
      }
      return most;
    }

    final height =
        _padTop +
        lineOf(weekdayStyle) +
        _lineGap +
        lineOf(numberStyle) +
        (marked ? _lineGap + lineOf(markStyle) : 0) +
        _padBottom;
    final needed = [
      widest(w.weekdayLabels, weekdayStyle),
      widest(w.days.map((d) => '${d.day}'), numberStyle),
      widest(marks.whereType<String>(), markStyle),
    ].reduce(math.max);
    final skeleton = SheenSkeletonScope.pulseOf(context) != null;

    final strip = LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        // five across; fewer when the largest words don't fit a fifth of the row, at large text sizes
        final across = ((width + _gap) / (needed + _gap)).floor().clamp(1, _perView);
        final tile = (width - _gap * (across - 1)) / across;
        final picked = w.days.indexWhere((d) => _same(d, w.picked));
        _scroll ??= ScrollController(initialScrollOffset: picked >= across ? (picked - across + 1) * (tile + _gap) : 0);

        Widget day(int i) {
          final d = w.days[i];
          final on = _same(d, w.picked);
          final off = w.isDayOff?.call(d) ?? false;
          final mark = marks[i];
          final fg = on ? t.colors.background : t.colors.text;
          final weekday = w.weekdayLabels[d.weekday - 1];
          final spoken = w.dayLabel?.call(d) ?? ['$weekday ${d.day}', ?mark].join(', ');
          Widget line(String text, TextStyle style) =>
              Text(text, maxLines: 1, softWrap: false, overflow: TextOverflow.ellipsis, style: style);
          final face = SheenSkeletonBlock(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(_radius)),
            child: DecoratedBox(
              key: ValueKey('sheen-date-strip-${d.year}-${d.month}-${d.day}'),
              decoration: ShapeDecoration(
                color: on ? t.colors.text : t.colors.fillTonalOnMuted,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(_radius)),
              ),
              child: Padding(
                padding: const EdgeInsets.only(top: _padTop, bottom: _padBottom),
                child: Column(
                  children: [
                    line(weekday, weekdayStyle.copyWith(color: fg)),
                    const SizedBox(height: _lineGap),
                    line('${d.day}', numberStyle.copyWith(color: fg)),
                    if (mark != null) ...[const SizedBox(height: _lineGap), line(mark, markStyle)],
                  ],
                ),
              ),
            ),
          );
          return SheenPressable(
            onTap: off
                ? null
                : () {
                    HapticFeedback.selectionClick();
                    w.onDay(d);
                  },
            selected: on,
            minSize: 0,
            semanticLabel: spoken,
            child: ExcludeSemantics(
              child: Opacity(
                opacity: off && !skeleton ? _offOpacity : 1,
                child: SizedBox(width: tile, height: height, child: face),
              ),
            ),
          );
        }

        return SizedBox(
          height: height,
          child: ListView.separated(
            controller: _scroll,
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.zero,
            itemCount: w.days.length,
            separatorBuilder: (_, _) => const SizedBox(width: _gap),
            itemBuilder: (_, i) => day(i),
          ),
        );
      },
    );
    // inside a SheenSkeletonScope every day is a block of its size and the row takes no taps and says nothing
    return skeleton ? ExcludeSemantics(child: IgnorePointer(child: strip)) : strip;
  }
}
