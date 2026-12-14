import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

import '../glass/opaque.dart';

/// The bar's height when it shows a figure, or a [SheenPrimaryVariant.satin] or [SheenPrimaryVariant.flat] action
/// alone.
const double _barHeight = 72;

/// The space between the bar's start and its figure, or a [SheenPrimaryVariant.satin] or [SheenPrimaryVariant.flat]
/// action alone.
const double _barStart = 22;

/// The width a figure keeps beside a [SheenLabelLines.two] action: 7em of the 17-point text of the web's bar, whose
/// text column keeps that much before its button moves to a line of its own.
const double _figureMinWidth = 7 * 17;

/// The space between the figure and a [SheenLabelLines.two] action that moved to a line of its own: the web bar's
/// row gap.
const double _wrapGap = SheenSpace.s;

/// The size of a figure of words, such as a date and a time, and the lines it may take.
const double _wordsSize = 16;
const int _wordsLines = 2;

/// A bottom bar on glass with a figure and one prominent action: a total and Book, a count and Continue.
///
/// When [value] changes, its digits roll ([SheenRollingDigits]). The bar keeps its text at the system size, as
/// iOS tab, navigation and tool bars do, so it stays one bar at large text sizes.
///
/// A figure of one number, such as a total, is 18-point bold on one line and scales down when it is too long. A
/// figure with words between its numbers ([SheenRollingDigits.hasWords]), such as "Tue 27 Oct · 12:00 PM", is
/// 16-point bold and wraps onto a second line, ending in an ellipsis past it; its number runs still roll.
///
/// While the figure loads, put the bar in a [SheenSkeletonScope] of its own with a placeholder [value] (and
/// [caption]): they become blocks of their own size, with 7-point corners, and the action stays as it is. A
/// [SheenPage] keeps its bottom bar as it is inside the page's own scope.
///
/// ```dart
/// SheenActionBar(
///   value: '€ 1,240',
///   caption: 'Total for 3 nights',
///   actionLabel: 'Book',
///   onAction: book,
/// )
/// ```
///
/// {@category Navigation}
class SheenActionBar extends StatelessWidget {
  /// A bar showing [value] and an [actionLabel] button; without [value] and [leading] the button spans the bar.
  const SheenActionBar({
    super.key,
    this.value,
    required this.actionLabel,
    required this.onAction,
    this.caption,
    this.loading = false,
    this.leading,
    this.variant = SheenPrimaryVariant.glass,
    this.labelLines = SheenLabelLines.one,
    this.actionIcon,
  });

  /// The figure, already formatted (a total, a count); null for a bar that holds only its action.
  final String? value;

  /// A line under [value], such as "Total for 3 nights".
  final String? caption;

  /// The label of the action button.
  final String actionLabel;

  /// A glyph before the action's label ([SheenIcons]), such as a microphone on "Message", as
  /// [SheenPrimaryButton.icon] draws it. Null, the default, draws none. While [loading], the spinner takes its place.
  final String? actionIcon;

  /// Called by the action button; null disables it.
  final VoidCallback? onAction;

  /// Shows a spinner in the action button and ignores taps.
  final bool loading;

  /// Replaces the value block (for example a countdown or a note).
  final Widget? leading;

  /// The look of the action button. [SheenPrimaryVariant.glass], the default, sets it 52 high. With
  /// [SheenPrimaryVariant.satin] or [SheenPrimaryVariant.flat] it is 48 high and centred in the bar's 72, as the web's
  /// bar sets it: alone, it spans the bar from 22 after the start to 10 before the end.
  final SheenPrimaryVariant variant;

  /// How many lines the action's label may take. [SheenLabelLines.one], the default, keeps it on one line.
  /// [SheenLabelLines.two] lets a long label, such as one set elsewhere, wrap to a second line: the button grows, and
  /// the bar grows past its 72 with 10 above and below the button.
  ///
  /// Beside a figure (or [leading]) the button stays on the figure's line while, with its label on one line, it
  /// leaves the figure at least 119 (7em of the web bar's 17-point text). Otherwise it moves to a line of its own, 8
  /// under the figure and at the bar's end, at its own width with its label on one line; a label wider than that
  /// whole line wraps to two in it. The bar grows with the second line, as the web's bar wraps.
  final SheenLabelLines labelLines;

  @override
  Widget build(BuildContext context) => MediaQuery.withNoTextScaling(child: Builder(builder: _build));

