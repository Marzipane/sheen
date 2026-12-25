import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

import 'beside_or_under.dart';
import 'capsule_action.dart';

/// The corner radius of a [SheenActionBanner].
const double _radius = 18;

/// The corner radius of a [SheenBannerFill.tinted] note.
const double _tintedRadius = 16;

/// How much of the tone a [SheenBannerFill.tinted] note lays over the surface.
const double _tint = .16;

/// How much of the tone a [SheenBannerFill.alert] note lays over the surface.
const double _alertTint = .12;

/// The space above and below the text of a [SheenBannerFill.tinted] note.
const double _tintedInset = 10;

/// The space between the glyph and the text of a [SheenBannerFill.tinted] note.
const double _tintedGap = 10;

/// The title and message sizes of a [SheenBannerFill.tinted] note.
const double _tintedTitle = 14, _tintedMessage = 12.5;

/// The line height of a [SheenBannerFill.tinted] note's text, as sheen's web pages set it.
const double _tintedLine = 1.5;

/// How a [SheenActionBanner] fills its card.
///
/// {@category Feedback}
enum SheenBannerFill {
  /// A card of the page, as [SheenCard]: [SheenColors.surface] with the card's shadow in light, and inside a sheet
  /// ([SheenNested]) [SheenColors.surfaceMuted] with none.
  card,

  /// A note set into the page: flat [SheenColors.surfaceMuted] with no shadow, in both themes. With
  /// [SheenActionBanner.padding] null it keeps [SheenSpace.l] at the sides and [SheenSpace.ml] above and below.
  muted,

  /// A compact note in the banner's tone, such as a warning that the app is offline: the tone at 16 % over
  /// [SheenColors.surface], opaque and flat, with 16-point corners. With [SheenActionBanner.padding] null it keeps
  /// [SheenSpace.ml] at the sides and 10 above and below. The glyph sits 10 from the text, and the title and message
  /// set at 14 and 12.5 points with a 1.5 line height.
  tinted,

  /// A [muted] note in the banner's tone, such as a payment that failed: the tone at 12 % over [SheenColors.surface],
  /// opaque and flat, with a muted note's corners, space and text sizes.
  alert,
}

/// How a [SheenActionBanner] lines its glyph and its action link up with the text.
///
/// {@category Feedback}
enum SheenBannerAlign {
  /// Level with the top of the title, on its first line, at any text size. With [SheenBannerAction.button] the
  /// capsule stays under the text, or at the end ([SheenBannerActionPlacement.end]) its top lines up with the text's.
  top,

  /// Centred on the text, such as an alert about the page's state that has no action.
  center,
}

/// How a [SheenActionBanner] or a [SheenToast] offers its action.
///
/// {@category Feedback}
enum SheenBannerAction {
  /// A text link at the end of the banner: centred with a circled glyph, at the top with a flat one. In a toast
  /// ([SheenToast.show]'s `action`), a [SheenTextLink] with no fill in the accent text colour, where the capsule sits.
  link,

  /// A small tonal capsule under the text, at the start, [SheenSpace.s] below it: 40 high in a tap area of at least
  /// [SheenSpace.hit], as a toast's action. The glyph then centres on the text and the capsule, flat or circled;
  /// [SheenActionBanner.align] [SheenBannerAlign.top] keeps it level with the title. On a muted ground
  /// ([SheenBannerFill.muted], or a card in a sheet) the capsule takes [SheenColors.fillTonalOnMuted]. A toast's
  /// default. In a banner, [SheenActionBanner.actionPlacement] [SheenBannerActionPlacement.end] sets the capsule at the
  /// end, beside the text.
  button,
}

/// Where a [SheenActionBanner] sets its capsule action ([SheenBannerAction.button]).
///
/// {@category Feedback}
enum SheenBannerActionPlacement {
  /// Under the text, at the start, [SheenSpace.s] below it.
  under,

  /// At the end, beside the text, as sheen's web alert sets a small button: the banner's gap after the text, centred
  /// on it (with [SheenActionBanner.align] [SheenBannerAlign.top], its top level with the text's). The text takes the
  /// room the capsule leaves. When the capsule would take more than half of what it and the text share, as at a large
  /// text size, it moves under the text, at the end, [SheenSpace.s] below it.
  end,
}

