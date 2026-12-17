import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

import 'capsule_action.dart';
import 'toast_reach.dart';

/// Where a [SheenToast] shows.
///
/// {@category Feedback}
enum SheenToastPlacement {
  /// At the top of the screen, 8 below the safe area, over a page's bar.
  top,

  /// Under a [SheenPage]'s bar ([SheenPage.barBottom]), 6 below it, so the bar's buttons stay in sight.
  belowBar,
}

/// How a [SheenToast] draws its edge.
///
/// {@category Feedback}
enum SheenToastEdge {
  /// The glass edge alone.
  plain,

  /// A 1.5-point ring of the toast's tone at 60 % inside the edge, such as round a toast that says something failed.
  ring,
}

/// How wide a [SheenToast] is.
///
/// {@category Feedback}
enum SheenToastWidth {
  /// A capsule as wide as its text, centred.
  content,

  /// A card across the page between its 16-point side insets, as sheen's web toasts are: 18-point corners, 12 above and
  /// below the text and 14 at the sides, the message filling the room after the glyph.
  fill,
}

/// What a [SheenToast] lies on.
///
/// {@category Feedback}
enum SheenToastGround {
  /// The theme's regular glass over the blurred page.
  glass,

  /// The sheet colour ([SheenColors.sheet]), opaque and with no blur, under a soft shadow 10 points down with a
  /// 30-point blur in black at 18 %, as sheen's web toasts draw: white in light and near black in dark.
  sheet,
}

/// The shadow of a [SheenToastGround.sheet] toast: 10 down with a 30 blur, in [SheenColors.floatShadow].
final BoxShadow _sheetShadow = SheenGlassStyle.cssShadow(0, 10, 30, SheenColors.floatShadow);

/// What a [SheenToast] does to the page it was shown from.
///
/// {@category Feedback}
enum SheenToastContent {
  /// The toast lies over the page, and what it covers stays under it until it closes.
  under,

  /// The page keeps its content clear of the toast. The [SheenPage] of the route the toast was shown from starts its
  /// content [SheenSpace.l] under the toast's bottom edge while the toast shows, and moves it back when the toast
  /// closes. A page whose content starts lower than that already keeps it where it is. The content moves as the toast
  /// comes in, on [SheenMotion.easeOut] over [SheenMotion.snappySettle], or in one step with Reduce Motion. Other
  /// pages, and a screen without a [SheenPage], lie under the toast as with [under].
  ///
  /// Only content at the top moves. A page scrolled down, or one with a focused text field, keeps what shows where it
  /// is, as a pull to refresh does: the room opens above the top, and the page shows it when scrolled back up. A page
  /// still coming in measures the toast again once its transition ends.
  clear,
}

/// The space between a page's bar and a toast placed under it ([SheenToastPlacement.belowBar]).
const double _belowBar = 6;

/// The corner radius of a [SheenToastWidth.fill] toast.
const double _fillRadius = SheenRadius.message;

/// The space at the sides, and above and below, of a [SheenToastWidth.fill] toast.
const double _fillSide = 14, _fillTop = 12;

/// The width of a [SheenToastEdge.ring].
const double _ringWidth = 1.5;

/// How much of the tone a [SheenToastEdge.ring] shows.
const double _ringAlpha = .6;

/// The label size of a toast's [SheenBannerAction.link] action, and the room at each side of its label.
const double _linkSize = 13, _linkSide = 8;

/// A short message at the top of the screen, above every page, sheet and the keyboard: a glass capsule with a glyph in
/// the colour of its [SheenTone].
///
/// Screen readers hear it; a tap closes it; a new toast replaces the one shown. It stays for its [readingTime], and
/// while the app is inactive (a system alert over it) its time does not run.
///
/// An action, such as Retry, sits at the end as a small tonal button, or as a text link with
/// [SheenBannerAction.link]. Its tap closes the toast and then calls it. When the message would not fit its four lines
/// beside the action, or the action would take more than half the row, as at a large text size, the action moves under
/// the message. With a screen
/// reader on, a toast with an action stays until it is tapped, so the reader can reach the action, and the reader
/// hears the message, the action and [SheenStrings.staysUntilTapped].
///
/// ```dart
/// SheenToast.show(context, 'Saved to your list', tone: SheenTone.success);
/// SheenToast.show(context, 'Not sent', tone: SheenTone.danger, actionLabel: 'Retry', onAction: send);
/// ```
///
/// {@category Feedback}
abstract final class SheenToast {
  static OverlayEntry? _entry;
  static Timer? _timer;
  static AppLifecycleListener? _lifecycle;

  /// Long enough to read: about a word a quarter second, 3 to 7 seconds.
  static Duration readingTime(String message) => Duration(milliseconds: (2000 + message.length * 45).clamp(3000, 7000));

