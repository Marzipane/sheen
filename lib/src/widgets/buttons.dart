import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

/// The two looks of a [SheenPrimaryButton], and of [SheenActionBar]'s button.
///
/// {@category Buttons}
enum SheenPrimaryVariant {
  /// Accent glass with a bright sheen from above and a darker lower edge (the theme's [SheenGlassStyles.prominent]),
  /// and a 17-point label.
  glass,

  /// A calmer accent capsule, as sheen's web buttons draw it ([SheenGlassStyle.satin]): a faint white sheen, a
  /// half-point highlight along the top, a soft rim and an accent shadow, the same in light and dark, and a 16-point
  /// label, as the secondary button's.
  satin,
}

/// The size of a [SheenPrimaryButton] or [SheenSecondaryButton].
///
/// {@category Buttons}
enum SheenButtonSize {
  /// The usual size: a primary button as tall as its `height`, a secondary one [SheenControlSize.button] tall.
  regular,

  /// A smaller capsule for an action inside a block of text, such as Retry under an error:
  /// [SheenControlSize.buttonSmall] (40) tall, 16 at the sides ([SheenButtonInset.small]) and a 14.5-point label. A
  /// primary button's `height` does not apply.
  small,
}

/// The label size of a [SheenButtonSize.small] button.
const double _smallLabel = 14.5;

/// The space at the sides of a [SheenButtonSize.regular] primary button's label.
const double _primarySide = 22;

/// The glyph size of a [SheenButtonSize.small] button.
const double _smallGlyph = 16;

/// The one prominent action of a view: a capsule of accent-tinted glass with a [SheenColors.onAccent] label.
///
/// It darkens while pressed. While [loading] it shows a spinner before the label and ignores taps; with [onPressed]
/// null it is disabled ([SheenOpacity.disabled]).
/// ```dart
/// SheenPrimaryButton(label: 'Continue', expand: true, onPressed: next)
/// ```
/// {@category Buttons}
class SheenPrimaryButton extends StatelessWidget {
  /// A primary button labelled [label].
  const SheenPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.subLabel,
    this.loading = false,
    this.height = 50,
    this.expand = false,
    this.icon,
    this.variant = SheenPrimaryVariant.glass,
    this.size = SheenButtonSize.regular,
  });

  /// The look: accent glass (the default) or the calmer satin capsule.
  final SheenPrimaryVariant variant;

  /// The usual size (the default, as tall as [height]) or [SheenButtonSize.small].
  final SheenButtonSize size;

  /// The label.
  final String label;

  /// A smaller second line under the label, such as a price.
  final String? subLabel;

  /// Called on a tap; null disables the button.
  final VoidCallback? onPressed;

  /// Shows a spinner and ignores taps, for an action in progress.
  final bool loading;

  /// The height in points, for [SheenButtonSize.regular].
  final double height;

  /// Fills the available width.
  final bool expand;

  /// An icon before the label ([SheenIcons]).
  final String? icon;

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    final enabled = onPressed != null && !loading;
    final small = size == SheenButtonSize.small;
    final text = switch ((small, variant)) {
      (true, _) => t.type.sized(t.type.headline, _smallLabel),
      (false, SheenPrimaryVariant.glass) => t.type.headline,
      (false, SheenPrimaryVariant.satin) => t.type.sized(t.type.headline, 16),
    }.copyWith(color: t.colors.onAccent);
    final glass = switch (variant) {
      SheenPrimaryVariant.glass => null,
      SheenPrimaryVariant.satin => SheenGlassStyle.satin(accent: t.colors.accent),
    };
    Widget content(bool pressed) {
      // The pressable says [label]; its visible copy is hidden from screen readers so it isn't read twice. The second
      // line stays readable, so a screen reader says both, once each.
      final title = ExcludeSemantics(
        child: Text(label, style: text, maxLines: 1, overflow: TextOverflow.ellipsis),
      );
      final labelWidget = subLabel == null
          ? title
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                title,
                Text(
                  subLabel!,
                  style: t.type.caption.copyWith(
                    color: t.colors.onAccent.withValues(alpha: .85),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            );
      return Stack(
        children: [
          SheenGlass(
            variant: SheenGlassVariant.prominent,
            style: glass,
            // [height] is the minimum: with a large text size the button grows instead of clipping its label.
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: small ? SheenControlSize.buttonSmall : height,
                minWidth: expand ? double.infinity : 0,
              ),
              child: Padding(
                padding: small
                    ? SheenButtonInset.small
                    : const EdgeInsets.symmetric(horizontal: _primarySide, vertical: 6),
                child: Row(
                  mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (loading) ...[
                      const ExcludeSemantics(child: SheenSpinner()),
                      const SizedBox(width: SheenSpace.s),
                    ],
                    if (icon != null && !loading) ...[
                      ExcludeSemantics(
                        child: SheenIcon(icon!, size: small ? _smallGlyph : 19, stroke: 2, color: t.colors.onAccent),
                      ),
                      const SizedBox(width: SheenSpace.s),
                    ],
                    Flexible(child: labelWidget),
                  ],
                ),
              ),
            ),
          ),
          // pressed: the fill darkened to 82 %
          if (pressed)
            const Positioned.fill(
              child: DecoratedBox(
                decoration: ShapeDecoration(shape: StadiumBorder(), color: Color.fromRGBO(0, 0, 0, .18)),
              ),
            ),
        ],
      );
    }

    // inside a SheenSkeletonScope, a block of the button's size
    return SheenSkeletonBlock(
      child: Opacity(
        opacity: onPressed == null ? SheenOpacity.disabled : 1,
        child: SheenPressable(
          onTap: enabled ? onPressed : null,
          semanticLabel: label,
          minSize: 0,
          builder: (c, pressed) => content(pressed && enabled),
        ),
      ),
    );
  }
}

