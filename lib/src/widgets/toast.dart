import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

/// A short message at the top of the screen, above every page, sheet and the keyboard: a glass capsule with a glyph in
/// the colour of its [SheenTone].
///
/// Screen readers hear it; a tap closes it; a new toast replaces the one shown. It stays for its [readingTime], and
/// while the app is inactive (a system alert over it) its time does not run.
///
/// An action, such as Retry, sits at the end as a small tonal button. Its tap closes the toast and then calls it. When
/// the message would not fit its four lines beside the action, or the action would take more than half the row, as at a
/// large text size, the action moves under the message. With a screen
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
  static bool show(
    BuildContext context,
    String message, {
    SheenTone tone = SheenTone.info,
    String? icon,
    Duration? duration,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    assert((actionLabel == null) == (onAction == null), 'SheenToast.show: give actionLabel and onAction together');
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null || !overlay.mounted || message.trim().isEmpty) return false;
    hide();
    final themes = InheritedTheme.capture(from: context, to: overlay.context);
    final act = onAction == null
        ? null
        : () {
            hide();
            onAction();
          };
    final entry = OverlayEntry(
      builder: (_) => themes.wrap(
        _SheenToastView(message: message, tone: tone, icon: icon, onTap: hide, actionLabel: actionLabel, onAction: act),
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

  /// Removes the toast shown, if any.
  static void hide() {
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

class _SheenToastView extends StatefulWidget {
  const _SheenToastView({
    required this.message,
    required this.tone,
    required this.icon,
    required this.onTap,
    required this.actionLabel,
    required this.onAction,
  });

  final String message;
  final SheenTone tone;
  final String? icon;
  final VoidCallback onTap;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  State<_SheenToastView> createState() => _SheenToastViewState();
}

class _SheenToastViewState extends State<_SheenToastView> with SingleTickerProviderStateMixin {
  late final AnimationController _in = AnimationController(vsync: this, duration: const Duration(milliseconds: 260))
    ..forward();

  @override
  void dispose() {
    _in.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    final mq = MediaQuery.of(context);
    // a wide window has its tabs at the top: the toast comes under them
    final top = mq.padding.top + 8 + (SheenLayout.isWide(mq.size.width) ? SheenTopTabBar.height + 8 : 0);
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
    final labelStyle = t.type.sized(t.type.headline, 14.5).copyWith(color: t.colors.text);
    final messageStyle = t.type.subhead.copyWith(fontWeight: FontWeight.w600, color: t.colors.text);
    // The action goes under the message when the message would not fit its lines beside the action, or the action
    // would take more than half of what the row leaves for both. Both are measured as the row would draw them.
    final direction = Directionality.of(context);
    final width = math.min(mq.size.width - 2 * SheenSpace.l, _maxWidth);
    final room = width - SheenSpace.l - _glyphSize - 3 * _gap;
    final actionWidth = label == null
        ? 0.0
        : _ToastAction.widthOf(label, base.merge(labelStyle), mq.textScaler, direction);
    final under =
        label != null &&
        (actionWidth > room / 2 ||
            !_fits(widget.message, base.merge(messageStyle), room - actionWidth, mq.textScaler, direction));
    final message = ExcludeSemantics(
      child: Text(widget.message, maxLines: _messageLines, overflow: TextOverflow.ellipsis, style: messageStyle),
    );
    final lead = [
      SheenIcon(glyph, size: _glyphSize, color: widget.tone.color(t.colors), stroke: 2.6),
      const SizedBox(width: _gap),
    ];
    return Positioned(
      left: SheenSpace.l,
      right: SheenSpace.l,
      top: top,
      // its own text style: the overlay may sit outside any SheenScope, where the app's error style would show
      child: DefaultTextStyle(
        style: base,
        child: Center(
          child: FadeTransition(
            opacity: curve,
            child: SlideTransition(
              position: Tween(begin: reduced ? Offset.zero : const Offset(0, -.4), end: Offset.zero).animate(curve),
              // with an action, the message stays one node and the action is a button of its own
              child: Semantics(
                container: true,
                button: true,
                label: widget.message,
                excludeSemantics: !hasAction,
                explicitChildNodes: hasAction,
                child: GestureDetector(
                  onTap: widget.onTap,
                  child: ConstrainedBox(
                    key: const ValueKey('sheen-toast'),
                    constraints: const BoxConstraints(maxWidth: _maxWidth),
                    child: SheenGlass(
                      // two rows would not fit a capsule's round ends: a toast with its action under the message is a
                      // card
                      shape: under
                          ? const RoundedRectangleBorder(
                              borderRadius: BorderRadius.all(Radius.circular(SheenRadius.card)),
                            )
                          : const StadiumBorder(),
                      // the action's capsule sits about one gap from the end, near concentric with the toast's
                      padding: EdgeInsetsDirectional.fromSTEB(
                        SheenSpace.l,
                        _gap,
                        hasAction ? _gap : SheenSpace.l,
                        _gap,
                      ),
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
                                Align(
                                  alignment: AlignmentDirectional.centerEnd,
                                  child: _ToastAction(label: label, style: labelStyle, onTap: widget.onAction),
                                ),
                              ],
                            )
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ...lead,
                                Flexible(child: message),
                                if (label != null) ...[
                                  const SizedBox(width: _gap),
                                  _ToastAction(label: label, style: labelStyle, onTap: widget.onAction),
                                ],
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

/// The toast's action: a small tonal capsule, 40 high and taller at large text sizes, in a tap area of at least
/// [SheenSpace.hit].
class _ToastAction extends StatelessWidget {
  const _ToastAction({required this.label, required this.style, required this.onTap});

  final String label;
  final TextStyle style;
  final VoidCallback? onTap;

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
        key: const ValueKey('sheen-toast-action'),
        onTap: onTap,
        semanticLabel: label,
        minSize: SheenSpace.hit,
        child: ExcludeSemantics(
          child: DecoratedBox(
            decoration: ShapeDecoration(shape: const StadiumBorder(), color: t.colors.fillTonal),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 40),
              child: Padding(
                padding: SheenButtonInset.toastAction,
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  // one line in the row; under the message, a label wider than the toast takes a second line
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
