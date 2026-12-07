import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

/// The side of a [SheenStatusHero.tile].
const double _tileSize = 96;

/// The corner radius of a [SheenStatusHero.tile].
const double _tileRadius = 30;

/// The glyph size on a [SheenStatusHero.tile].
const double _tileGlyph = 44;

/// How much of the tone a [SheenStatusHero.tile] lays down.
const double _tileTint = .12;

/// The side of a [SheenStatusHero.circle].
const double _circleSize = 72;

/// The glyph size in a [SheenStatusHero.circle].
const double _circleGlyph = 32;

/// How much of the tone a [SheenStatusHero.circle] lays down.
const double _circleTint = .14;

/// The space between a [SheenStatusHero.circle] and the title, and between the title and the message under it.
const double _circleToTitle = 20, _circleToMessage = 10;

/// The widest a [SheenStatusHeader]'s message sets, in advances of the figure zero of its style: CSS's `30ch`, so the
/// cap follows the font and the text size as the web's does.
const int _messageMaxZeros = 30;

/// How a [SheenStatusScreen] or a [SheenStatusHeader] draws its glyph, and spaces the title and message under it.
///
/// {@category Feedback}
enum SheenStatusHero {
  /// A soft circle of the screen's tone, 72 across with a 32-point glyph; 20 to the title and 10 from the title to
  /// the message.
  circle,

  /// A tile with 30-point corners, 96 across with a 44-point glyph, tinted with 12 % of the tone (of the accent itself
  /// for [SheenTone.info]); 12 between the tile, the title and the message.
  tile,
}

/// Where a [SheenStatusScreen] puts its primary action.
///
/// {@category Feedback}
enum SheenPrimaryPlacement {
  /// A full-width button, [SheenControlSize.button] (48) high, at the end of the content, 12 over the secondary
  /// action.
  content,

  /// A [SheenActionBar] that floats at the bottom of the screen, as a [SheenPage]'s bottom bar, with the content
  /// scrolling under it. The secondary action stays at the end of the content.
  bar,
}

/// Where a [SheenStatusScreen] sets its glyph, title and message.
///
/// {@category Feedback}
enum SheenStatusPlacement {
  /// A little above the middle of the screen: the spare height goes two parts above the content and three below it.
  centered,

  /// At the top of the screen, with the spare height between the content and the actions. The glyph sits
  /// [SheenSpace.xxl] (24) under the screen's own 24-point top padding, so 48 under the top inset. With
  /// [SheenStatusScreen.aboveIcon] it sits 24 under the [SheenSpace.l] gap that follows that content, so 40 under the
  /// content itself.
  top,
}

/// The glyph, title and message that explain a state, as a block in the flow of a page: a request sent, a job
/// finished, an account closed.
///
/// A glyph on a tile of its [tone] (or in a circle, see [hero]), the [title] as the block's header and an optional
/// [message], centred in a column. A [SheenStatusScreen] draws the same block over its actions; put this one in a
/// [SheenPage]'s children when the page keeps its bar, its back button and content of its own under the block, such as
/// a list or stacked buttons.
///
/// With the default [padding] the block keeps 24 above it and 8 at its sides and below it. The tile is 96 across with
/// 30-point corners and a 44-point glyph, 12 over the [SheenType.title] title, which is 12 over the message. The message
/// sets in [SheenType.subhead] (15 points, 1.3 line height) in the secondary text colour, at most 30 widths of its
/// figure zero across, as CSS's `30ch`.
///
/// ```dart
/// SheenPage(
///   barTitle: 'Support',
///   children: [
///     SheenStatusHeader(icon: SheenIcons.check, title: 'Request sent', message: 'We reply within a day.'),
///   ],
/// )
/// ```
///
/// {@category Feedback}
class SheenStatusHeader extends StatelessWidget {
  /// A status block titled [title].
  const SheenStatusHeader({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.tone = SheenTone.info,
    this.hero = SheenStatusHero.tile,
    this.padding = pagePadding,
  });

  /// The space around the block on a page: [SheenSpace.xxl] (24) above, [SheenSpace.s] (8) at the sides and below.
  static const EdgeInsetsGeometry pagePadding = EdgeInsets.fromLTRB(
    SheenSpace.s,
    SheenSpace.xxl,
    SheenSpace.s,
    SheenSpace.s,
  );

  /// The glyph ([SheenIcons]).
  final String icon;

  /// What the state is, briefly. A screen reader hears it as a header.
  final String title;

  /// What it means and what to do; no message line when null.
  final String? message;

  /// The colour of the glyph and its tile or circle. [SheenTone.info] draws the glyph in the accent text colour on
  /// the accent at 12 %.
  final SheenTone tone;

  /// How the glyph is drawn: on a 96-point tile (the default) or in a 72-point circle.
  final SheenStatusHero hero;

