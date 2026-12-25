import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

import 'beside_or_under.dart' show textWidths;

/// The corner radius of a [SheenStatRow] tile.
const double _statRadius = 18;

/// The size of a [SheenStat.value].
const double _statValueSize = 20;

/// The space between a [SheenStat]'s value and its label.
const double _statLineGap = 2;

/// The narrowest a [SheenStatRow] tile gets at the largest text sizes, where the tiles wrap.
const double _statMinWidth = 140;

/// One figure of a [SheenStatRow]: a [value] over its [label].
///
/// {@category Content}
@immutable
class SheenStat {
  /// The figure [value], named [label].
  const SheenStat({required this.value, required this.label});

  /// The figure, such as "12" or "4.9".
  final String value;

  /// What the figure counts, such as "Done".
  final String label;
}

/// Figures side by side on tiles of equal width, such as the totals at the top of a summary.
///
/// Each tile is [SheenColors.surface] ([SheenColors.surfaceMuted] inside a sheet, [SheenNested]) with 18-point
/// corners and [SheenSpace.m] inside, its value in 20-point bold tabular figures over its label in [SheenType.caption]
/// and the secondary text colour, 2 apart. The tiles sit [SheenSpace.s] apart, and the tiles of a line take the
/// height of the tallest.
///
/// A figure keeps its numbers and words whole: where a tile would be narrower than the longest word of its value, such
/// as the "12,756.94" of an amount, fewer tiles go to a line. At the largest text sizes ([SheenType.isLargeText]) a
/// tile is also 140 points or wider, and as wide as its label's longest word. The tiles keep one width, and the last
/// line starts at the start edge. A screen reader hears each tile as its value and label, such as "12 Done".
///
/// ```dart
/// const SheenStatRow(
///   stats: [
///     SheenStat(value: '12', label: 'Done'),
///     SheenStat(value: '3', label: 'Left'),
///     SheenStat(value: '4.9', label: 'Rating'),
///   ],
/// )
/// ```
///
/// {@category Content}
class SheenStatRow extends StatelessWidget {
  /// A row of [stats].
  const SheenStatRow({super.key, required this.stats});

  /// The figures, one tile each, from the start edge.
  final List<SheenStat> stats;

  @override
  Widget build(BuildContext context) {
    if (stats.isEmpty) return const SizedBox.shrink();
    final t = context.sheen;
    double longest(Iterable<double> words) => words.reduce(math.max) + SheenSpace.m * 2;
    final figure = longest(stats.map((s) => textWidths(context, s.value, _valueStyle(t)).longestWord));
    final least = SheenType.isLargeText(MediaQuery.textScalerOf(context))
        ? math.max(
            math.max(_statMinWidth, figure),
            longest(stats.map((s) => textWidths(context, s.label, _labelStyle(t)).longestWord)),
          )
        : figure;
    // as many tiles to a line as fit at their narrowest
    return LayoutBuilder(
      builder: (context, box) {
        final fit = box.maxWidth.isFinite
            ? ((box.maxWidth + SheenSpace.s) / (least + SheenSpace.s)).floor()
            : stats.length;
        return _lines(context, fit.clamp(1, stats.length));
      },
    );
  }

  TextStyle _valueStyle(SheenThemeData t) => t.type.sized(t.type.price, _statValueSize).copyWith(color: t.colors.text);

  TextStyle _labelStyle(SheenThemeData t) => t.type.caption.copyWith(color: t.colors.textSecondary);

  /// The tiles in lines of [across] equal cells.
  Widget _lines(BuildContext context, int across) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var first = 0; first < stats.length; first += across) ...[
        if (first > 0) const SizedBox(height: SheenSpace.s),
        // the tiles of a line share the height of the tallest
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = first; i < first + across; i++) ...[
                if (i > first) const SizedBox(width: SheenSpace.s),
                Expanded(child: i < stats.length ? _tile(context, stats[i]) : const SizedBox.shrink()),
              ],
            ],
          ),
        ),
      ],
    ],
  );

  Widget _tile(BuildContext context, SheenStat stat) {
    final t = context.sheen;
    // inside a SheenSkeletonScope the value is a block as wide as the tile, its label stays, and the tile says nothing
    return ExcludeSemantics(
      excluding: SheenSkeletonScope.pulseOf(context) != null,
      child: Semantics(
        container: true,
        label: [stat.value, stat.label].join(' '),
        excludeSemantics: true,
        child: DecoratedBox(
          key: const ValueKey('sheen-stat-tile'),
          decoration: BoxDecoration(
            color: SheenNested.of(context) ? t.colors.surfaceMuted : t.colors.surface,
            borderRadius: BorderRadius.circular(_statRadius),
          ),
          child: Padding(
            padding: const EdgeInsets.all(SheenSpace.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                SheenSkeletonBlock(
                  fit: SheenSkeletonFit.width,
                  child: Text(stat.value, style: _valueStyle(t)),
                ),
                const SizedBox(height: _statLineGap),
                Text(stat.label, style: _labelStyle(t)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