  /// Shows [message] in the root overlay above [context]; false when there is no overlay or no message.
  ///
  /// [icon] replaces the tone's glyph; [duration] replaces the reading time. [actionLabel] adds an action button that
  /// calls [onAction] after it closes the toast, so [onAction] may show a toast of its own. Give [actionLabel] and
  /// [onAction] together, or neither.
  ///
  /// [placement] [SheenToastPlacement.belowBar] shows the toast under a page's bar rather than over it, [edge]
  /// [SheenToastEdge.ring] rings it in its tone, such as a failure in [SheenTone.danger], and [width]
  /// [SheenToastWidth.fill] spans it across the page as a card.
  ///
  /// [action] sets how the action shows. [SheenBannerAction.button], the default, draws a tonal capsule 40 high.
  /// [SheenBannerAction.link] draws a [SheenTextLink] with no fill: the label at 13 points, semibold, in
  /// [SheenColors.accentText], 8 at each side, in a tap area of at least [SheenSpace.hit], such as Undo after a list
  /// was cleared.
  ///
  /// [content] [SheenToastContent.clear] has the [SheenPage] that [context] sits in move its content clear of the
  /// toast while it shows, such as a page whose first block says what the toast is about. With
  /// [SheenToastContent.under], the default, the toast lies over the page.
  ///
  /// [ground] [SheenToastGround.sheet] lays the toast on the opaque sheet colour, as sheen's web toasts are, where
  /// [SheenToastGround.glass], the default, draws glass. Its edge, shape and size stay the same.
  static bool show(
    BuildContext context,
    String message, {
    SheenTone tone = SheenTone.info,
    String? icon,
    Duration? duration,
    String? actionLabel,
    VoidCallback? onAction,
    SheenToastPlacement placement = SheenToastPlacement.top,
    SheenToastEdge edge = SheenToastEdge.plain,
    SheenToastWidth width = SheenToastWidth.content,
    SheenBannerAction action = SheenBannerAction.button,
    SheenToastContent content = SheenToastContent.under,
    SheenToastGround ground = SheenToastGround.glass,
  }) {
    assert((actionLabel == null) == (onAction == null), 'SheenToast.show: give actionLabel and onAction together');
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null || !overlay.mounted || message.trim().isEmpty) return false;
    // the page keeps its content where it is until the new toast says where it ends, so it moves once
    _remove();
    final themes = InheritedTheme.capture(from: context, to: overlay.context);
    final act = onAction == null
        ? null
        : () {
            hide();
            onAction();
          };
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => themes.wrap(
        _SheenToastView(
          entry: entry,
          message: message,
          tone: tone,
          icon: icon,
          onTap: hide,
          actionLabel: actionLabel,
          onAction: act,
          placement: placement,
          edge: edge,
          width: width,
          action: action,
          content: content,
          ground: ground,
          shownFrom: context,
        ),
      ),
    );
    _entry = entry;
    overlay.insert(entry);
    // a screen reader needs time to reach an action: the toast then stays until it is tapped, and says so
    final waits = actionLabel != null && (MediaQuery.maybeAccessibleNavigationOf(context) ?? false);
    final direction = Directionality.maybeOf(context) ?? TextDirection.ltr;
    final heard = [message, ?actionLabel, if (waits) SheenStrings.of(context).staysUntilTapped].join('\n');
    SemanticsService.sendAnnouncement(View.of(context), heard, direction);
    void run() {
      _timer?.cancel();
      if (waits) return;
      _timer = Timer(duration ?? readingTime(message), hide);
    }

    _lifecycle = AppLifecycleListener(onInactive: () => _timer?.cancel(), onResume: run);
    final state = WidgetsBinding.instance.lifecycleState;
    if (state == null || state == AppLifecycleState.resumed) run();
    return true;
  }

  /// Removes the toast shown, if any; a page that kept its content clear of it moves the content back.
  static void hide() {
    ToastReach.shown.value = null;
    _remove();
  }

  /// Removes the toast shown, if any, and leaves the page's content where it is.
  static void _remove() {
    _timer?.cancel();
    _timer = null;
    _lifecycle?.dispose();
    _lifecycle = null;
    _entry?.remove();
    _entry = null;
  }
}

/// The toast's gap: between its glyph, message and action, and above and below them.
const double _gap = 10;

/// The toast's glyph, square.
const double _glyphSize = 16;

/// The toast's widest, on a tablet or a desktop window.
const double _maxWidth = 520;

/// The most lines the message shows.
const int _messageLines = 4;

/// Whether [message] fits its [_messageLines] in [width].
bool _fits(String message, TextStyle style, double width, TextScaler scaler, TextDirection direction) {
  if (width <= 0) return false;
  final painter = TextPainter(
    text: TextSpan(text: message, style: style),
    textDirection: direction,
    textScaler: scaler,
    maxLines: _messageLines,
  )..layout(maxWidth: width);
  final fits = !painter.didExceedMaxLines;
  painter.dispose();
  return fits;
}