  /// The space around the block; [pagePadding] by default.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    final color = tone.color(t.colors);
    final (glyph, toTitle, toMessage) = switch (hero) {
      SheenStatusHero.circle => (
        Container(
          width: _circleSize,
          height: _circleSize,
          decoration: BoxDecoration(
            color: color.withValues(alpha: _circleTint),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: SheenIcon(icon, size: _circleGlyph, stroke: 2, color: color),
          ),
        ),
        _circleToTitle,
        _circleToMessage,
      ),
      SheenStatusHero.tile => (
        Container(
          width: _tileSize,
          height: _tileSize,
          decoration: BoxDecoration(
            // an info tile tints with the accent itself, as the glyph tiles of sheen's web pages do
            color: (tone == SheenTone.info ? t.colors.accent : color).withValues(alpha: _tileTint),
            borderRadius: const BorderRadius.all(Radius.circular(_tileRadius)),
          ),
          child: Center(
            child: SheenIcon(icon, size: _tileGlyph, color: color),
          ),
        ),
        SheenSpace.m,
        SheenSpace.m,
      ),
    };
    final messageStyle = t.type.subhead.copyWith(color: t.colors.textSecondary);
    // inside a SheenSkeletonScope the tile or circle keeps its shape in the track colour and hides its glyph, and the
    // title and the message are blocks of their own size
    return Padding(
      padding: padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheenSkeletonBlock(
            shape: switch (hero) {
              SheenStatusHero.circle => const CircleBorder(),
              SheenStatusHero.tile => const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(_tileRadius)),
              ),
            },
            child: glyph,
          ),
          SizedBox(height: toTitle),
          SheenSkeletonBlock(
            child: Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: t.type.title.copyWith(color: t.colors.text),
              ),
            ),
          ),
          if (message case final message?) ...[
            SizedBox(height: toMessage),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: _messageMaxZeros * _zeroAdvance(context, messageStyle)),
              child: SheenSkeletonBlock(
                child: Text(message, textAlign: TextAlign.center, style: messageStyle),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The advance of the figure zero in [style] as a [Text] here sets it, at the ambient text size: CSS's `ch` unit.
double _zeroAdvance(BuildContext context, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: '0', style: DefaultTextStyle.of(context).style.merge(style).copyWith(letterSpacing: 0)),
    textDirection: TextDirection.ltr,
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  final advance = painter.width;
  painter.dispose();
  return advance;
}

/// The space between a [SheenStatusScreen]'s message and its details, unless [SheenStatusScreen.detailsGap] says.
const double _detailsGap = 18;

/// The space a [SheenStatusPlacement.top] screen adds over its glyph: under the screen's top padding, or under the
/// gap that follows [SheenStatusScreen.aboveIcon].
const double _topGap = SheenSpace.xxl;

/// A whole screen that explains a state the app is in: offline, under maintenance, an update needed, a section
/// closed, a booking confirmed.
///
/// A glyph in a soft circle of its [tone] (or on a tile, see [hero]), a title, the [message], optional [details], and
/// up to two actions at the bottom (the primary one may float in a bar, see [primaryPlacement]). Content [aboveIcon],
/// such as an offline banner, sits at the top. The glyph and text sit a little above the middle, or at the top with
/// [placement] [SheenStatusPlacement.top]. It scrolls when the text is large, so nothing is cut.
///
/// The glyph, title and message are a [SheenStatusHeader]: the message sets in [SheenType.subhead] (15 points, 1.3
/// line height), at most 30 widths of its figure zero across. The actions both span the screen, the primary one
/// [SheenControlSize.button] (48) high, 12 over the secondary one.
///
/// ```dart
/// SheenStatusScreen(
///   icon: SheenIcons.wrench,
///   tone: SheenTone.warning,
///   title: 'We are updating',
///   message: 'Back in a few minutes.',
///   primaryLabel: 'Try again',
///   onPrimary: retry,
/// )
/// ```
///
/// {@category Feedback}
class SheenStatusScreen extends StatelessWidget {
  /// A status screen titled [title].
  const SheenStatusScreen({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.tone = SheenTone.info,
    this.hero = SheenStatusHero.circle,
    this.placement = SheenStatusPlacement.centered,
    this.aboveIcon,
    this.details = const [],
    this.detailsGap = _detailsGap,
    this.primaryLabel,
    this.onPrimary,
    this.primaryLoading = false,
    this.primaryPlacement = SheenPrimaryPlacement.content,
    this.primaryVariant = SheenPrimaryVariant.glass,
    this.secondaryLabel,
    this.secondaryIcon,
    this.onSecondary,
  });

  /// The glyph ([SheenIcons]).
  final String icon;

  /// What the state is, briefly.
  final String title;

  /// What it means and what to do.
  final String message;

  /// The colour of the glyph and its circle or tile.
  final SheenTone tone;

  /// How the glyph is drawn: in a 72-point circle (the default) or on a 96-point tile.
  final SheenStatusHero hero;

