import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:sheen/sheen.dart';

/// Which of the two parts of a [BesideOrUnder] takes the room the other leaves on their shared line.
///
/// Not exported: sheen's own widgets lay out with it.
///
/// {@category Layout}
enum BesideRest {
  /// The start part takes the room the end part leaves.
  start,

  /// The end part takes the room the start part leaves.
  end,
}

/// How the two parts of a [BesideOrUnder] line up side by side when it has no [BesideOrUnder.baseline].
///
/// Not exported: sheen's own widgets lay out with it.
///
/// {@category Layout}
enum BesideAlign {
  /// Their tops line up.
  top,

  /// They centre on each other: the shorter part sits in the middle of the taller one's height.
  center,
}

/// The two slots of a [BesideOrUnder].
enum _Part {
  /// The part at the start, or on top.
  start,

  /// The part at the end, or under the start part.
  end,
}

/// Two parts side by side while the width is at least [needs], else [start] across the width with [end] under it,
/// [stackGap] lower, at the end. Beside each other, the part [rest] names takes the room the other leaves, [gap] away
/// from it; they line up as [align] says (their tops by default), or on their [baseline]s when one is given.
///
/// A [LayoutBuilder] can't answer intrinsic sizes, so an [IntrinsicHeight] or [IntrinsicWidth] around one fails; this
/// answers them. Not exported: [SheenKeyValueCard] and [SheenSectionLabel] lay out with it.
///
/// {@category Layout}
class BesideOrUnder extends StatelessWidget {
  /// Lays out [start] and [end] side by side or one under the other.
  const BesideOrUnder({
    super.key,
    required this.start,
    required this.end,
    required this.needs,
    required this.rest,
    required this.gap,
    required this.stackGap,
    this.baseline,
    this.align = BesideAlign.top,
  });

  /// The part at the start, or on top.
  final Widget start;

  /// The part at the end, or under [start] at the end.
  final Widget end;

  /// The least width at which the two parts stay side by side.
  final double needs;

  /// The part that takes the room left on a shared line.
  final BesideRest rest;

  /// The room between the parts side by side.
  final double gap;

  /// The room between [start] and [end] under it. It may be negative, so that the padding at [start]'s foot and at
  /// [end]'s top, such as a link's tap area, overlap.
  final double stackGap;

  /// The baseline the parts line up on side by side; when null they line up as [align] says.
  final TextBaseline? baseline;

  /// How the parts line up side by side when [baseline] is null: their tops (the default) or their centres.
  final BesideAlign align;

  @override
  Widget build(BuildContext context) => _Slots(this);
}

/// A [BesideOrUnder]'s two parts in the slots its render object lays out.
class _Slots extends SlottedMultiChildRenderObjectWidget<_Part, RenderBox> {
  const _Slots(this.layout);

  final BesideOrUnder layout;

  @override
  Iterable<_Part> get slots => _Part.values;

  @override
  Widget childForSlot(_Part slot) => switch (slot) {
    _Part.start => layout.start,
    _Part.end => layout.end,
  };

  @override
  _RenderBesideOrUnder createRenderObject(BuildContext context) => _RenderBesideOrUnder()
    ..needs = layout.needs
    ..rest = layout.rest
    ..gap = layout.gap
    ..stackGap = layout.stackGap
    ..baseline = layout.baseline
    ..align = layout.align
    ..textDirection = Directionality.of(context);

  @override
  void updateRenderObject(BuildContext context, _RenderBesideOrUnder renderObject) => renderObject
    ..needs = layout.needs
    ..rest = layout.rest
    ..gap = layout.gap
    ..stackGap = layout.stackGap
    ..baseline = layout.baseline
    ..align = layout.align
    ..textDirection = Directionality.of(context);
}

/// Where a [_RenderBesideOrUnder] puts its parts.
typedef _Placement = ({Size size, Offset start, Offset end, BoxConstraints startConstraints});

/// Lays out a [BesideOrUnder].
class _RenderBesideOrUnder extends RenderBox with SlottedContainerRenderObjectMixin<_Part, RenderBox> {
  double _needs = 0;
  set needs(double value) {
    if (value == _needs) return;
    _needs = value;
    markNeedsLayout();
  }

  BesideRest _rest = BesideRest.end;
  set rest(BesideRest value) {
    if (value == _rest) return;
    _rest = value;
    markNeedsLayout();
  }

  double _gap = 0;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  double _stackGap = 0;
  set stackGap(double value) {
    if (value == _stackGap) return;
    _stackGap = value;
    markNeedsLayout();
  }

  TextBaseline? _baseline;
  set baseline(TextBaseline? value) {
    if (value == _baseline) return;
    _baseline = value;
    markNeedsLayout();
  }

  BesideAlign _align = BesideAlign.top;
  set align(BesideAlign value) {
    if (value == _align) return;
    _align = value;
    markNeedsLayout();
  }

  TextDirection _textDirection = TextDirection.ltr;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  RenderBox get _start => childForSlot(_Part.start)!;
  RenderBox get _end => childForSlot(_Part.end)!;

  bool _beside(double width) => width >= _needs;