/// How a [SheenActionBanner] draws its glyph.
///
/// {@category Feedback}
enum SheenBannerIcon {
  /// In a soft circle of the banner's tone, 36 across, centred on the text.
  circle,

  /// Alone, 18 across in the banner's tone, level with the top of the title, as a note's info glyph. The action link,
  /// if any, moves to the top as well. With [SheenBannerAction.button] the glyph centres on the text and the capsule,
  /// unless [SheenActionBanner.align] is [SheenBannerAlign.top].
  flat,
}

/// The colour of a [SheenActionBanner]'s glyph.
///
/// {@category Feedback}
enum SheenBannerIconColor {
  /// The banner's [SheenActionBanner.tone].
  tone,

  /// The text colour ([SheenColors.text]), as the title's: the glyph of a note whose words carry its meaning. A
  /// circled glyph's circle takes it too.
  text,
}

/// The colour of a [SheenActionBanner]'s message under its title.
///
/// {@category Feedback}
enum SheenBannerMessageColor {
  /// The secondary text colour ([SheenColors.textSecondary]), a quieter line under the title, as an offline note sets
  /// its detail.
  secondary,

  /// The text colour ([SheenColors.text]), as the title's: near-black in light and near-white in dark, as sheen's web
  /// alert sets its body under a title.
  text,
}

/// A banner in the flow of a page that tells about a change and offers one action: "Prices changed · Show".
///
/// A glyph in a soft circle of its [tone] (or flat, see [iconStyle]), a title, an optional message, and the action as
/// a text link at the end (or a small capsule under the text, see [action]), on a card (or a muted or tinted note,
/// see [fill]).
///
/// Without a [title] the banner is a one-line note: the [message] alone beside the glyph, in the text colour at the
/// note's message size, such as a hint under a list:
///
/// ```dart
/// SheenActionBanner(
///   icon: SheenIcons.info,
///   iconStyle: SheenBannerIcon.flat,
///   fill: SheenBannerFill.muted,
///   message: 'Times are in your local time.',
/// )
/// ```
///
/// {@category Feedback}
class SheenActionBanner extends StatelessWidget {
  /// A banner titled [title], or a note of [message] alone when [title] is null. It needs one of the two.
  const SheenActionBanner({
    super.key,
    required this.icon,
    this.title,
    this.message,
    this.tone = SheenTone.info,
    this.iconStyle = SheenBannerIcon.circle,
    this.iconColor = SheenBannerIconColor.tone,
    this.align,
    this.fill = SheenBannerFill.card,
    this.titleWeight,
    this.messageColor = SheenBannerMessageColor.secondary,
    this.padding,
    this.actionLabel,
    this.onAction,
    this.action = SheenBannerAction.link,
    this.actionPlacement = SheenBannerActionPlacement.under,
    this.onTap,
  }) : assert(title != null || message != null, 'A SheenActionBanner needs a title or a message.');

  /// The glyph ([SheenIcons]).
  final String icon;

  /// The space inside the card when given. When null: on a [SheenBannerFill.card], 14 at the start, 12 above and below
  /// and 10 at the end, where the action keeps its own tap area; on a [SheenBannerFill.muted] note, [SheenSpace.l] at
  /// the sides and [SheenSpace.ml] above and below, as on a [SheenBannerFill.alert] one; on a [SheenBannerFill.tinted]
  /// note, [SheenSpace.ml] at the sides and 10 above and below.
  final EdgeInsetsGeometry? padding;

  /// How the glyph is drawn: in a soft circle (the default) or flat. Flat also sets the action link at the top of the
  /// banner, level with the title, instead of centred.
  final SheenBannerIcon iconStyle;

  /// The colour of the glyph: the [tone] (the default) or the text colour. Only the glyph changes: the ground of a
  /// toned [fill] keeps the [tone].
  final SheenBannerIconColor iconColor;

  /// How the glyph and the action link line up with the text: [SheenBannerAlign.center] centres them, such as on an
  /// alert with a flat glyph and no action. Null keeps the look of [iconStyle] and [action]: centred with a circled
  /// glyph or a capsule action, at the top with a flat glyph.
  final SheenBannerAlign? align;

  /// What the banner sits on: a card of the page (the default), a flat muted note with no shadow, a compact note
  /// tinted in its [tone], or an alert, the muted note's size in its [tone].
  final SheenBannerFill fill;

  /// The title's weight, a [SheenWeight] such as [SheenWeight.bold] for a note's title; [SheenWeight.semibold] when
  /// null.
  final FontWeight? titleWeight;

