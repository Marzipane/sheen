import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

import 'label_lines.dart';

/// How many lines the label of a [SheenPrimaryButton] or [SheenSecondaryButton] may take at the usual text size.
///
/// Enlarged text always wraps: once the reader has made their text larger than usual, the label takes as many lines
/// as it needs, broken between words (inside a word only when the word is wider than the button), centred, and the
/// button grows into a rounded box around it. It is never cut, whichever of these is set.
///
/// {@category Buttons}
enum SheenLabelLines {
  /// One line: at the usual text size a longer label ends in an ellipsis.
  one,

  /// Up to two lines, centred at a 1.2 line height with 10 above and below them, as sheen's web pages wrap stacked
  /// buttons. The button grows with the second line from its usual height, and its corners keep the radius of the
  /// one-line capsule. At the usual text size a label past two lines ends in an ellipsis. For labels set elsewhere,
  /// such as texts that can be long in another language.
  two,
}

/// The line height of a [SheenLabelLines.two] label.
const double _twoLineHeight = 1.2;

/// The space above and below a [SheenLabelLines.two] label.
const double _twoLinePad = 10;

/// The label lines [own] asks for, else those of the [SheenButtonRow] around [context], else one.
SheenLabelLines _linesOf(BuildContext context, SheenLabelLines? own) => own ?? SheenLabelLinesScope.of(context);

/// How a button's label is set once it is measured in the width the button has.
enum _LabelFit {
  /// One line, as [SheenLabelLines.one] asks.
  one(1),

  /// Up to two lines, as [SheenLabelLines.two] asks.
  two(2),

  /// As many lines as the label needs at the reader's enlarged text size, broken between words.
  wrap(null);

  const _LabelFit(this.maxLines);

  /// The lines the label may take; null for as many as it needs.
  final int? maxLines;

  /// More than one line: centred at [_twoLineHeight], [_twoLinePad] above and below, in a rounded box.
  bool get stacks => this != one;
}

/// How a button's label is set: as [lines] ask, or, when the reader has enlarged their text, on as many lines as it
/// needs, so that it is never cut.
_LabelFit _fitOf(BuildContext context, SheenLabelLines lines) {
  if (MediaQuery.textScalerOf(context).scale(1) > 1) return _LabelFit.wrap;
  return switch (lines) {
    SheenLabelLines.one => _LabelFit.one,
    SheenLabelLines.two => _LabelFit.two,
  };
}

/// The shape of a button at least [minHeight] high: a capsule, or for a label on more than one line a rounded box
/// whose corners stay those of the one-line capsule as the button grows.
ShapeBorder _shapeOf(_LabelFit fit, double minHeight) => fit.stacks
    ? RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(minHeight / 2)))
    : const StadiumBorder();

/// The looks of a [SheenPrimaryButton], and of [SheenActionBar]'s button.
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

  /// A flat capsule of the fill alone, as sheen's web pages draw a plain filled button ([SheenGlassStyle.solid]): no
  /// sheen, rim, highlight or shadow, the same in light and dark, and a 16-point label, as [satin]'s. With
  /// [SheenTone.danger], the flat red of a web page's danger button.
  flat,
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

/// The fill of a [SheenPrimaryButton] in [tone] from [colors]: the accent, or for [SheenTone.danger] the deal red of
/// sheen's web pages ([SheenColors.badge]).
Color _primaryFill(SheenTone? tone, SheenColors colors) => switch (tone) {
  SheenTone.danger => colors.badge,
  // the constructor asserts that no other tone reaches here
  _ => colors.accent,
};

/// The tones a [SheenPrimaryButton] fills with, for its constructors' asserts.
const String _primaryTones =
    'A SheenPrimaryButton fills with the accent (null or SheenTone.info) or the danger red (SheenTone.danger).';

