import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

import '../foundation/motion.dart';
import '../foundation/space.dart';
import '../widgets/disabled.dart';

/// Whether the screen reader reads [SheenPressable.longPressHint] with a long-press action, as TalkBack does. VoiceOver
/// and the web offer no long-press action, so there [SheenPressable.longPressInstruction] is the hint read after the
/// label.
bool get _readsLongPressAction => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

/// Press feedback for anything tappable: 120 ms down to 0.97, then back on the press spring, so a tap answers within
/// the 100 ms people perceive as instant.
///
/// With Reduce Motion it dims instead of scaling. The hit area is at least 44 × 44 pt (Apple's Human Interface
/// Guidelines) even around a small glyph. It does not dim when disabled ([onTap] null): each widget draws its own
/// disabled look. Inside a [SheenDisabled] it is disabled whatever [onTap] says. With [holdDuration], [onLongPress]
/// waits that long, for an action a stray touch must not start.
///
/// ```dart
/// SheenPressable(onTap: open, semanticLabel: 'Open', child: const SheenIcon(SheenIcons.chev))
/// ```
///
/// {@category Motion}
class SheenPressable extends StatefulWidget {
  /// Press feedback around [child] (or what [builder] builds) that calls [onTap].
  const SheenPressable({
    super.key,
    required this.onTap,
    this.child,
    this.builder,
    this.semanticLabel,
    this.onLongPress,
    this.minSize = SheenSpace.hit,
    this.pressedScale = SheenMotion.pressScale,
    this.selected,
    this.holdDuration,
    this.longPressHint,
    this.longPressInstruction,
  }) : assert(child != null || builder != null, 'Give a child or a builder');

  /// Called on a tap; null disables the press.
  final VoidCallback? onTap;

  /// Called on a long press.
  final VoidCallback? onLongPress;

  /// How long the finger must stay down before [onLongPress] is called, longer than zero. Null, the default, keeps
  /// Flutter's long-press time ([kLongPressTimeout], 500 ms).
  ///
  /// With it set, a release before the time, a drag past the touch slop or a scroll that takes the pointer cancels
  /// the long press, and the press feedback ends when [onLongPress] is called. A screen reader gets a long-press action
  /// that calls [onLongPress] at once, and a tap action only when [onTap] is set.
  ///
  /// A new value while the finger is down ends that press: the feedback springs back and nothing fires, not at the old
  /// time and not at the new one. The next press waits for the new time.
  final Duration? holdDuration;

  /// What a long press does, in a few words that follow "Double-tap and hold to", such as 'delete'. TalkBack reads
  /// them with its long-press action. VoiceOver and the web have no long-press action, so on every platform but
  /// Android they read [longPressInstruction] after the label, or these words when that is null. Null, the default,
  /// keeps the platform's own words.
  final String? longPressHint;

  /// How to act on the long press, as a whole sentence, such as 'Double-tap and hold to delete': the hint VoiceOver
  /// and the web read after the label, since they have no long-press action. TalkBack reads [longPressHint] with its
  /// long-press action and never this. Null, the default, reads [longPressHint] there.
  final String? longPressInstruction;

  /// The content; give this or [builder].
  final Widget? child;

  /// Builds the content with the pressed state, for components whose look changes while held (a darker fill).
  final Widget Function(BuildContext context, bool pressed)? builder;

  /// What a screen reader says for this button; null keeps the content's own semantics.
  final String? semanticLabel;

  /// The smallest hit area, in points, on each side.
  final double minSize;

  /// The scale while pressed.
  final double pressedScale;

  /// For toggles and tabs: exposes the selected state to screen readers.
  final bool? selected;

  @override
  State<SheenPressable> createState() => _SheenPressableState();
}

class _SheenPressableState extends State<SheenPressable> with SingleTickerProviderStateMixin {
  // made in initState, so dispose finds it even when the first build failed
  late final AnimationController _scale;
  bool _down = false;
  bool _reduced = false;
  bool _live = true;
  bool _inDisabled = false;

  bool get _enabled => !_inDisabled && (widget.onTap != null || widget.onLongPress != null);

  @override
  void initState() {
    super.initState();
    _scale = AnimationController.unbounded(vsync: this, value: 1);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = SheenMotion.reduced(context);
    _inDisabled = SheenDisabled.within(context);
  }

  // The recognizer cancels its tap while this subtree is being torn down; no lookups or setState after deactivate.
  @override
  void deactivate() {
    _live = false;
    super.deactivate();
  }