  /// How the action shows: a text link at the end (the default) or a small capsule under the text.
  final SheenBannerAction action;

  /// Where the capsule action ([SheenBannerAction.button]) sits: under the text (the default) or at the end, beside
  /// the text ([SheenBannerActionPlacement.end]). A link action always sits at the end.
  final SheenBannerActionPlacement actionPlacement;

  /// What changed. When null the banner shows [message] alone.
  final String? title;

  /// More about it: under the [title] in the colour [messageColor] sets, the secondary text colour by default, or,
  /// without a title, the banner's one line in the text colour ([SheenType.footnote] at 13 points, 12.5 on a
  /// [SheenBannerFill.tinted] note).
  final String? message;

  /// The colour of the [message] under the [title]: [SheenBannerMessageColor.secondary] (the default) or the text
  /// colour, [SheenBannerMessageColor.text], for an alert whose body is as important as its title. Only the colour
  /// changes. A message without a title always takes the text colour.
  final SheenBannerMessageColor messageColor;

  /// The colour of the glyph (see [iconColor]) and of the ground of a [SheenBannerFill.tinted] or
  /// [SheenBannerFill.alert] note.
  final SheenTone tone;

  /// The action's label; no action when null.
  final String? actionLabel;

  /// Called by the action.
  final VoidCallback? onAction;

