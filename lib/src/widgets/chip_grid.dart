import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// The cells of a [SheenChipLayout.grid]: [most] across at most, fewer when the widest child would not fit a cell, and
/// never fewer than one; cells [across] apart side by side and rows [down] apart, from the start edge.
///
/// A render object rather than a LayoutBuilder, so the grid still answers its intrinsic sizes to a parent that asks.
///
/// sheen's own part: the package does not export it.
///
/// {@category Selection}
class ChipGrid extends MultiChildRenderObjectWidget {
  /// Lays out [children] in equal cells.
  const ChipGrid({super.key, required this.most, required this.across, required this.down, super.children});

  /// The most cells side by side.
  final int most;

  /// The space between two cells side by side.
  final double across;

  /// The space between two rows.
  final double down;

  @override
  RenderBox createRenderObject(BuildContext context) =>
      _RenderChipGrid(most: most, across: across, down: down, textDirection: Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) => (renderObject as _RenderChipGrid)
    ..most = most
    ..across = across
    ..down = down
    ..textDirection = Directionality.of(context);
}

/// Where a [_RenderChipGrid] keeps a cell's offset.
class _ChipGridParentData extends ContainerBoxParentData<RenderBox> {}

/// The render object of [ChipGrid].
class _RenderChipGrid extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ChipGridParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ChipGridParentData> {
  /// A grid of at most [most] cells across.
  _RenderChipGrid({
    required int most,
    required double across,
    required double down,
    required TextDirection textDirection,
  }) : _most = most,
       _across = across,
       _down = down,
       _textDirection = textDirection;

  int _most;
  double _across, _down;
  TextDirection _textDirection;

  set most(int v) {
    if (v == _most) return;
    _most = v;
    markNeedsLayout();
  }

  set across(double v) {
    if (v == _across) return;
    _across = v;
    markNeedsLayout();
  }

  set down(double v) {
    if (v == _down) return;
    _down = v;
    markNeedsLayout();
  }

  set textDirection(TextDirection v) {
    if (v == _textDirection) return;
    _textDirection = v;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ChipGridParentData) child.parentData = _ChipGridParentData();
  }

  List<RenderBox> get _cells => getChildrenAsList();

  /// The widest a child would be, its label in full.
  double get _widest => _cells.fold(0.0, (w, c) => math.max(w, c.getMaxIntrinsicWidth(double.infinity)));

  /// The cells across a [width]: as many as hold the widest child, at most [_most], at least one.
  int _columns(double width) {
    if (!width.isFinite) return _most;
    final fit = ((width + _across) / (_widest + _across)).floor();
    return fit.clamp(1, _most);
  }

  double _cellWidth(double width, int columns) => math.max(0, (width - _across * (columns - 1)) / columns);

  /// The rows' heights, each its tallest cell's, for cells [cellWidth] wide.
  List<double> _rowHeights(int columns, double Function(RenderBox) height) {
    final cells = _cells;
    return [
      for (var first = 0; first < cells.length; first += columns)
        cells.skip(first).take(columns).fold(0.0, (h, c) => math.max(h, height(c))),
    ];
  }

  double _height(double width) {
    final columns = _columns(width);
    final cell = _cellWidth(width, columns);
    final rows = _rowHeights(columns, (c) => c.getMinIntrinsicHeight(cell));
    return rows.fold(0.0, (h, r) => h + r) + _down * math.max(0, rows.length - 1);
  }

  @override
  double computeMinIntrinsicWidth(double height) => _cells.isEmpty ? 0 : _widest;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _cells.isEmpty ? 0 : _widest * math.min(_most, _cells.length) + _across * (math.min(_most, _cells.length) - 1);

  @override
  double computeMinIntrinsicHeight(double width) => _height(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _height(width);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final width = constraints.maxWidth.isFinite ? constraints.maxWidth : computeMaxIntrinsicWidth(double.infinity);
    final columns = _columns(width);
    final cell = BoxConstraints.tightFor(width: _cellWidth(width, columns));
    final rows = _rowHeights(columns, (c) => c.getDryLayout(cell).height);
    return constraints.constrain(Size(width, rows.fold(0.0, (h, r) => h + r) + _down * math.max(0, rows.length - 1)));
  }

  @override
  void performLayout() {
    final width = constraints.maxWidth.isFinite ? constraints.maxWidth : computeMaxIntrinsicWidth(double.infinity);
    final columns = _columns(width);
    final cellWidth = _cellWidth(width, columns);
    final cells = _cells;
    var top = 0.0;
    for (var first = 0; first < cells.length; first += columns) {
      final row = cells.skip(first).take(columns).toList();
      var tallest = 0.0;
      for (final c in row) {
        c.layout(BoxConstraints.tightFor(width: cellWidth), parentUsesSize: true);
        tallest = math.max(tallest, c.size.height);
      }
      for (var i = 0; i < row.length; i++) {
        final start = i * (cellWidth + _across);
        final left = _textDirection == TextDirection.ltr ? start : width - start - cellWidth;
        // a cell's child sits in the middle of its row, as a Row's children do
        (row[i].parentData! as _ChipGridParentData).offset = Offset(left, top + (tallest - row[i].size.height) / 2);
      }
      top += tallest + (first + columns < cells.length ? _down : 0);
    }
    size = constraints.constrain(Size(width, top));
  }

  /// The first cell's baseline, as a [Row] of the cells would give it, so the grid lines up in a row aligned by baseline.
  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToFirstActualBaseline(baseline);

  @override
  void paint(PaintingContext context, Offset offset) => defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