  // A bar: its text stays at the system size, as UIKit tab, navigation and tool bars do under Dynamic Type.
  Widget _build(BuildContext context) {
    final t = context.sheen;
    final figure = value;
    final buttonHeight = switch (variant) {
      SheenPrimaryVariant.glass => 52.0,
      SheenPrimaryVariant.satin || SheenPrimaryVariant.flat => SheenControlSize.button,
    };
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(SheenRadius.actionBar));
    if (figure == null && leading == null) {
      final button = SheenSkeletonKeep(
        child: SheenPrimaryButton(
          label: actionLabel,
          icon: actionIcon,
          onPressed: onAction,
          loading: loading,
          height: buttonHeight,
          expand: true,
          variant: variant,
          labelLines: labelLines,
        ),
      );
      return _OnGlass(
        shape: shape,
        child: switch (variant) {
          SheenPrimaryVariant.glass => Padding(
            padding: const EdgeInsets.all(SheenControlSize.actionBarInset),
            child: button,
          ),
          SheenPrimaryVariant.satin || SheenPrimaryVariant.flat => ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _barHeight),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                _barStart,
                SheenControlSize.actionBarInset,
                SheenControlSize.actionBarInset,
                SheenControlSize.actionBarInset,
              ),
              child: Center(heightFactor: 1, child: button),
            ),
          ),
        },
      );
    }
    // the action stays as it is inside a SheenSkeletonScope, while the figure and its caption load
    final button = SheenSkeletonKeep(
      child: SheenPrimaryButton(
        label: actionLabel,
        icon: actionIcon,
        onPressed: onAction,
        loading: loading,
        height: buttonHeight,
        variant: variant,
        labelLines: labelLines,
      ),
    );
    // the figure, or what [leading] puts in its place; inside a SheenSkeletonScope the figure and the caption are
    // blocks of their own size
    final text =
        leading ??
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // a new value rolls its digits; a long number scales down rather than lose its last digits, and words
            // wrap onto a second line
            SheenSkeletonBlock(
              child: SheenRollingDigits.hasWords(figure ?? '')
                  ? SheenRollingDigits(
                      figure!,
                      maxLines: _wordsLines,
                      style: t.type.sized(t.type.price, _wordsSize).copyWith(color: t.colors.text, height: 1.25),
                    )
                  : FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: SheenRollingDigits(
                        figure ?? '',
                        style: t.type.sized(t.type.price, 18).copyWith(color: t.colors.text, height: 1.25),
                      ),
                    ),
            ),
            if (caption != null)
              SheenSkeletonBlock(
                child: Text(
                  caption!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.type.caption.copyWith(color: t.colors.textSecondary, height: 1.25),
                ),
              ),
          ],
        );
    return _OnGlass(
      shape: shape,
      child: switch (labelLines) {
        SheenLabelLines.one => SizedBox(
          height: _barHeight,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: _barStart, end: SheenControlSize.actionBarInset),
            child: Row(
              children: [
                Expanded(child: text),
                const SizedBox(width: SheenControlSize.actionBarInset),
                button,
              ],
            ),
          ),
        ),
        // the bar grows with a second line, 10 above and below the button as on the web; the button keeps the
        // figure's line while it leaves the figure its 7em, else it takes a line of its own under it
        SheenLabelLines.two => ConstrainedBox(
          constraints: const BoxConstraints(minHeight: _barHeight),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              _barStart,
              SheenControlSize.actionBarInset,
              SheenControlSize.actionBarInset,
              SheenControlSize.actionBarInset,
            ),
            child: _TextAndAction(direction: Directionality.of(context), text: text, action: button),
          ),
        ),
      },
    );
  }
}

/// The bar's glass with its content drawn over it. [SheenGlass] paints its highlight and edge lines over its own
/// child, and a bar that grows sets its figure under the highlight, which greys it; over the glass, the figure, the
/// caption and the button keep their colours. The glass takes the content's size and draws as before, and the
/// content is clipped to the bar's shape wherever the glass would clip it.
class _OnGlass extends StatelessWidget {
  const _OnGlass({required this.shape, required this.child});

  final ShapeBorder shape;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.passthrough,
    // the glass's shadow and, on opaque glass, the button's reach past the bar
    clipBehavior: Clip.none,
    children: [
      Positioned.fill(
        child: SheenGlass(shape: shape, child: const SizedBox.expand()),
      ),
      if (sheenGlassOpaque(context))
        child
      else
        ClipPath(
          clipper: ShapeBorderClipper(shape: shape, textDirection: Directionality.maybeOf(context)),
          child: child,
        ),
    ],
  );
}

/// A [SheenLabelLines.two] bar's figure and action, laid out as the web bar's flex wrap: on one line while the
/// action, its label on one line, leaves the figure [_figureMinWidth]; else the action on a line of its own, 8 under
/// the figure and at the end. Either way the content sits in the middle of the height it is given.
class _TextAndAction extends MultiChildRenderObjectWidget {
  _TextAndAction({required this.direction, required Widget text, required Widget action})
    : super(children: [text, action]);

  final TextDirection direction;

  @override
  _RenderTextAndAction createRenderObject(BuildContext context) => _RenderTextAndAction(direction);

  @override
  void updateRenderObject(BuildContext context, _RenderTextAndAction renderObject) =>
      renderObject.direction = direction;
}

class _TextAndActionData extends ContainerBoxParentData<RenderBox> {}

class _RenderTextAndAction extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _TextAndActionData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _TextAndActionData> {
  _RenderTextAndAction(this._direction);

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _TextAndActionData) child.parentData = _TextAndActionData();
  }

  @override
  void performLayout() {
    final text = firstChild!, action = lastChild!;
    final width = constraints.maxWidth;
    // the action at its own width: its label on one line while that fits the whole line
    action.layout(BoxConstraints(maxWidth: width), parentUsesSize: true);
    final actionSize = action.size;
    final beside = actionSize.width + SheenControlSize.actionBarInset + _figureMinWidth <= width;
    text.layout(
      BoxConstraints.tightFor(width: beside ? width - SheenControlSize.actionBarInset - actionSize.width : width),
      parentUsesSize: true,
    );
    final textSize = text.size;
    final content = beside
        ? math.max(textSize.height, actionSize.height)
        : textSize.height + _wrapGap + actionSize.height;
    size = constraints.constrain(Size(width, content));
    final top = (size.height - content) / 2;
    // x of a child of [childWidth] at the start, or at the end, of the line
    final ltr = _direction == TextDirection.ltr;
    double startX(double childWidth) => ltr ? 0 : size.width - childWidth;
    double endX(double childWidth) => ltr ? size.width - childWidth : 0;
    (text.parentData! as _TextAndActionData).offset = Offset(
      startX(textSize.width),
      beside ? top + (content - textSize.height) / 2 : top,
    );
    (action.parentData! as _TextAndActionData).offset = Offset(
      endX(actionSize.width),
      beside ? top + (content - actionSize.height) / 2 : top + textSize.height + _wrapGap,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) => defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
