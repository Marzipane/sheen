import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

/// The bar's height when it shows a figure, or a [SheenPrimaryVariant.satin] action alone.
const double _barHeight = 72;

/// The space between the bar's start and its figure, or a [SheenPrimaryVariant.satin] action alone.
const double _barStart = 22;

/// The width a figure keeps beside a [SheenLabelLines.two] action: 7em of the 17-point text of the web's bar, whose
/// text column keeps that much before its button moves to a line of its own.
const double _figureMinWidth = 7 * 17;

/// A bottom bar on glass with a figure and one prominent action: a total and Book, a count and Continue.
///
/// When [value] changes, its digits roll ([SheenRollingDigits]). The bar keeps its text at the system size, as
/// iOS tab, navigation and tool bars do, so it stays one bar at large text sizes.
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
  });

  /// The figure, already formatted (a total, a count); null for a bar that holds only its action.
  final String? value;

  /// A line under [value], such as "Total for 3 nights".
  final String? caption;

  /// The label of the action button.
  final String actionLabel;

  /// Called by the action button; null disables it.
  final VoidCallback? onAction;

  /// Shows a spinner in the action button and ignores taps.
  final bool loading;

  /// Replaces the value block (for example a countdown or a note).
  final Widget? leading;

  /// The look of the action button. [SheenPrimaryVariant.glass], the default, sets it 52 high. With
  /// [SheenPrimaryVariant.satin] it is 48 high and centred in the bar's 72, as the web's bar sets it: alone, it spans
  /// the bar from 22 after the start to 10 before the end.
  final SheenPrimaryVariant variant;

  /// How many lines the action's label may take. [SheenLabelLines.one], the default, keeps it on one line.
  /// [SheenLabelLines.two] lets a long label, such as one set elsewhere, wrap to a second line: the button grows, and
  /// the bar grows past its 72 with 10 above and below the button. Beside a figure the button leaves the figure at
  /// least 119 (7em of the web bar's 17-point text) and its label wraps in what is left.
  final SheenLabelLines labelLines;

  @override
  Widget build(BuildContext context) => MediaQuery.withNoTextScaling(child: Builder(builder: _build));

  // A bar: its text stays at the system size, as UIKit tab, navigation and tool bars do under Dynamic Type.
  Widget _build(BuildContext context) {
    final t = context.sheen;
    final figure = value;
    final buttonHeight = switch (variant) {
      SheenPrimaryVariant.glass => 52.0,
      SheenPrimaryVariant.satin => SheenControlSize.button,
    };
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(SheenRadius.actionBar));
    if (figure == null && leading == null) {
      final button = SheenPrimaryButton(
        label: actionLabel,
        onPressed: onAction,
        loading: loading,
        height: buttonHeight,
        expand: true,
        variant: variant,
        labelLines: labelLines,
      );
      return SheenGlass(
        shape: shape,
        child: switch (variant) {
          SheenPrimaryVariant.glass => Padding(
            padding: const EdgeInsets.all(SheenControlSize.actionBarInset),
            child: button,
          ),
          SheenPrimaryVariant.satin => ConstrainedBox(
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
    final button = SheenPrimaryButton(
      label: actionLabel,
      onPressed: onAction,
      loading: loading,
      height: buttonHeight,
      variant: variant,
      labelLines: labelLines,
    );
    // the figure, or what [leading] puts in its place, and [action] at the end
    Widget row(Widget action) => Row(
      children: [
        Expanded(
          child:
              leading ??
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // a new value rolls its digits; a long one scales down rather than lose its last digits
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: SheenRollingDigits(
                      figure ?? '',
                      style: t.type.sized(t.type.price, 18).copyWith(color: t.colors.text, height: 1.25),
                    ),
                  ),
                  if (caption != null)
                    Text(
                      caption!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.type.caption.copyWith(color: t.colors.textSecondary, height: 1.25),
                    ),
                ],
              ),
        ),
        const SizedBox(width: SheenControlSize.actionBarInset),
        action,
      ],
    );
    return SheenGlass(
      shape: shape,
      child: switch (labelLines) {
        SheenLabelLines.one => SizedBox(
          height: _barHeight,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: _barStart, end: SheenControlSize.actionBarInset),
            child: row(button),
          ),
        ),
        // the bar grows with a second line, 10 above and below the button as on the web; the button leaves the figure
        // its 7em and wraps its label in the rest
        SheenLabelLines.two => ConstrainedBox(
          constraints: const BoxConstraints(minHeight: _barHeight),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              _barStart,
              SheenControlSize.actionBarInset,
              SheenControlSize.actionBarInset,
              SheenControlSize.actionBarInset,
            ),
            child: LayoutBuilder(
              // the row as high as its content, the figure and the button centred in it
              builder: (context, box) => UnconstrainedBox(
                constrainedAxis: Axis.horizontal,
                child: row(
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: math.max(0, box.maxWidth - SheenControlSize.actionBarInset - _figureMinWidth),
                    ),
                    child: button,
                  ),
                ),
              ),
            ),
          ),
        ),
      },
    );
  }
}