/// The one prominent action of a view: a capsule of accent-tinted glass with a [SheenColors.onAccent] label. With
/// [tone] [SheenTone.danger] it is red, for an action that can't be undone.
///
/// It darkens while pressed, under [SheenColors.pressedOverlay]. While [loading] it shows a spinner before the label and ignores taps; with [onPressed]
/// null it is disabled ([SheenOpacity.disabled]). [SheenPrimaryButton.hold] makes one that acts only after the finger
/// stays down for a set time.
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
    this.labelLines,
    this.tone,
  }) : onHeld = null,
       holdDuration = null,
       assert(tone == null || tone == SheenTone.info || tone == SheenTone.danger, _primaryTones);

  /// A primary button labelled [label] that calls [onHeld] only after the finger stays down on it for
  /// [holdDuration], for an action a stray tap must not start, such as one that can't be undone.
  ///
  /// While the finger is down it darkens and scales as a pressed button does (with Reduce Motion it dims), and it
  /// springs back when the hold fires or when the finger lifts early, drags off or starts a scroll. It draws no ring
  /// and no countdown, and a tap does nothing. [onHeld] fires once per hold. It offers a screen reader no tap action.
  /// TalkBack, on Android, gets a long-press action that calls [onHeld] at once, with [SheenStrings.holdHint] as its
  /// words. VoiceOver and the web have no long-press action: they read [SheenStrings.holdInstruction], a whole
  /// sentence, as the hint after the label.
  ///
  /// [holdDuration] has no default: pass the time your app sets, longer than zero. With [onHeld] null the button is
  /// disabled, as with [onPressed] null on the default constructor, and while [loading] it ignores holds. Every look
  /// of the default constructor applies, [SheenTone.danger] included.
  ///
  /// ```dart
  /// SheenPrimaryButton.hold(
  ///   label: 'Hold to delete',
  ///   tone: SheenTone.danger,
  ///   expand: true,
  ///   holdDuration: const Duration(seconds: 2),
  ///   onHeld: delete,
  /// )
  /// ```
  const SheenPrimaryButton.hold({
    super.key,
    required this.label,
    required this.onHeld,
    required Duration this.holdDuration,
    this.subLabel,
    this.loading = false,
    this.height = 50,
    this.expand = false,
    this.icon,
    this.variant = SheenPrimaryVariant.glass,
    this.size = SheenButtonSize.regular,
    this.labelLines,
    this.tone,
  }) : onPressed = null,
       assert(tone == null || tone == SheenTone.info || tone == SheenTone.danger, _primaryTones);

  /// The look: accent glass (the default), the calmer satin capsule or the flat capsule.
  final SheenPrimaryVariant variant;

  /// The colour the button fills with, in any [variant]. Null, the default, and [SheenTone.info] fill with the
  /// accent. [SheenTone.danger] fills with the deal red of sheen's web pages ([SheenColors.badge]: #C62828 in light,
  /// #D93036 in dark) under a white label, for an action that can't be undone, such as cancelling a booking: the
  /// variant's glass or satin recipe tinted red, its shadow red at the recipe's own strength, or with
  /// [SheenPrimaryVariant.flat] the plain red. Loading and disabled keep the red.
  ///
  /// The other tones assert: sheen's web pages fill no button with them, and the dark theme lightens them for text,
  /// too light under a white label.
  final SheenTone? tone;

  /// How many lines the label may take: [SheenLabelLines.two] wraps a long label and grows the button from its
  /// [height]. When null, the [SheenButtonRow] around the button decides, and [SheenLabelLines.one] outside one.
  final SheenLabelLines? labelLines;

  /// The usual size (the default, as tall as [height]) or [SheenButtonSize.small].
  final SheenButtonSize size;

  /// The label.
  final String label;

  /// A smaller second line under the label, such as a price.
  final String? subLabel;

  /// Called on a tap; null disables the button. Always null on a [SheenPrimaryButton.hold], which calls [onHeld].
  final VoidCallback? onPressed;

  /// Called once the finger has stayed down on a [SheenPrimaryButton.hold] for [holdDuration]; null disables it.
  /// Always null on a button made with the default constructor, which calls [onPressed].
  final VoidCallback? onHeld;

  /// How long the finger must stay down before [onHeld] is called. Set by [SheenPrimaryButton.hold]; null on a button
  /// that acts on a tap.
  ///
  /// A new value while the finger is down, such as a time read again from an app's settings, ends that press without
  /// calling [onHeld]: the button springs back, and the next press waits for the new time.
  final Duration? holdDuration;

  /// Shows a spinner and ignores taps and holds, for an action in progress.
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
    // only a hold reads the strings, so a tap button doesn't rebuild when they change
    final strings = holdDuration == null ? null : SheenStrings.of(context);
    // one of the two is set, by the constructor that made the button
    final action = onPressed ?? onHeld;
    final enabled = action != null && !loading;
    final small = size == SheenButtonSize.small;
    final fit = _fitOf(context, _linesOf(context, labelLines));
    final minHeight = small ? SheenControlSize.buttonSmall : height;
    final fill = _primaryFill(tone, t.colors);
    final danger = tone == SheenTone.danger;
    final onFill = danger ? SheenColors.onColorFor(fill) : t.colors.onAccent;
    final face = switch ((small, variant)) {
      (true, _) => t.type.sized(t.type.headline, _smallLabel),
      (false, SheenPrimaryVariant.glass) => t.type.headline,
      (false, SheenPrimaryVariant.satin || SheenPrimaryVariant.flat) => t.type.sized(t.type.headline, 16),
    }.copyWith(color: onFill);
    final prominent = t.glass.prominent;
    final glass = switch ((variant, danger)) {
      (SheenPrimaryVariant.glass, false) => null,
      // the theme's prominent recipe on the red, its shadow recoloured at the recipe's own strength
      (SheenPrimaryVariant.glass, true) => prominent.copyWith(
        tint: fill,
        shadows: [for (final s in prominent.shadows) s.copyWith(color: fill.withValues(alpha: s.color.a))],
      ),
      (SheenPrimaryVariant.satin, _) => SheenGlassStyle.satin(accent: fill),
      (SheenPrimaryVariant.flat, _) => SheenGlassStyle.solid(color: fill),
    };
    final inset = small ? SheenButtonInset.small : const EdgeInsets.symmetric(horizontal: _primarySide, vertical: 6);
    Widget content(bool pressed, _LabelFit fit) {
      final two = fit.stacks;
      final text = face.copyWith(height: two ? _twoLineHeight : null);
      final shape = _shapeOf(fit, minHeight);
      // The pressable says [label]; its visible copy is hidden from screen readers so it isn't read twice. The second
      // line stays readable, so a screen reader says both, once each.
      final title = ExcludeSemantics(
        child: Text(
          label,
          style: text,
          maxLines: fit.maxLines,
          overflow: fit == _LabelFit.wrap ? null : TextOverflow.ellipsis,
          textAlign: two ? TextAlign.center : null,
        ),
      );
      final labelWidget = subLabel == null
          ? title
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                title,
                Text(
                  subLabel!,
                  style: t.type.caption.copyWith(color: onFill.withValues(alpha: .85), fontWeight: FontWeight.w500),
                ),
              ],
            );
      return Stack(
        children: [
          SheenGlass(
            variant: SheenGlassVariant.prominent,
            style: glass,
            shape: shape,
            // [height] is the minimum: with a large text size the button grows instead of clipping its label.
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: minHeight, minWidth: expand ? double.infinity : 0),
              child: Padding(
                padding: two ? inset.copyWith(top: _twoLinePad, bottom: _twoLinePad) : inset,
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
                        child: SheenIcon(icon!, size: small ? _smallGlyph : 19, stroke: 2, color: onFill),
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
            Positioned.fill(
              child: DecoratedBox(
                decoration: ShapeDecoration(shape: shape, color: SheenColors.pressedOverlay),
              ),
            ),
        ],
      );
    }

    // inside a SheenSkeletonScope, a block of the button's size
    return SheenSkeletonBlock(
      child: Opacity(
        opacity: action == null ? SheenOpacity.disabled : 1,
        child: SheenPressable(
          onTap: enabled ? onPressed : null,
          onLongPress: enabled ? onHeld : null,
          holdDuration: holdDuration,
          longPressHint: strings?.holdHint,
          longPressInstruction: strings?.holdInstruction,
          semanticLabel: label,
          minSize: 0,
          builder: (c, pressed) => content(pressed && enabled, fit),
        ),
      ),
    );
  }
}