/// A second choice next to a primary action: a tonal capsule ([SheenColors.surfaceMuted] in light, white 8 % in dark),
/// 48 points high, taller at large text sizes.
///
/// With [onPressed] null it is disabled: dimmed to [SheenOpacity.disabled], as [SheenPrimaryButton] is.
///
/// {@category Buttons}
class SheenSecondaryButton extends StatelessWidget {
  /// A secondary button labelled [label].
  const SheenSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = false,
    this.filledIcon = false,
    this.size = SheenButtonSize.regular,
  });

  /// The label.
  final String label;

  /// An icon before the label ([SheenIcons]).
  final String? icon;

  /// Draws [icon] as its filled glyph.
  final bool filledIcon;

  /// Called on a tap; null disables the button.
  final VoidCallback? onPressed;

  /// Fills the available width.
  final bool expand;

  /// The usual 48-point size (the default) or [SheenButtonSize.small].
  final SheenButtonSize size;

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    final small = size == SheenButtonSize.small;
    // inside a SheenSkeletonScope, a block of the button's size
    return SheenSkeletonBlock(
      child: Opacity(
        opacity: onPressed == null ? SheenOpacity.disabled : 1,
        child: SheenPressable(
          onTap: onPressed,
          semanticLabel: label,
          minSize: 0,
          child: ExcludeSemantics(
            child: Container(
              constraints: BoxConstraints(
                minHeight: small ? SheenControlSize.buttonSmall : SheenControlSize.button,
                minWidth: expand ? double.infinity : 0,
              ),
              padding: small ? SheenButtonInset.small : SheenButtonInset.secondary,
              decoration: ShapeDecoration(shape: const StadiumBorder(), color: t.colors.fillTonal),
              child: Row(
                mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    SheenIcon(
                      icon!,
                      size: small ? _smallGlyph : 20,
                      stroke: 1.9,
                      filled: filledIcon,
                      color: t.colors.text,
                    ),
                    const SizedBox(width: SheenSpace.s),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      style: t.type.sized(t.type.headline, small ? _smallLabel : 16).copyWith(color: t.colors.text),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A glass capsule that floats over content, such as a Map button over a list.
///
/// With [onPressed] null it is disabled: dimmed to [SheenOpacity.disabled], as [SheenPrimaryButton] is.
///
/// {@category Buttons}
class SheenFloatingButton extends StatelessWidget {
  /// A floating glass button labelled [label].
  const SheenFloatingButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.filledIcon = false,
  });

  /// The label.
  final String label;

  /// An icon before the label ([SheenIcons]).
  final String? icon;

  /// Draws [icon] as its filled glyph.
  final bool filledIcon;

  /// Called on a tap; null disables the button.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    return Opacity(
      opacity: onPressed == null ? SheenOpacity.disabled : 1,
      child: SheenPressable(
        onTap: onPressed,
        semanticLabel: label,
        minSize: 0,
        child: ExcludeSemantics(
          child: SheenGlass(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: SheenButtonInset.floating,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      SheenIcon(icon!, size: 18, filled: filledIcon, color: t.colors.text),
                      const SizedBox(width: SheenSpace.s),
                    ],
                    Text(label, style: t.type.sized(t.type.headline, 16).copyWith(color: t.colors.text)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Accent-coloured text for a light action, such as "See all 9".
///
/// With [onPressed] null it is disabled: dimmed to [SheenOpacity.disabled].
///
/// {@category Buttons}
class SheenTextLink extends StatelessWidget {
  /// A text link labelled [label].
  const SheenTextLink({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = 16,
    this.weight,
    this.padding = EdgeInsets.zero,
  });

  /// The label.
  final String label;

  /// Called on a tap; null disables the link.
  final VoidCallback? onPressed;

  /// The font size in points.
  final double size;

  /// The label's weight, a [SheenWeight] such as [SheenWeight.regular] for a link beside small text;
  /// [SheenWeight.semibold] when null.
  final FontWeight? weight;

  /// Space around the label inside the tap area, such as the space of the text beside it, so the tap area reaches
  /// its edges. The tap area is at least [SheenSpace.hit] on each side either way.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    return Opacity(
      opacity: onPressed == null ? SheenOpacity.disabled : 1,
      child: SheenPressable(
        onTap: onPressed,
        semanticLabel: label,
        child: ExcludeSemantics(
          child: Padding(
            padding: padding,
            child: Text(
              label,
              style: t.type.sized(t.type.headline, size).copyWith(color: t.colors.accentText, fontWeight: weight),
            ),
          ),
        ),
      ),
    );
  }
}
