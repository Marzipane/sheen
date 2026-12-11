import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

import 'zero_advance.dart';

/// A placeholder block for content that is loading, swept by a soft highlight every 1.2 seconds; still with Reduce
/// Motion. Without a [width] it fills the width it is given.
///
/// {@category Feedback}
class SheenSkeleton extends StatefulWidget {
  /// A placeholder block.
  const SheenSkeleton({super.key, this.width, this.height, this.radius = 8});

  /// The width; the available width when null.
  final double? width;

  /// The height.
  final double? height;

  /// The corner radius.
  final double radius;

  @override
  State<SheenSkeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<SheenSkeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (SheenMotion.reduced(context)) {
      _sweep
        ..stop()
        ..value = .5;
    } else if (!_sweep.isAnimating) {
      _sweep.repeat();
    }
  }

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    // dark sweeps from the muted surface up to the track colour; light from the track down to the muted surface
    final base = t.isDark ? t.colors.surfaceMuted : t.colors.track;
    final high = t.isDark ? t.colors.track : t.colors.surfaceMuted;
    return SizedBox(
      width: widget.width ?? double.infinity,
      height: widget.height,
      child: AnimatedBuilder(
        animation: _sweep,
        builder: (context, _) => DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            gradient: LinearGradient(
              colors: [base, high, base],
              stops: const [0, .4, .8],
              transform: _Slide(_sweep.value * 2 - 1),
            ),
          ),
        ),
      ),
    );
  }
}

class _Slide extends GradientTransform {
  const _Slide(this.t);
  final double t;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) => Matrix4.translationValues(bounds.width * t, 0, 0);
}

/// The space between an empty state's text and its action.
const double _actionGap = 18;

/// The widest an empty state's action grows at the default text size and below. It grows with a larger text size, so
/// a larger text keeps as many words to a line, up to the width the page gives.
const double _actionWidth = 280;

/// How much of its tone a toned empty state's circle lays down: 14 % for success and danger, 16 % for warning.
const double _discTint = .14, _discTintWarning = .16;

/// The side of an empty state's circle, in the full form and the compact one.
const double _circle = 72, _circleCompact = 52;

/// The size of the glyph in an empty state's circle: the large glyph of the web state block (`.lg`) in the full form.
const double _glyph = 25, _glyphCompact = 24;

/// The space between an empty state's circle and its title: the web state block's gap and the circle's margin.
const double _toTitle = SheenSpace.l, _toTitleCompact = 6;

/// The space between an empty state's title and its message, in the full form and in the compact one.
const double _toMessage = 10, _toMessageCompact = 6;

/// The widest the message of a full empty state sets, in advances of its figure zero, as CSS's `34ch` measures.
const int _messageMaxZeros = 34;

/// The size of a [SheenStateGlyph.bare] glyph, drawn alone with no circle.
const double _bareGlyph = 28;

/// The space between a [SheenStateGlyph.bare] glyph and the title.
const double _bareToTitle = SheenSpace.s;

/// How a [SheenEmptyState] draws its glyph.
///
/// {@category Feedback}
enum SheenStateGlyph {
  /// In a circle, glass or flat in the state's tone: 72 points across in the full form, 52 in the compact one.
  disc,

  /// The glyph alone, 28 points, with no circle, such as for a message in a card in place of a list: in the tone's
  /// colour, or the tertiary text colour with no tone, and 8 above the title in either form.
  bare,
}

