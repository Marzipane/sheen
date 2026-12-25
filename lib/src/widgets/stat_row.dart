import 'dart:math' as math;

import 'package:flutter/rendering.dart';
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
/// line starts at the start edge. The row needs a bounded width, and it answers intrinsic sizes, so it can sit in an
/// [IntrinsicHeight] or in a table whose columns are as wide as their content. A screen reader hears each tile as its
/// value and label, such as "12 Done".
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
    return _Tiles(
      least: least,
      textDirection: Directionality.of(context),
      children: [for (final stat in stats) _tile(context, stat)],
    );
  }

  TextStyle _valueStyle(SheenThemeData t) => t.type.sized(t.type.price, _statValueSize).copyWith(color: t.colors.text);

  TextStyle _labelStyle(SheenThemeData t) => t.type.caption.copyWith(color: t.colors.textSecondary);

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

/// Tiles of one width in lines, [SheenSpace.s] apart: as many to a line as fit at [least] points wide, each line as
/// high as its tallest tile.
///
/// A [LayoutBuilder] can't answer intrinsic sizes, so an [IntrinsicHeight] around one fails; this answers them.
class _Tiles extends MultiChildRenderObjectWidget {
  const _Tiles({required this.least, required this.textDirection, required super.children});

  /// The narrowest a tile gets, unless the row itself is narrower.
  final double least;

  /// The side the first tile of a line sits at.
  final TextDirection textDirection;

  @override
  _RenderTiles createRenderObject(BuildContext context) => _RenderTiles(least, textDirection);

  @override
  void updateRenderObject(BuildContext context, _RenderTiles renderObject) => renderObject
    ..least = least
    ..textDirection = textDirection;
}

class _TileParentData extends ContainerBoxParentData<RenderBox> {}

/// How a [_RenderTiles] fills a width: how many tiles go to a line, how wide each is, and each line's height.
typedef _TileLines = ({int across, double width, List<double> heights});

/// Lays out [_Tiles].
class _RenderTiles extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _TileParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _TileParentData> {
  _RenderTiles(this._least, this._textDirection);

  double _least;
  set least(double value) {
    if (value == _least) return;
    _least = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _TileParentData) child.parentData = _TileParentData();
  }

  /// The lines at [width]. A tile's height comes from its intrinsic height, so nothing is laid out here.
  _TileLines _linesAt(double width) {
    final across = ((width + SheenSpace.s) / (_least + SheenSpace.s)).floor().clamp(1, childCount);
    final tile = math.max(0.0, (width - SheenSpace.s * (across - 1)) / across);
    final heights = <double>[];
    for (final (i, child) in getChildrenAsList().indexed) {
      final height = child.getMaxIntrinsicHeight(tile);
      i % across == 0 ? heights.add(height) : heights.last = math.max(heights.last, height);
    }
    return (across: across, width: tile, heights: heights);
  }

  double _heightOf(_TileLines lines) => lines.heights.reduce((a, b) => a + SheenSpace.s + b);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    assert(constraints.hasBoundedWidth, 'SheenStatRow needs a bounded width');
    return constraints.constrain(Size(constraints.maxWidth, _heightOf(_linesAt(constraints.maxWidth))));
  }

  @override
  void performLayout() {
    assert(constraints.hasBoundedWidth, 'SheenStatRow needs a bounded width');
    final width = constraints.maxWidth;
    final lines = _linesAt(width);
    var top = 0.0;
    for (final (i, child) in getChildrenAsList().indexed) {
      final line = i ~/ lines.across, place = i % lines.across;
      if (place == 0 && line > 0) top += lines.heights[line - 1] + SheenSpace.s;
      child.layout(BoxConstraints.tightFor(width: lines.width, height: lines.heights[line]));
      final from = (lines.width + SheenSpace.s) * place;
      final left = _textDirection == TextDirection.rtl ? width - from - lines.width : from;
      (child.parentData! as _TileParentData).offset = Offset(left, top);
    }
    size = constraints.constrain(Size(width, _heightOf(lines)));
  }

  /// One tile to a line, none narrower than its longest word.
  @override
  double computeMinIntrinsicWidth(double height) =>
      getChildrenAsList().map((tile) => tile.getMinIntrinsicWidth(double.infinity)).reduce(math.max);

  /// Every tile on one line, as wide as the one with the longest text.
  @override
  double computeMaxIntrinsicWidth(double height) {
    final widest = getChildrenAsList().map((tile) => tile.getMaxIntrinsicWidth(double.infinity)).reduce(math.max);
    return math.max(widest, _least) * childCount + SheenSpace.s * (childCount - 1);
  }

  double _heightAt(double width) => _heightOf(_linesAt(width.isFinite ? width : getMaxIntrinsicWidth(double.infinity)));

  @override
  double computeMinIntrinsicHeight(double width) => _heightAt(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _heightAt(width);

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToHighestActualBaseline(baseline);

  @override
  double? computeDryBaseline(BoxConstraints constraints, TextBaseline baseline) {
    final lines = _linesAt(constraints.maxWidth);
    final tile = BoxConstraints.tightFor(width: lines.width, height: lines.heights.first);
    return getChildrenAsList()
        .take(lines.across)
        .map((child) => child.getDryBaseline(tile, baseline))
        .nonNulls
        .fold<double?>(null, (highest, y) => highest == null ? y : math.min(highest, y));
  }

  @override
  void paint(PaintingContext context, Offset offset) => defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
