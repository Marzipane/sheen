import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

/// The grabber's width, height and corner radius.
const double _width = 36, _height = 5, _radius = 3;

/// How much of [SheenColors.textTertiary] the grabber takes.
const double _alpha = .6;

/// The grabber at the top of a sheet: a 36 × 5 bar with 3-point corners in [SheenColors.textTertiary] at 60 %, or in
/// [color]. A [SheenSheetBody] and a [SheenConfirmSheetBody] draw the same one.
///
/// sheen's own part: the package does not export it.
///
/// {@category Sheets}
class SheenGrabber extends StatelessWidget {
  /// The grabber.
  const SheenGrabber({super.key, this.color});

  /// The bar's colour, such as [SheenColors.track] on a sheet without a header; [SheenColors.textTertiary] at 60 %
  /// when null.
  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
    width: _width,
    height: _height,
    decoration: BoxDecoration(
      color: color ?? context.sheen.colors.textTertiary.withValues(alpha: _alpha),
      borderRadius: BorderRadius.circular(_radius),
    ),
  );
}