/// The width of [text] set on one line in [style].
double _lineWidth(String text, TextStyle style, TextScaler scaler, TextDirection direction) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: direction,
    textScaler: scaler,
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

class _SheenToastView extends StatefulWidget {
  const _SheenToastView({
    required this.entry,
    required this.message,
    required this.tone,
    required this.icon,
    required this.onTap,
    required this.actionLabel,
    required this.onAction,
    required this.placement,
    required this.edge,
    required this.width,
    required this.action,
    required this.content,
    required this.ground,
    required this.shownFrom,
  });

  /// The overlay entry the toast shows in.
  final OverlayEntry entry;

  final String message;
  final SheenTone tone;
  final String? icon;
  final VoidCallback onTap;
  final String? actionLabel;
  final VoidCallback? onAction;
  final SheenToastPlacement placement;
  final SheenToastEdge edge;
  final SheenToastWidth width;
  final SheenBannerAction action;
  final SheenToastContent content;
  final SheenToastGround ground;

  /// The context the toast was shown from: the page of its route keeps its content clear of a
  /// [SheenToastContent.clear] toast. The toast keeps it without depending on anything above it, so showing a toast
  /// rebuilds nothing.
  final BuildContext shownFrom;

  @override
  State<_SheenToastView> createState() => _SheenToastViewState();
}

class _SheenToastViewState extends State<_SheenToastView> with SingleTickerProviderStateMixin {
  late final AnimationController _in = AnimationController(vsync: this, duration: const Duration(milliseconds: 260))
    ..forward();

  /// The toast's box where it rests, without its entrance's slide: its bottom edge is where the toast ends.
  final GlobalKey _box = GlobalKey();

  @override
  void dispose() {
    _in.dispose();
    super.dispose();
  }

  /// Tells the pages where a [SheenToastContent.clear] toast ends, after a frame laid it out; a toast that lies over the
  /// page tells them none does. A toast already replaced or hidden tells nothing.
  void _reached() {
    if (!mounted || SheenToast._entry != widget.entry) return;
    final box = _box.currentContext?.findRenderObject();
    ToastReach.shown.value = switch (widget.content) {
      SheenToastContent.clear when box is RenderBox && box.hasSize => (
        shownFrom: widget.shownFrom,
        entry: widget.entry,
        bottom: box.localToGlobal(Offset(0, box.size.height)).dy,
      ),
      _ => null,
    };
  }

  Widget _action(String label) => switch (widget.action) {
    SheenBannerAction.button => SheenCapsuleAction(
      label: label,
      onTap: widget.onAction,
      targetKey: const ValueKey('sheen-toast-action'),
    ),
    SheenBannerAction.link => SheenTextLink(
      key: const ValueKey('sheen-toast-action'),
      label: label,
      onPressed: widget.onAction,
      size: _linkSize,
      padding: const EdgeInsets.symmetric(horizontal: _linkSide),
    ),
  };