/// A second choice next to a primary action: a tonal capsule ([SheenColors.surfaceMuted] in light, white 8 % in dark),
/// 48 points high, taller at large text sizes.
///
/// While [loading] it shows a spinner before the label and ignores taps. With [onPressed] null it is disabled: dimmed
/// to [SheenOpacity.disabled], as [SheenPrimaryButton] is.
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
    this.labelLines,
    this.loading = false,
  });

  /// The label.
  final String label;

  /// Shows a spinner before the label in place of [icon] and ignores taps, for an action in progress, as
  /// [SheenPrimaryButton.loading] does: the same spinner, in the text colour, [SheenSpace.s] from the label. The
  /// button keeps its look; it dims only when [onPressed] is null.
  final bool loading;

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

  /// How many lines the label may take: [SheenLabelLines.two] wraps a long label and grows the button from its 48
  /// points. When null, the [SheenButtonRow] around the button decides, and [SheenLabelLines.one] outside one.
  final SheenLabelLines? labelLines;

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    final small = size == SheenButtonSize.small;
    final fit = _fitOf(context, _linesOf(context, labelLines));
    final two = fit.stacks;
    final minHeight = small ? SheenControlSize.buttonSmall : SheenControlSize.button;
    final inset = small ? SheenButtonInset.small : SheenButtonInset.secondary;
    final face = t.type.sized(t.type.headline, small ? _smallLabel : 16).copyWith(color: t.colors.text);
    // inside a SheenSkeletonScope, a block of the button's size
    return SheenSkeletonBlock(
      child: Opacity(
        opacity: onPressed == null ? SheenOpacity.disabled : 1,
        child: SheenPressable(
          onTap: loading ? null : onPressed,
          semanticLabel: label,
          minSize: 0,
          child: ExcludeSemantics(
            child: Container(
              constraints: BoxConstraints(minHeight: minHeight, minWidth: expand ? double.infinity : 0),
              padding: two ? inset.copyWith(top: _twoLinePad, bottom: _twoLinePad) : inset,
              decoration: ShapeDecoration(shape: _shapeOf(fit, minHeight), color: t.colors.fillTonal),
              child: Row(
                mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (loading) ...[SheenSpinner(color: t.colors.text), const SizedBox(width: SheenSpace.s)],
                  if (icon != null && !loading) ...[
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
                      style: face.copyWith(height: two ? _twoLineHeight : null),
                      maxLines: fit.maxLines,
                      overflow: fit == _LabelFit.wrap ? null : TextOverflow.ellipsis,
                      textAlign: two ? TextAlign.center : null,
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