  /// Where the glyph, title and message sit: a little above the middle (the default) or at the top.
  final SheenStatusPlacement placement;

  /// The space between the message and the [details], such as [SheenSpace.xxl] under a [SheenStatusHero.tile]; 18
  /// by default.
  final double detailsGap;

  /// Content at the top of the screen, above the glyph, such as a banner that says the app is offline. It spans the
  /// page's side insets, and [SheenSpace.l] at least separates it from the glyph.
  final Widget? aboveIcon;

  /// More lines under the message, such as when a service is back.
  final List<Widget> details;

  /// The primary action's label; no button when null.
  final String? primaryLabel;

  /// Called by the primary action.
  final VoidCallback? onPrimary;

  /// Shows a spinner in the primary action and ignores taps.
  final bool primaryLoading;

  /// Where the primary action sits: a button at the end of the content (the default) or a bar that floats at the
  /// bottom of the screen.
  final SheenPrimaryPlacement primaryPlacement;

  /// The look of the primary action: accent glass (the default) or the calmer satin capsule, which also sets the
  /// bar's height ([SheenActionBar.variant]).
  final SheenPrimaryVariant primaryVariant;

  /// The secondary action's label; no button when null. The button spans the screen, under the primary one.
  final String? secondaryLabel;

  /// A glyph before the secondary label.
  final String? secondaryIcon;

  /// Called by the secondary action.
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    final pad = MediaQuery.paddingOf(context);
    final side = context.contentInset;
    final label = primaryLabel;
    final inBar = label != null && primaryPlacement == SheenPrimaryPlacement.bar;
    // the bar floats over the end of the content, which scrolls clear of it
    final bottom = pad.bottom + SheenSpace.l + (inBar ? SheenBottomBarSpace.bar : 0);
    // the glyph, the text and the actions sit 4 further in than the content above the glyph
    const inner = EdgeInsets.symmetric(horizontal: SheenSpace.xs);
    final above = aboveIcon == null
        ? null
        : Padding(
            padding: const EdgeInsets.only(bottom: SheenSpace.l),
            child: SizedBox(width: double.infinity, child: aboveIcon),
          );
    final content = Padding(
      padding: inner,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // the screen's own insets and gaps place the block, so it keeps none of a page's
          SheenStatusHeader(
            icon: icon,
            title: title,
            message: message,
            tone: tone,
            hero: hero,
            padding: EdgeInsets.zero,
          ),
          if (details.isNotEmpty) ...[
            SizedBox(height: detailsGap),
            DefaultTextStyle.merge(
              textAlign: TextAlign.center,
              style: t.type.headline.copyWith(color: t.colors.text),
              child: Column(children: details),
            ),
          ],
        ],
      ),
    );
    final actions = Padding(
      padding: inner,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (label != null && !inBar)
            SheenPrimaryButton(
              label: label,
              expand: true,
              height: SheenControlSize.button,
              loading: primaryLoading,
              onPressed: primaryLoading ? null : onPrimary,
              variant: primaryVariant,
            ),
          if (secondaryLabel != null) ...[
            const SizedBox(height: SheenSpace.m),
            SheenSecondaryButton(label: secondaryLabel!, icon: secondaryIcon, expand: true, onPressed: onSecondary),
          ],
        ],
      ),
    );
    final screen = LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(side, pad.top + 24, side, bottom),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight - pad.top - 24 - bottom),
          // No intrinsic measuring, so details can hold any widget that sizes itself, list rows included.
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: switch (placement) {
              // The empty boxes share the spare height: two gaps above the content and three below it keep the
              // content a little above the middle.
              SheenStatusPlacement.centered => [
                above ?? const SizedBox.shrink(),
                const SizedBox.shrink(),
                content,
                const SizedBox.shrink(),
                const SizedBox(height: SheenSpace.xxl),
                actions,
              ],
              // the content under the top, the spare height between it and the actions
              SheenStatusPlacement.top => [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ?above,
                    const SizedBox(height: _topGap),
                    content,
                  ],
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: SheenSpace.xxl),
                    actions,
                  ],
                ),
              ],
            },
          ),
        ),
      ),
    );
    return ColoredBox(
      color: t.colors.background,
      child: !inBar
          ? screen
          : Stack(
              // the screen fills the window, as it does without the bar
              fit: StackFit.expand,
              children: [
                SheenBottomBarSpace(height: SheenBottomBarSpace.bar, child: screen),
                SheenScrollEdge.bottom(height: pad.bottom + SheenBottomBarSpace.bar),
                PositionedDirectional(
                  start: side,
                  end: side,
                  bottom: pad.bottom + SheenSpace.l,
                  child: SheenActionBar(
                    actionLabel: label,
                    onAction: primaryLoading ? null : onPrimary,
                    loading: primaryLoading,
                    variant: primaryVariant,
                  ),
                ),
              ],
            ),
    );
  }
}