  _Placement _place(
    BoxConstraints constraints,
    ChildLayouter layoutChild,
    double? Function(RenderBox child, BoxConstraints constraints, TextBaseline baseline) baselineOf,
  ) {
    assert(constraints.hasBoundedWidth, 'BesideOrUnder needs a bounded width');
    final width = constraints.maxWidth;
    final rtl = _textDirection == TextDirection.rtl;
    double x(double from, double w) => rtl ? width - from - w : from;
    if (!_beside(width)) {
      final startConstraints = BoxConstraints.tightFor(width: width);
      final start = layoutChild(_start, startConstraints);
      final end = layoutChild(_end, BoxConstraints(maxWidth: width));
      final endTop = start.height + _stackGap;
      return (
        size: constraints.constrain(Size(width, math.max(start.height, endTop + end.height))),
        start: Offset.zero,
        end: Offset(x(width - end.width, end.width), endTop),
        startConstraints: startConstraints,
      );
    }
    final natural = _rest == BesideRest.end ? _start : _end;
    final rest = _rest == BesideRest.end ? _end : _start;
    final naturalConstraints = BoxConstraints(maxWidth: width);
    final naturalSize = layoutChild(natural, naturalConstraints);
    final restConstraints = BoxConstraints.tightFor(width: math.max(0, width - naturalSize.width - _gap));
    final restSize = layoutChild(rest, restConstraints);
    final (startSize, endSize) = _rest == BesideRest.end ? (naturalSize, restSize) : (restSize, naturalSize);
    final (startConstraints, endConstraints) = _rest == BesideRest.end
        ? (naturalConstraints, restConstraints)
        : (restConstraints, naturalConstraints);
    var startTop = 0.0, endTop = 0.0;
    if (_baseline case final baseline?) {
      final startBase = baselineOf(_start, startConstraints, baseline) ?? startSize.height;
      final endBase = baselineOf(_end, endConstraints, baseline) ?? endSize.height;
      final line = math.max(startBase, endBase);
      startTop = line - startBase;
      endTop = line - endBase;
    } else if (_align == BesideAlign.center) {
      final tallest = math.max(startSize.height, endSize.height);
      startTop = (tallest - startSize.height) / 2;
      endTop = (tallest - endSize.height) / 2;
    }
    final height = math.max(startTop + startSize.height, endTop + endSize.height);
    return (
      size: constraints.constrain(Size(width, height)),
      start: Offset(x(0, startSize.width), startTop),
      end: Offset(x(width - endSize.width, endSize.width), endTop),
      startConstraints: startConstraints,
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _place(constraints, ChildLayoutHelper.dryLayoutChild, (c, box, b) => c.getDryBaseline(box, b)).size;

  @override
  double? computeDryBaseline(BoxConstraints constraints, TextBaseline baseline) {
    final placement = _place(constraints, ChildLayoutHelper.dryLayoutChild, (c, box, b) => c.getDryBaseline(box, b));
    final distance = _start.getDryBaseline(placement.startConstraints, baseline);
    return distance == null ? null : distance + placement.start.dy;
  }

  @override
  void performLayout() {
    final placement = _place(
      constraints,
      ChildLayoutHelper.layoutChild,
      (c, _, b) => c.getDistanceToBaseline(b, onlyReal: true),
    );
    size = placement.size;
    (_start.parentData! as BoxParentData).offset = placement.start;
    (_end.parentData! as BoxParentData).offset = placement.end;
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final distance = _start.getDistanceToActualBaseline(baseline);
    return distance == null ? null : distance + (_start.parentData! as BoxParentData).offset.dy;
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      math.max(_start.getMinIntrinsicWidth(double.infinity), _end.getMinIntrinsicWidth(double.infinity));

  @override
  double computeMaxIntrinsicWidth(double height) => math.max(
    _needs,
    _start.getMaxIntrinsicWidth(double.infinity) + _gap + _end.getMaxIntrinsicWidth(double.infinity),
  );

  /// The height a dry layout at [width] takes, at its widest when [width] is unbounded: side by side on a baseline,
  /// the line sits where the parts' baselines say.
  double _heightAt(double width) => _place(
    BoxConstraints(maxWidth: width.isFinite ? width : getMaxIntrinsicWidth(double.infinity)),
    ChildLayoutHelper.dryLayoutChild,
    (c, box, b) => c.getDryBaseline(box, b),
  ).size.height;

  @override
  double computeMinIntrinsicHeight(double width) => _heightAt(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _heightAt(width);

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in children) {
      context.paintChild(child, offset + (child.parentData! as BoxParentData).offset);
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in children.toList().reversed) {
      final hit = result.addWithPaintOffset(
        offset: (child.parentData! as BoxParentData).offset,
        position: position,
        hitTest: (result, transformed) => child.hitTest(result, position: transformed),
      );
      if (hit) return true;
    }
    return false;
  }
}

/// How wide [text] sets in [style] at the context's text scale, in bold when the phone's Bold Text setting is on, as a
/// [Text] draws it: on one line, and its longest word, the least it takes without breaking inside a word. The widths a
/// [BesideOrUnder]'s [BesideOrUnder.needs] is made of.
({double line, double longestWord}) textWidths(BuildContext context, String text, TextStyle style) {
  var drawn = DefaultTextStyle.of(context).style.merge(style);
  if (MediaQuery.boldTextOf(context)) drawn = drawn.merge(const TextStyle(fontWeight: FontWeight.bold));
  final painter = TextPainter(
    text: TextSpan(text: text, style: drawn),
    // text with no letters (an amount) takes the page's direction, as its Text does
    textDirection: sheenTextDirectionOf(text) ?? Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  final widths = (line: painter.maxIntrinsicWidth, longestWord: painter.minIntrinsicWidth);
  painter.dispose();
  return widths;
}
