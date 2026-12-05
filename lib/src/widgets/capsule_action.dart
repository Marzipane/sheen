import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

/// The small action inside a [SheenToast] or a [SheenActionBanner] (with [SheenBannerAction.button]): a tonal capsule
/// 40 high, taller at large text sizes, in a tap area of at least [SheenSpace.hit]. With [onTap] null it dims to
/// [SheenOpacity.disabled].
///
/// sheen's own part: the package does not export it.
///
/// {@category Buttons}
class SheenCapsuleAction extends StatelessWidget {
  /// A capsule labelled [label] in [style].
  const SheenCapsuleAction({super.key, required this.label, required this.style, required this.onTap, this.targetKey});

  /// The label.
  final String label;

  /// The label's style.
  final TextStyle style;

  /// Called on a tap; null disables the capsule.
  final VoidCallback? onTap;

  /// The key of its tap target, the [SheenPressable] that holds its semantics, so tests can find what a screen reader
  /// hears.
  final Key? targetKey;

  /// The capsule's height at the system text size; its tap area is [SheenSpace.hit] high.
  static const double height = 40;

  /// The capsule's width for [label] on one line.
  static double widthOf(String label, TextStyle style, TextScaler scaler, TextDirection direction) {
    final painter = TextPainter(
      text: TextSpan(text: label, style: style),
      textDirection: direction,
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    final width = painter.width + SheenButtonInset.toastAction.horizontal;
    painter.dispose();
    return width;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    return Opacity(
      opacity: onTap == null ? SheenOpacity.disabled : 1,
      child: SheenPressable(
        key: targetKey,
        onTap: onTap,
        semanticLabel: label,
        minSize: SheenSpace.hit,
        child: ExcludeSemantics(
          child: DecoratedBox(
            decoration: ShapeDecoration(shape: const StadiumBorder(), color: t.colors.fillTonal),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: height),
              child: Padding(
                padding: SheenButtonInset.toastAction,
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  // one line beside a toast's message; under it, a label wider than the toast takes a second line
                  child: Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: style,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
