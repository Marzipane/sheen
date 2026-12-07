import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

/// How a [SheenScrollEdge] covers what scrolls under a floating bar, for [SheenScrollEdge.look] and
/// [SheenPage.bottomEdge].
///
/// {@category Layout}
enum SheenScrollEdgeLook {
  /// A soft fade of the page background over its whole height: what scrolls under the bar shows faintly through it,
  /// as iOS 26's soft scroll edge.
  soft,

  /// The page background, opaque, from the screen's edge to [SheenScrollEdge.hardFade] (12 points) short of the
  /// edge's inner end, where it fades to clear: nothing that scrolls under the bar shows, as on sheen's web pages,
  /// where the page ends before its floating bar and the bar sits on the bare background. An edge no taller than its
  /// fade fades over its whole height.
  hard,
}

/// A soft fade of the page background under a floating bar, where a classic app would draw a bar background (the iOS 26
/// scroll edge effect). Place it in a `Stack` at the top (under a toolbar) or the bottom (under a tab or action bar).
///
/// Only a gradient is drawn, no blur: Flutter cannot feather the edge of a backdrop blur (Impeller draws a hard edge
/// where it ends), so the gradient is a little denser instead, which keeps text scrolled under a title readable.
///
/// With [look] set to [SheenScrollEdgeLook.hard] the edge is the opaque background with a short fade at its inner
/// end, so nothing scrolled under the bar shows.
///
/// {@category Layout}
class SheenScrollEdge extends StatelessWidget {
  /// A fade at the top of a `Stack`, [height] points tall.
  const SheenScrollEdge.top({super.key, required this.height, this.look = SheenScrollEdgeLook.soft}) : top = true;

  /// A fade at the bottom of a `Stack`, [height] points tall.
  const SheenScrollEdge.bottom({super.key, required this.height, this.look = SheenScrollEdgeLook.soft}) : top = false;

  /// The height of the fade.
  final double height;

  /// Whether the fade sits at the top.
  final bool top;

  /// How the edge covers what scrolls under it: a soft fade, the default, or the opaque background.
  final SheenScrollEdgeLook look;

  /// How far a [SheenScrollEdgeLook.hard] edge fades at its inner end, from the opaque background to clear.
  static const double hardFade = SheenSpace.m;

  @override
  Widget build(BuildContext context) {
    final bg = context.sheen.colors.background;
    final clear = bg.withValues(alpha: 0);
    // the part of the height the hard edge fades over, at its inner end
    final fade = height <= hardFade ? 1.0 : hardFade / height;
    final (colors, stops) = switch ((look, top)) {
      // denser than a blurred edge would need, to stand in for the blur
      (SheenScrollEdgeLook.soft, true) => (
        [bg.withValues(alpha: .97), bg.withValues(alpha: .93), clear],
        const [0.0, .72, 1.0],
      ),
      (SheenScrollEdgeLook.soft, false) => (
        [clear, bg.withValues(alpha: .72), bg.withValues(alpha: .94)],
        const [0.0, .45, 1.0],
      ),
      (SheenScrollEdgeLook.hard, true) => ([bg, bg, clear], [0.0, 1 - fade, 1.0]),
      (SheenScrollEdgeLook.hard, false) => ([clear, bg, bg], [0.0, fade, 1.0]),
    };
    return Positioned(
      left: 0,
      right: 0,
      top: top ? 0 : null,
      bottom: top ? null : 0,
      height: height,
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: colors,
                stops: stops,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