  /// The width the action takes for [label], measured as it draws: its text in [base] merged with its own style, and
  /// the room at its sides.
  double _actionWidth(SheenThemeData t, String label, TextStyle base, TextScaler scaler, TextDirection direction) =>
      switch (widget.action) {
        SheenBannerAction.button => SheenCapsuleAction.widthOf(
          label,
          base.merge(SheenCapsuleAction.styleOf(t)),
          scaler,
          direction,
        ),
        // as SheenTextLink sets its label; its tap area is never narrower than SheenSpace.hit
        SheenBannerAction.link => math.max(
          SheenSpace.hit,
          _lineWidth(label, base.merge(t.type.sized(t.type.headline, _linkSize)), scaler, direction) + 2 * _linkSide,
        ),
      };

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    final mq = MediaQuery.of(context);
    // a wide window has its tabs at the top: the toast comes under them
    final tabs = SheenLayout.isWide(mq.size.width) ? SheenTopTabBar.height + 8 : 0.0;
    final top =
        mq.padding.top +
        tabs +
        switch (widget.placement) {
          SheenToastPlacement.top => 8.0,
          SheenToastPlacement.belowBar => SheenPage.barBottom + _belowBar,
        };
    final glyph =
        widget.icon ??
        switch (widget.tone) {
          SheenTone.success => SheenIcons.check,
          SheenTone.danger => SheenIcons.xCircle,
          _ => SheenIcons.info,
        };
    final reduced = SheenMotion.reduced(context);
    final curve = CurvedAnimation(parent: _in, curve: SheenMotion.easeOut);
    final label = widget.actionLabel;
    final hasAction = label != null;
    final base = t.type.body.copyWith(color: t.colors.text);
    final messageStyle = t.type.subhead.copyWith(fontWeight: FontWeight.w600, color: t.colors.text);
    // The action goes under the message when the message would not fit its lines beside the action, or the action
    // would take more than half of what the row leaves for both. Both are measured as the row would draw them.
    final direction = Directionality.of(context);
    final fill = widget.width == SheenToastWidth.fill;
    final width = math.min(mq.size.width - 2 * SheenSpace.l, _maxWidth);
    // what the message and the action share: the toast less its side padding, the glyph and the gaps between them
    final room = fill ? width - 2 * _fillSide - _glyphSize - 2 * _gap : width - SheenSpace.l - _glyphSize - 3 * _gap;
    final actionWidth = label == null ? 0.0 : _actionWidth(t, label, base, mq.textScaler, direction);
    final under =
        label != null &&
        (actionWidth > room / 2 ||
            !_fits(widget.message, base.merge(messageStyle), room - actionWidth, mq.textScaler, direction));
    final message = ExcludeSemantics(
      child: Text(widget.message, maxLines: _messageLines, overflow: TextOverflow.ellipsis, style: messageStyle),
    );
    final toneColor = widget.tone.color(t.colors);
    final lead = [SheenIcon(glyph, size: _glyphSize, color: toneColor, stroke: 2.6), const SizedBox(width: _gap)];
    // two rows would not fit a capsule's round ends: a toast with its action under the message is a card
    final OutlinedBorder shape = fill
        ? const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(_fillRadius)))
        : under
        ? const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(SheenRadius.card)))
        : const StadiumBorder();
    // the action's capsule sits about one gap from the end of a capsule toast, near concentric with it
    final padding = fill
        ? const EdgeInsets.symmetric(horizontal: _fillSide, vertical: _fillTop)
        : EdgeInsetsDirectional.fromSTEB(SheenSpace.l, _gap, hasAction ? _gap : SheenSpace.l, _gap);
    Widget edged(Widget glass) => switch (widget.edge) {
      SheenToastEdge.plain => glass,
      // the ring sits inside the edge, over the glass
      SheenToastEdge.ring => DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: ShapeDecoration(
          shape: shape.copyWith(
            side: BorderSide(
              color: toneColor.withValues(alpha: _ringAlpha),
              width: _ringWidth,
              strokeAlign: BorderSide.strokeAlignInside,
            ),
          ),
        ),
        child: glass,
      ),
    };
    // where the toast ends, once this frame has laid it out
    WidgetsBinding.instance.addPostFrameCallback((_) => _reached());
    return Positioned(
      left: SheenSpace.l,
      right: SheenSpace.l,
      top: top,
      // its own text style: the overlay may sit outside any SheenScope, where the app's error style would show
      child: DefaultTextStyle(
        style: base,
        child: Center(
          key: _box,
          child: FadeTransition(
            opacity: curve,
            child: SlideTransition(
              position: Tween(begin: reduced ? Offset.zero : const Offset(0, -.4), end: Offset.zero).animate(curve),
              // with an action, the message stays one node and the action is a button of its own; without one, the
              // node excludes the GestureDetector, so it takes the tap itself and a screen reader hides the toast too
              child: Semantics(
                container: true,
                button: true,
                label: widget.message,
                excludeSemantics: !hasAction,
                explicitChildNodes: hasAction,
                onTap: hasAction ? null : widget.onTap,
                child: GestureDetector(
                  onTap: widget.onTap,
                  child: ConstrainedBox(
                    key: const ValueKey('sheen-toast'),
                    constraints: BoxConstraints(minWidth: fill ? width : 0, maxWidth: _maxWidth),
                    child: edged(
                      // the glass lies under the content, so its highlight never greys the message's first line
                      Stack(
                        children: [
                          Positioned.fill(
                            child: SheenGlass(
                              shape: shape,
                              style: switch (widget.ground) {
                                SheenToastGround.glass => null,
                                SheenToastGround.sheet => SheenGlassStyle.solid(
                                  color: t.colors.sheet,
                                ).copyWith(shadows: [_sheetShadow]),
                              },
                              child: const SizedBox.expand(),
                            ),
                          ),
                          Padding(
                            padding: padding,
                            child: under
                                ? Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      Row(
                                        children: [
                                          ...lead,
                                          Flexible(child: message),
                                        ],
                                      ),
                                      const SizedBox(height: _gap),
                                      Align(alignment: AlignmentDirectional.centerEnd, child: _action(label)),
                                    ],
                                  )
                                : Row(
                                    mainAxisSize: fill ? MainAxisSize.max : MainAxisSize.min,
                                    children: [
                                      ...lead,
                                      if (fill) Expanded(child: message) else Flexible(child: message),
                                      if (label != null) ...[const SizedBox(width: _gap), _action(label)],
                                    ],
                                  ),
                          ),
                        ],
                      ),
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