  @override
  void activate() {
    super.activate();
    _live = true;
  }

  // A new holdDuration makes new recognizers (see build), and the old tap recognizer cancels its tap while the tree is
  // locked, where _pressUp can't set state. End the press here, so that cancel finds nothing left to end.
  @override
  void didUpdateWidget(SheenPressable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.holdDuration != widget.holdDuration && _down) {
      // build runs next, so no setState
      _down = false;
      _rise();
    }
  }

  /// The finger went down: the press starts its feedback. A disabled press starts none.
  void _pressDown() {
    if (!_live || _down || !_enabled) return;
    setState(() => _down = true);
    _sink();
  }

  /// The finger lifted or the tap was cancelled: the press ends its feedback, even one that turned disabled while the
  /// finger was down (loading, a SheenDisabled).
  void _pressUp() {
    if (!_live || !_down) return;
    setState(() => _down = false);
    _rise();
  }

  /// Moves the scale to the pressed state; with Reduce Motion the build dims instead.
  void _sink() {
    if (_reduced) return;
    _scale.animateTo(widget.pressedScale, duration: SheenMotion.pressDown, curve: SheenMotion.easeOut);
  }

  /// Springs the scale back to rest; with Reduce Motion the build ends the dimming instead.
  void _rise() {
    if (_reduced) return;
    _scale.animateWith(SpringSimulation(SheenMotion.press, _scale.value, 1, _scale.velocity));
  }

  @override
  void dispose() {
    _scale.dispose();
    super.dispose();
  }

  /// The gestures of a press with a [SheenPressable.holdDuration]: the tap drives the press feedback, as
  /// [GestureDetector] does, and the long press waits for [hold]. When the long press wins, the tap is cancelled, so
  /// the feedback ends as [SheenPressable.onLongPress] is called.
  Map<Type, GestureRecognizerFactory> _holdGestures(Duration hold) => {
    TapGestureRecognizer: GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
      () => TapGestureRecognizer(debugOwner: this),
      (tap) => tap
        ..onTapDown = ((_) => _pressDown())
        ..onTapUp = ((_) => _pressUp())
        ..onTapCancel = (() => _pressUp())
        ..onTap = _enabled ? widget.onTap : null,
    ),
    LongPressGestureRecognizer: GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
      () => LongPressGestureRecognizer(duration: hold, debugOwner: this),
      (long) => long.onLongPress = _enabled ? widget.onLongPress : null,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final hold = widget.holdDuration;
    assert(hold == null || hold > Duration.zero, 'A holdDuration must be longer than zero.');
    final reduced = _reduced;
    final hint = widget.longPressHint;
    final content = ConstrainedBox(
      constraints: BoxConstraints(minWidth: widget.minSize, minHeight: widget.minSize),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: AnimatedBuilder(
          animation: _scale,
          builder: (context, child) => Opacity(
            opacity: reduced && _down ? .6 : 1,
            child: Transform.scale(scale: reduced ? 1 : _scale.value, child: child),
          ),
          child: widget.builder?.call(context, _down) ?? widget.child,
        ),
      ),
    );
    // A node of its own: a scroll view or another merging parent would otherwise read the text next to it into this
    // button, and a screen reader could not reach it alone.
    return Semantics(
      container: true,
      button: true,
      enabled: _enabled,
      selected: widget.selected,
      label: widget.semanticLabel,
      onLongPressHint: hint,
      hint: _readsLongPressAction ? null : widget.longPressInstruction ?? hint,
      // With a hold this node carries the actions: its tap recognizer drives the feedback and offers no tap of its own.
      onTap: hold != null && _enabled ? widget.onTap : null,
      onLongPress: hold != null && _enabled ? widget.onLongPress : null,
      // Disabled, it still takes the tap, so a tappable parent does not get it, but offers a screen reader none.
      child: hold == null
          ? GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: !_enabled,
              onTapDown: (_) => _pressDown(),
              onTapUp: (_) => _pressUp(),
              onTapCancel: () => _pressUp(),
              onTap: _enabled ? widget.onTap : null,
              onLongPress: _enabled ? widget.onLongPress : null,
              child: content,
            )
          : RawGestureDetector(
              // a recognizer keeps the duration it was made with, so a new one makes new recognizers
              key: ValueKey(hold),
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              gestures: _holdGestures(hold),
              child: content,
            ),
    );
  }
}
