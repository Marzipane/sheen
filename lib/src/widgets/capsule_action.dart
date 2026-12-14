import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

/// The small action inside a [SheenToast] or a [SheenActionBanner] (with [SheenBannerAction.button]): a tonal capsule
/// 40 high, taller at large text sizes, in a tap area of at least [SheenSpace.hit], its label in [styleOf]. With
/// [onTap] null it dims to [SheenOpacity.disabled], except inside a [SheenSkeletonScope], where its block keeps the
/// skeleton's full strength.
///
/// sheen's own part: the package does not export it.
///
/// {@category Buttons}
class SheenCapsuleAction extends StatelessWidget {
  /// A capsule labelled [label].
  const SheenCapsuleAction({super.key, required this.label, required this.onTap, this.fill, this.targetKey});

  /// The label.
  final String label;

  /// Called on a tap; null disables the capsule.
  final VoidCallback? onTap;

  /// The capsule's colour; [SheenColors.fillTonal] when null. On a [SheenColors.surfaceMuted] ground, give
  /// [SheenColors.fillTonalOnMuted], so the capsule shows.
  final Color? fill;

  /// The key of its tap target, the [SheenPressable] that holds its semantics, so tests can find what a screen reader
  /// hears.
  final Key? targetKey;

  /// The capsule's height at the system text size; its tap area is [SheenSpace.hit] high.
  static const double height = 40;

  /// The label's style in the theme [t]: the headline at 14.5 points in the text colour.
  static TextStyle styleOf(SheenThemeData t) => t.type.sized(t.type.headline, 14.5).copyWith(color: t.colors.text);

  /// The capsule's width for [label] on one line, its label in [style] (the caller's text style merged with
  /// [styleOf], as the capsule draws it).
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
    // inside a SheenSkeletonScope the capsule is a block of the skeleton, which a page that loads draws whole, its
    // action not yet set
    final skeleton = SheenSkeletonScope.pulseOf(context) != null;
    return Opacity(
      opacity: onTap == null && !skeleton ? SheenOpacity.disabled : 1,
      child: SheenPressable(
        key: targetKey,
        onTap: onTap,
        semanticLabel: label,
        minSize: SheenSpace.hit,
        child: ExcludeSemantics(
          // inside a SheenSkeletonScope, a block of the capsule's size, its tap area left out
          child: SheenSkeletonBlock(
            child: DecoratedBox(
              decoration: ShapeDecoration(shape: const StadiumBorder(), color: fill ?? t.colors.fillTonal),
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
                      style: styleOf(t),
                    ),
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
