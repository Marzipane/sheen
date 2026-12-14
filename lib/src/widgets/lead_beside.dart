import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Whether a lead [lead] points wide goes above text whose longest word is [longestWord] points wide, in a [width]
/// with [gap] between the two side by side: when that word would not fit beside it. One rule for
/// [SheenLeadBeside] and the rows that lay out a leading glyph with their own render objects.
///
/// Not exported: sheen's own render objects share it.
///
/// {@category Layout}
bool leadGoesAbove({required double width, required double lead, required double gap, required double longestWord}) =>
    lead > 0 && longestWord > width - lead - gap;

/// A [lead], such as an avatar or a glyph, beside its [child], usually text, [gap] apart and centred on one another;
/// or, when the child's longest word would not fit beside the lead, the lead above at the start and the child under
/// it, [gap] lower, across the whole width. So at a large text size a name or a word keeps whole instead of breaking
/// inside a narrow column. A word wider than the whole width still breaks, at the reader's text size: an email
/// address, which has no break between words, may break inside.
///
/// It decides from the child's measured longest word, not from a text size, and it answers intrinsic sizes, so it
/// lays out inside an [IntrinsicHeight]. It takes the width it is given.
///
/// {@category Layout}
class SheenLeadBeside extends StatelessWidget {
  /// Lays out [lead] beside [child], or above it.
  const SheenLeadBeside({super.key, required this.lead, required this.child, required this.gap});

  /// The part at the start, such as an avatar.
  final Widget lead;

  /// The part after the lead, or under it.
  final Widget child;

  /// The room between [lead] and [child], beside each other or one above the other.
  final double gap;

  @override
  Widget build(BuildContext context) => _Slots(this);
}

/// A [SheenLeadBeside]'s two parts in the slots its render object lays out.
class _Slots extends SlottedMultiChildRenderObjectWidget<_Part, RenderBox> {
  const _Slots(this.layout);

  final SheenLeadBeside layout;

  @override
  Iterable<_Part> get slots => _Part.values;

  @override
  Widget childForSlot(_Part slot) => switch (slot) {
    _Part.lead => layout.lead,
    _Part.child => layout.child,
  };

  @override
  _RenderLeadBeside createRenderObject(BuildContext context) => _RenderLeadBeside()
    ..gap = layout.gap
    ..textDirection = Directionality.of(context);

  @override
  void updateRenderObject(BuildContext context, _RenderLeadBeside renderObject) => renderObject
    ..gap = layout.gap
    ..textDirection = Directionality.of(context);
}

/// The two slots of a [SheenLeadBeside].
enum _Part {
  /// The lead.
  lead,

  /// The part after the lead, or under it.
  child,
}

/// Where a [_RenderLeadBeside] puts its parts.
typedef _Placement = ({Size size, Offset lead, Offset child});

/// Lays out a [SheenLeadBeside].
class _RenderLeadBeside extends RenderBox with SlottedContainerRenderObjectMixin<_Part, RenderBox> {
  double _gap = 0;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  TextDirection _textDirection = TextDirection.ltr;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  RenderBox get _lead => childForSlot(_Part.lead)!;
  RenderBox get _child => childForSlot(_Part.child)!;

  _Placement _place(BoxConstraints constraints, ChildLayouter layoutChild) {
    assert(constraints.hasBoundedWidth, 'SheenLeadBeside needs a bounded width');
    final width = constraints.maxWidth;
    final lead = layoutChild(_lead, BoxConstraints(maxWidth: width));
    final rtl = _textDirection == TextDirection.rtl;
    double x(double from, double w) => rtl ? width - from - w : from;
    final above = leadGoesAbove(
      width: width,
      lead: lead.width,
      gap: _gap,
      longestWord: _child.getMinIntrinsicWidth(double.infinity),
    );
    if (above) {
      final child = layoutChild(_child, BoxConstraints(maxWidth: width));
      final top = lead.height + _gap;
      return (
        size: constraints.constrain(Size(width, top + child.height)),
        lead: Offset(x(0, lead.width), 0),
        child: Offset(x(0, child.width), top),
      );
    }
    final start = lead.width + _gap;
    final child = layoutChild(_child, BoxConstraints(maxWidth: math.max(0, width - start)));
    // centred in the height the parent asks for, as a row's least height, when that is more than theirs
    final size = constraints.constrain(Size(width, math.max(lead.height, child.height)));
    return (
      size: size,
      lead: Offset(x(0, lead.width), (size.height - lead.height) / 2),
      child: Offset(x(start, child.width), (size.height - child.height) / 2),
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => _place(constraints, ChildLayoutHelper.dryLayoutChild).size;

  @override
  void performLayout() {
    final placement = _place(constraints, ChildLayoutHelper.layoutChild);
    size = placement.size;
    (_lead.parentData! as BoxParentData).offset = placement.lead;
    (_child.parentData! as BoxParentData).offset = placement.child;
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      math.max(_lead.getMinIntrinsicWidth(double.infinity), _child.getMinIntrinsicWidth(double.infinity));

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _lead.getMaxIntrinsicWidth(double.infinity) + _gap + _child.getMaxIntrinsicWidth(double.infinity);

  /// The height a dry layout at [width] takes, at its widest when [width] is unbounded.
  double _heightAt(double width) => _place(
    BoxConstraints(maxWidth: width.isFinite ? width : getMaxIntrinsicWidth(double.infinity)),
    ChildLayoutHelper.dryLayoutChild,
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