/// An empty list or a dead end: a glyph in a glass circle, a title, your message and an optional [action].
/// [compact] is the small form for sheets and side panes.
///
/// The full form is a centred block: a 25-point glyph in a 72-point circle, the title in [SheenType.title] 16 under it,
/// and the message in [SheenType.subhead] 10 under the title, at most 34 widths of its figure zero across (CSS's
/// `34ch`), so the cap follows the font and the text size.
///
/// With a [tone] the circle is flat instead of glass, and the glyph takes the tone's colour: [SheenTone.info] and
/// [SheenTone.neutral] on the tonal fill ([SheenColors.fillTonalOnMuted]), the other tones on their own colour at
/// 14 % (16 % for [SheenTone.warning]), such as a load error in [SheenTone.danger]. [SheenStateGlyph.bare] draws the
/// glyph with no circle at all.
/// ```dart
/// const SheenEmptyState(icon: SheenIcons.search, title: 'No results', message: 'Try fewer filters.')
/// ```
/// {@category Feedback}
class SheenEmptyState extends StatelessWidget {
  /// An empty state titled [title].
  const SheenEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.compact = false,
    this.action,
    this.tone,
    this.glyph = SheenStateGlyph.disc,
  });

  /// The glyph ([SheenIcons]).
  final String icon;

  /// What happened, briefly.
  final String title;

  /// What to do next.
  final String? message;

  /// Uses the small form.
  final bool compact;

  /// A way out under the text, such as a [SheenPrimaryButton] with `expand: true`: 18 points below the text, as wide
  /// as the state's room allows up to 280 points, and stretched to that width.
  final Widget? action;

  /// What the state means, which draws its circle flat and colours the glyph: the accent for [SheenTone.info], red
  /// for [SheenTone.danger]. Null keeps the glass circle and the secondary text colour, or the tertiary text colour
  /// of a [SheenStateGlyph.bare] glyph.
  final SheenTone? tone;

  /// How the glyph is drawn: in a circle ([SheenStateGlyph.disc], the default) or alone ([SheenStateGlyph.bare]).
  final SheenStateGlyph glyph;

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    final circle = compact ? _circleCompact : _circle;
    final tone = this.tone;
    Widget inCircle(Color color) => SizedBox.square(
      dimension: circle,
      child: Center(
        child: SheenIcon(icon, size: compact ? _glyphCompact : _glyph, stroke: 2, color: color),
      ),
    );
    final messageStyle = (compact ? t.type.footnote : t.type.subhead).copyWith(color: t.colors.textSecondary);
    final message = this.message;
    // inside a SheenSkeletonScope the circle, or the bare glyph's room, is a round block, and the title, the message
    // and the action are blocks of their own size: the state says nothing and takes no taps
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SheenSkeletonBlock(
          shape: const CircleBorder(),
          child: switch ((glyph, tone)) {
            (SheenStateGlyph.disc, null) => SheenGlass(
              shape: const CircleBorder(),
              child: inCircle(t.colors.textSecondary),
            ),
            (SheenStateGlyph.disc, final SheenTone tone) => DecoratedBox(
              key: const ValueKey('sheen-empty-disc'),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: switch (tone) {
                  SheenTone.info || SheenTone.neutral => t.colors.fillTonalOnMuted,
                  _ => tone.color(t.colors).withValues(alpha: tone == SheenTone.warning ? _discTintWarning : _discTint),
                },
              ),
              child: inCircle(tone.color(t.colors)),
            ),
            (SheenStateGlyph.bare, _) => SheenIcon(
              icon,
              size: _bareGlyph,
              stroke: 2,
              color: tone?.color(t.colors) ?? t.colors.textTertiary,
            ),
          },
        ),
        SizedBox(
          height: switch (glyph) {
            SheenStateGlyph.disc => compact ? _toTitleCompact : _toTitle,
            SheenStateGlyph.bare => _bareToTitle,
          },
        ),
        SheenSkeletonBlock(
          child: Semantics(
            header: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: (compact ? t.type.subhead.copyWith(fontWeight: FontWeight.w700) : t.type.title).copyWith(
                color: t.colors.text,
              ),
            ),
          ),
        ),
        if (message != null) ...[
          SizedBox(height: compact ? _toMessageCompact : _toMessage),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: compact ? double.infinity : _messageMaxZeros * sheenZeroAdvance(context, messageStyle),
            ),
            child: SheenSkeletonBlock(
              child: Text(message, textAlign: TextAlign.center, style: messageStyle),
            ),
          ),
        ],
        if (action != null) ...[
          const SizedBox(height: _actionGap),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: math.max(_actionWidth, MediaQuery.textScalerOf(context).scale(_actionWidth)),
            ),
            child: SheenSkeletonBlock(
              child: SizedBox(width: double.infinity, child: action),
            ),
          ),
        ],
      ],
    );
  }
}

/// A way out of an empty state ("Try instead"): a title, an optional line under it and a chevron.
///
/// {@category Feedback}
class SheenSuggestionCard extends StatelessWidget {
  /// A suggestion titled [title].
  const SheenSuggestionCard({super.key, required this.title, this.subtitle, required this.onTap});

  /// The suggestion.
  final String title;

  /// A line under it, such as a count.
  final String? subtitle;

  /// Called when the card is tapped.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    return SheenPressable(
      onTap: onTap,
      semanticLabel: subtitle == null ? title : '$title, $subtitle',
      child: SheenCard(
        radius: 20,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: ExcludeSemantics(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: t.type
                            .sized(t.type.body, 16)
                            .copyWith(fontWeight: FontWeight.w600, color: t.colors.text),
                      ),
                      if (subtitle != null)
                        Text(subtitle!, style: t.type.footnote.copyWith(color: t.colors.textSecondary)),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                SheenIcon(SheenIcons.chevron, size: 18, stroke: 2, color: t.colors.textTertiary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A wait the user can see, such as "Checking live prices": a glass capsule with a spinner and a label, announced to
/// screen readers as a live region.
///
/// {@category Feedback}
class SheenProgressCapsule extends StatelessWidget {
  /// A capsule showing [label].
  const SheenProgressCapsule({super.key, required this.label, this.compact = false});

  /// What is happening.
  final String label;

  /// Uses the small form.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    return Semantics(
      liveRegion: true,
      label: label,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: compact ? 38 : 48),
        child: SheenGlass(
          child: Padding(
            padding: EdgeInsetsDirectional.only(start: 14, end: compact ? 14 : 18),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SheenSpinner(
                  size: compact ? 16 : 20,
                  stroke: compact ? 2 : 2.5,
                  color: t.colors.accentText,
                  trackColor: t.colors.text.withValues(alpha: .18),
                ),
                SizedBox(width: compact ? 8 : 10),
                Flexible(
                  child: Text(
                    label,
                    style: (compact ? t.type.footnote : t.type.subhead).copyWith(
                      fontWeight: FontWeight.w600,
                      color: t.colors.text,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
