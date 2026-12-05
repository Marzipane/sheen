import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../foundation/space.dart';

/// Buttons side by side across the width they are given, [SheenSpace.s] apart, as the actions under a card.
///
/// Each button is as wide as its label, and the row shares the width left over equally among them: one button spans
/// the row, and two share it by their labels. A button that does not fit beside the others moves to a line of its
/// own, [SheenSpace.s] below, and spans that line. The buttons of a line take its height. The first button sits at the
/// start, on the right in right-to-left text.
///
/// Give it buttons with `expand: true`, so each fills its share, and a primary button the height of the others
/// ([SheenControlSize.button]).
///
/// ```dart
/// SheenButtonRow(children: [
///   SheenPrimaryButton(label: 'Track', expand: true, height: SheenControlSize.button, onPressed: track),
///   SheenSecondaryButton(label: 'Your team', expand: true, onPressed: openTeam),
/// ])
/// ```
///
/// {@category Buttons}
class SheenButtonRow extends MultiChildRenderObjectWidget {
  /// A row of [children].
  const SheenButtonRow({super.key, required super.children});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderButtonRow(textDirection: Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderButtonRow).textDirection = Directionality.of(context);
  }
}

class _ButtonSlot extends ContainerBoxParentData<RenderBox> {}

/// A child of a line and the width it gets.
typedef _Placed = ({RenderBox child, double width});

class _RenderButtonRow extends RenderBox
    with ContainerRenderObjectMixin<RenderBox, _ButtonSlot>, RenderBoxContainerDefaultsMixin<RenderBox, _ButtonSlot> {
  _RenderButtonRow({required TextDirection textDirection}) : _textDirection = textDirection;

  static const double _gap = SheenSpace.s;

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ButtonSlot) child.parentData = _ButtonSlot();
  }

  Iterable<RenderBox> get _children sync* {
    for (var child = firstChild; child != null; child = childAfter(child)) {
      yield child;
    }
  }

  double get _naturalWidth {
    final widths = [for (final child in _children) child.getMaxIntrinsicWidth(double.infinity)];
    return widths.fold(0.0, (sum, w) => sum + w) + _gap * math.max(0, widths.length - 1);
  }

  /// The children in lines that fit [width], each with its label's width plus an equal share of what its line
  /// leaves over.
  List<List<_Placed>> _lines(double width) {
    final lines = <List<_Placed>>[];
    var line = <_Placed>[];
    var used = 0.0;
    void close() {
      if (line.isEmpty) return;
      final share = (width - used - _gap * (line.length - 1)) / line.length;
      lines.add([for (final p in line) (child: p.child, width: p.width + share)]);
      line = [];
      used = 0;
    }

    for (final child in _children) {
      final w = math.min(child.getMaxIntrinsicWidth(double.infinity), width);
      if (line.isNotEmpty && used + _gap * line.length + w > width + precisionErrorTolerance) close();
      line.add((child: child, width: w));
      used += w;
    }
    close();
    return lines;
  }

  /// Lays the lines out with [sizeOf], hands each child's place to [place] when given, and returns the row's size.
  Size _arrange(
    BoxConstraints constraints,
    Size Function(RenderBox child, BoxConstraints c) sizeOf, [
    void Function(RenderBox child, Offset at)? place,
  ]) {
    final width = constraints.hasBoundedWidth ? constraints.maxWidth : _naturalWidth;
    final lines = _lines(width);
    var y = 0.0;
    for (var i = 0; i < lines.length; i++) {
      if (i > 0) y += _gap;
      final height = lines[i].fold(
        0.0,
        (h, p) => math.max(h, sizeOf(p.child, BoxConstraints.tightFor(width: p.width)).height),
      );
      var x = 0.0;
      for (final p in lines[i]) {
        // as a flex row stretches its items, each button takes the line's height
        sizeOf(p.child, BoxConstraints.tightFor(width: p.width, height: height));
        place?.call(p.child, Offset(_textDirection == TextDirection.ltr ? x : width - x - p.width, y));
        x += p.width + _gap;
      }
      y += height;
    }
    return constraints.constrain(Size(width, y));
  }

  double _height(double width, double Function(RenderBox child, double width) heightOf) {
    final lines = _lines(width.isFinite ? width : _naturalWidth);
    return lines.fold(0.0, (sum, line) => sum + line.fold(0.0, (h, p) => math.max(h, heightOf(p.child, p.width)))) +
        _gap * math.max(0, lines.length - 1);
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _children.fold(0.0, (m, child) => math.max(m, child.getMinIntrinsicWidth(height)));

  @override
  double computeMaxIntrinsicWidth(double height) => _naturalWidth;

  @override
  double computeMinIntrinsicHeight(double width) => _height(width, (child, w) => child.getMinIntrinsicHeight(w));

  @override
  double computeMaxIntrinsicHeight(double width) => _height(width, (child, w) => child.getMaxIntrinsicHeight(w));

  @override
  Size computeDryLayout(BoxConstraints constraints) => _arrange(constraints, (child, c) => child.getDryLayout(c));

  @override
  void performLayout() {
    size = _arrange(constraints, (child, c) {
      child.layout(c, parentUsesSize: true);
      return child.size;
    }, (child, at) => (child.parentData! as _ButtonSlot).offset = at);
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToFirstActualBaseline(baseline);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) => defaultPaint(context, offset);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<TextDirection>('textDirection', _textDirection));
  }
}