  /// Called when the banner itself is tapped.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    final color = tone.color(t.colors);
    final glyphColor = switch (iconColor) {
      SheenBannerIconColor.tone => color,
      SheenBannerIconColor.text => t.colors.text,
    };
    // Inside a SheenSkeletonScope the banner keeps its card or note, as sheen's web loading pages do: the title is a
    // block of its own size, the message one as wide as its column (each an inset line block when both show, so they
    // read as two lines), the circle keeps its shape in the track colour, a flat glyph is hidden in its room, and the
    // capsule action is a block of its size. The text link stays drawn. The banner takes no taps and says nothing.
    final skeleton = SheenSkeletonScope.pulseOf(context) != null;
    final glyph = switch (iconStyle) {
      SheenBannerIcon.circle => SheenSkeletonBlock(
        shape: const CircleBorder(),
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(color: glyphColor.withValues(alpha: .14), shape: BoxShape.circle),
          child: Center(child: SheenIcon(icon, size: 18, stroke: 2.2, color: glyphColor)),
        ),
      ),
      SheenBannerIcon.flat when skeleton => Visibility(
        visible: false,
        maintainSize: true,
        maintainAnimation: true,
        maintainState: true,
        child: SheenIcon(icon, size: 18, color: glyphColor),
      ),
      SheenBannerIcon.flat => SheenIcon(icon, size: 18, color: glyphColor),
    };
    final label = actionLabel;
    final capsule = label != null && action == SheenBannerAction.button;
    final under = capsule && actionPlacement == SheenBannerActionPlacement.under;
    final atEnd = capsule && actionPlacement == SheenBannerActionPlacement.end;
    final lineUp =
        align ?? (iconStyle == SheenBannerIcon.flat && !capsule ? SheenBannerAlign.top : SheenBannerAlign.center);
    // the title and the message stack with no space between them: as blocks they would touch
    final twoLines = title != null && message != null;
    final (titleStyle, messageStyle, gap) = switch (fill) {
      SheenBannerFill.tinted => (
        t.type.sized(t.type.subhead, _tintedTitle).copyWith(height: _tintedLine),
        t.type.sized(t.type.footnote, _tintedMessage).copyWith(height: _tintedLine),
        _tintedGap,
      ),
      SheenBannerFill.card ||
      SheenBannerFill.muted ||
      SheenBannerFill.alert => (t.type.subhead, t.type.footnote, SheenSpace.m),
    };
    final capsuleAction = capsule
        ? SheenCapsuleAction(
            label: label,
            onTap: onAction,
            // a note of any fill, or a card in a sheet, is not the page's surface: the plain tonal fill would vanish
            // on it
            fill: fill != SheenBannerFill.card || SheenNested.of(context) ? t.colors.fillTonalOnMuted : null,
          )
        : null;
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title case final title?) ...[
          SheenSkeletonBlock(
            shape: twoLines ? const SheenSkeletonLineShape() : null,
            child: Text(
              title,
              style: titleStyle.copyWith(color: t.colors.text, fontWeight: titleWeight ?? FontWeight.w600),
            ),
          ),
          if (message case final message?)
            SheenSkeletonBlock(
              fit: SheenSkeletonFit.width,
              shape: const SheenSkeletonLineShape(),
              child: Text(
                message,
                style: messageStyle.copyWith(
                  color: switch (messageColor) {
                    SheenBannerMessageColor.secondary => t.colors.textSecondary,
                    SheenBannerMessageColor.text => t.colors.text,
                  },
                ),
              ),
            ),
        ] else if (message case final message?)
          // a note of one line, as sheen's web alert sets it: the line carries the note, so it takes the text
          // colour
          SheenSkeletonBlock(
            fit: SheenSkeletonFit.width,
            child: Text(message, style: messageStyle.copyWith(color: t.colors.text)),
          ),
        if (capsuleAction != null && under) ...[const SizedBox(height: _capsuleGap), capsuleAction],
      ],
    );
    final content = Row(
      crossAxisAlignment: switch (lineUp) {
        SheenBannerAlign.top => CrossAxisAlignment.start,
        SheenBannerAlign.center => CrossAxisAlignment.center,
      },
      children: [
        glyph,
        SizedBox(width: gap),
        Expanded(
          child: atEnd
              // beside the text while the capsule takes at most half of what the two share, else under it at the end
              ? BesideOrUnder(
                  start: text,
                  end: capsuleAction!,
                  needs: 2 * math.max(SheenSpace.hit, _capsuleWidth(context, t, label)) + gap,
                  rest: BesideRest.start,
                  gap: gap,
                  stackGap: _capsuleGap,
                  align: switch (lineUp) {
                    SheenBannerAlign.top => BesideAlign.top,
                    SheenBannerAlign.center => BesideAlign.center,
                  },
                )
              : text,
        ),
        if (label != null && !capsule) ...[
          const SizedBox(width: SheenSpace.s),
          SheenTextLink(label: label, onPressed: onAction, size: 15),
        ],
      ],
    );
    Widget body = switch (fill) {
      SheenBannerFill.card => SheenCard(
        radius: _radius,
        padding: padding ?? const EdgeInsetsDirectional.fromSTEB(14, 12, 10, 12),
        child: content,
      ),
      SheenBannerFill.muted || SheenBannerFill.alert => Container(
        padding: padding ?? const EdgeInsets.symmetric(horizontal: SheenSpace.l, vertical: SheenSpace.ml),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: fill == SheenBannerFill.alert
              ? Color.alphaBlend(color.withValues(alpha: _alertTint), t.colors.surface)
              : t.colors.surfaceMuted,
          borderRadius: const BorderRadius.all(Radius.circular(_radius)),
        ),
        child: content,
      ),
      SheenBannerFill.tinted => Container(
        padding: padding ?? const EdgeInsets.symmetric(horizontal: SheenSpace.ml, vertical: _tintedInset),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Color.alphaBlend(color.withValues(alpha: _tint), t.colors.surface),
          borderRadius: const BorderRadius.all(Radius.circular(_tintedRadius)),
        ),
        child: content,
      ),
    };
    if (onTap != null) body = SheenPressable(onTap: onTap, pressedScale: .99, child: body);
    if (skeleton) body = IgnorePointer(child: ExcludeSemantics(child: body));
    return body;
  }
}

/// The space between a [SheenActionBanner]'s text and its capsule action under it: the capsule's tap area reaches
/// past it, so this leaves [SheenSpace.s] to the capsule itself.
const double _capsuleGap = SheenSpace.s - (SheenSpace.hit - SheenCapsuleAction.height) / 2;

/// The width of a [SheenActionBanner]'s capsule action labelled [label] on one line, measured as it draws.
double _capsuleWidth(BuildContext context, SheenThemeData t, String label) => SheenCapsuleAction.widthOf(
  label,
  DefaultTextStyle.of(context).style.merge(SheenCapsuleAction.styleOf(t)),
  MediaQuery.textScalerOf(context),
  Directionality.of(context),
);

/// The size of a [SheenStatusPill].
///
/// {@category Feedback}
enum SheenPillSize {
  /// [SheenType.caption]'s 12 points, semibold, with 4 above and below: about 23 high, the tone at 14 %.
  small,

