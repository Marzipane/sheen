import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

/// Where a [SheenBadge] dot sits on its child.
///
/// {@category Feedback}
enum SheenBadgePlacement {
  /// Over the child's top-end corner, partly outside it: a dot 10 across, 2 past the child's top and end.
  corner,

  /// Inside a 44-point round button, such as a bell: a dot 9 across, 9 from the child's top and 10 from its end,
  /// with a 2-point ring of [SheenColors.surface] around it.
  inset,
}

/// The side of a [SheenBadgePlacement.corner] dot, and how far it sits past the child's top and end.
const double _cornerDot = 10, _cornerDotOut = 2;

/// The width of the ring of a corner dot and of a count, inside their edge.
const double _cornerRing = 1.5;

/// The side of a [SheenBadgePlacement.inset] dot, its space from the child's top and from its end, and its ring,
/// outside its edge.
const double _insetDot = 9, _insetTop = 9, _insetEnd = 10, _insetRing = 2;

/// The height and least width of a count, the room at each side of its figures, and their size.
const double _countHeight = 18, _countSide = 5, _countText = 11;

/// How far a count sits past the child's top, and past its end.
const double _countOutTop = 6, _countOutEnd = 8;

/// A count or a dot at the top-end corner of [child]: unread messages, items in a cart, filters that are on.
///
/// A count of 0 hides the badge; past [max] it reads "99+". Screen readers hear [semanticLabel] (the count when null)
/// as the value of [child].
///
/// The badge paints [SheenColors.badge] with white figures ([tone] [SheenTone.danger], the default), as a tab bar's
/// badge does, or the accent with [SheenColors.onAccent] figures ([SheenTone.info]), such as a count of filters on.
/// A ring of [SheenColors.surface] keeps it apart from what it overlaps. A dot takes a [placement]:
/// [SheenBadgePlacement.inset] sets it inside a round button instead of over its corner.
///
/// ```dart
/// SheenBadge(count: unread, child: SheenIconButton(icon: SheenIcons.bell, semanticLabel: 'Notifications', onTap: open))
/// ```
///
/// {@category Feedback}
class SheenBadge extends StatelessWidget {
  /// A count badge on [child], over its top-end corner.
  const SheenBadge({
    super.key,
    required this.child,
    required this.count,
    this.max = 99,
    this.semanticLabel,
    this.tone = SheenTone.danger,
  }) : dot = false,
       placement = SheenBadgePlacement.corner;

  /// A dot badge on [child], for "something new" without a number.
  const SheenBadge.dot({
    super.key,
    required this.child,
    this.semanticLabel,
    this.tone = SheenTone.danger,
    this.placement = SheenBadgePlacement.corner,
  }) : count = 1,
       max = 99,
       dot = true;

  /// What the badge sits on.
  final Widget child;

  /// The number shown; 0 or less hides the badge.
  final int count;

  /// The largest number shown in full; more reads "[max]+".
  final int max;

  /// Whether the badge is a dot without a number.
  final bool dot;

  /// What a screen reader adds to [child]; the count when null.
  final String? semanticLabel;

  /// What the badge means, which picks its fill: [SheenTone.danger], the default, paints [SheenColors.badge] with
  /// white figures; [SheenTone.info] paints [SheenColors.accent] with [SheenColors.onAccent] figures. The other tones
  /// paint their [SheenTone.color] with the figures that read on it ([SheenColors.onColorFor]).
  final SheenTone tone;

  /// Where a dot sits: over the child's corner ([SheenBadgePlacement.corner], the default) or inside a round button
  /// ([SheenBadgePlacement.inset]). A count sits over the corner.
  final SheenBadgePlacement placement;

  /// The badge colour before 0.6.18, a constant red.
  @Deprecated('SheenBadge paints SheenColors.badge, or the accent with SheenTone.info. Read the fill from the theme.')
  static const Color color = SheenTint.red;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return child;
    final t = context.sheen;
    final (fill, ink) = switch (tone) {
      SheenTone.danger => (t.colors.badge, SheenColors.onColorFor(t.colors.badge)),
      SheenTone.info => (t.colors.accent, t.colors.onAccent),
      _ => (tone.color(t.colors), SheenColors.onColorFor(tone.color(t.colors))),
    };
    final ring = t.colors.surface;
    final text = count > max ? '$max+' : '$count';
    final inset = dot && placement == SheenBadgePlacement.inset;
    final Widget badge;
    if (dot) {
      badge = SizedBox.square(
        key: const ValueKey('sheen-badge'),
        dimension: inset ? _insetDot : _cornerDot,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: fill,
            shape: BoxShape.circle,
            border: inset
                ? Border.all(color: ring, width: _insetRing, strokeAlign: BorderSide.strokeAlignOutside)
                : Border.all(color: ring, width: _cornerRing),
          ),
        ),
      );
    } else {
      badge = ConstrainedBox(
        key: const ValueKey('sheen-badge'),
        constraints: const BoxConstraints(minWidth: _countHeight, minHeight: _countHeight, maxHeight: _countHeight),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: fill,
            shape: StadiumBorder(
              side: BorderSide(color: ring, width: _cornerRing),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: _countSide),
            child: Center(
              widthFactor: 1,
              child: MediaQuery.withNoTextScaling(
                child: Text(
                  text,
                  style: t.type.caption.copyWith(
                    fontSize: _countText,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    color: ink,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
    final (top, end) = inset
        ? (_insetTop, _insetEnd)
        : dot
        ? (-_cornerDotOut, -_cornerDotOut)
        : (-_countOutTop, -_countOutEnd);
    return Semantics(
      value: semanticLabel ?? (dot ? null : text),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          child,
          PositionedDirectional(
            top: top,
            end: end,
            child: ExcludeSemantics(child: badge),
          ),
        ],
      ),
    );
  }
}