  /// The pill of sheen's web pages: 26 high, [SheenType.footnote]'s 13 points in bold on a line of 1.5 centred in it,
  /// 10 at the sides and the tone at 16 %, such as the state of a booking in a list row. A larger text size grows the
  /// pill with the text, and a wrapped label keeps one line's space above and below it.
  medium,
}

/// The height of a [SheenPillSize.medium] pill.
const double _pillHeight = 26;

/// The line height of a [SheenPillSize.medium] pill's label, a multiple of its size: the 1.5 that sheen's web pages
/// set their text in (`.sheen`'s `17px/1.5`) and the web pill's label takes.
const double _pillLineHeight = 1.5;

/// The space at the sides of a status pill, and above and below a [SheenPillSize.small] one's label.
const double _pillSide = 10, _pillTop = 4;

/// The space between a status pill's glyph and its label.
const double _pillGlyphGap = 5;

/// How much of its tone a [SheenPillSize.medium] pill lays down.
const double _pillTint = .16;

/// A small capsule that names a state, such as "Confirmed" or "Pending", in the colour of its [tone].
///
/// The pill takes its label's width. Given less than that, such as under a list row's text at the largest text sizes,
/// it wraps the label over more lines and grows taller.
///
/// {@category Feedback}
class SheenStatusPill extends StatelessWidget {
  /// A pill showing [label].
  const SheenStatusPill({
    super.key,
    required this.label,
    this.tone = SheenTone.neutral,
    this.icon,
    this.size = SheenPillSize.small,
  });

  /// The state.
  final String label;

  /// The colour.
  final SheenTone tone;

  /// A glyph before the label.
  final String? icon;

  /// The small pill (the default) or the 26-point [SheenPillSize.medium] one.
  final SheenPillSize size;

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    final color = tone.color(t.colors);
    final medium = size == SheenPillSize.medium;
    final style = medium
        ? t.type.footnote.copyWith(
            color: color,
            fontWeight: SheenWeight.bold,
            height: _pillLineHeight,
            leadingDistribution: TextLeadingDistribution.even,
          )
        : t.type.caption.copyWith(color: color, fontWeight: FontWeight.w600);
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          SheenIcon(icon!, size: 13, stroke: 2.4, color: color),
          const SizedBox(width: _pillGlyphGap),
        ],
        // a pill given less width than its label, such as under a list row's text at the largest text sizes, wraps
        // the label over more lines and grows taller, as the label of sheen's web pill wraps in a narrow column
        Flexible(child: Text(label, style: style)),
      ],
    );
    // inside a SheenSkeletonScope, a block of the pill's size
    return SheenSkeletonBlock(
      child: DecoratedBox(
        decoration: ShapeDecoration(
          shape: const StadiumBorder(),
          color: color.withValues(alpha: medium ? _pillTint : .14),
        ),
        child: medium
            // 26 high at the usual text size, its label's line centred; a larger text size grows it instead of
            // clipping the label, and a label over more lines keeps the one line's space above and below it
            ? ConstrainedBox(
                constraints: const BoxConstraints(minHeight: _pillHeight),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: _pillSide, vertical: _mediumSpace(context, style)),
                  child: Center(widthFactor: 1, heightFactor: 1, child: row),
                ),
              )
            : Padding(
                padding: const EdgeInsets.symmetric(horizontal: _pillSide, vertical: _pillTop),
                child: row,
              ),
      ),
    );
  }
}

/// The space above and below a [SheenPillSize.medium] pill's label: half of what the pill's 26 points, grown with the
/// text size, leave beside one line of the label in [style]. The line is measured, since the text engine rounds a
/// line's height to whole points. At the usual text size that keeps the pill 26 high, and a label over more lines
/// keeps the same space above and below it.
double _mediumSpace(BuildContext context, TextStyle style) {
  final scaler = MediaQuery.textScalerOf(context);
  final size = style.fontSize!;
  final ambient = DefaultTextStyle.of(context);
  // the label's Text lays its lines out with these
  final painter = TextPainter(
    text: TextSpan(style: ambient.style.merge(style)),
    textDirection: Directionality.of(context),
    textScaler: scaler,
    textHeightBehavior: ambient.textHeightBehavior ?? DefaultTextHeightBehavior.maybeOf(context),
  );
  final line = painter.preferredLineHeight;
  painter.dispose();
  final space = (_pillHeight * scaler.scale(size) / size - line) / 2;
  return space > 0 ? space : 0;
}
