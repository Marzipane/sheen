import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

/// The corner radius of a skeleton block that keeps no shape of its own: a line of text, a pill, a button.
const double _blockRadius = 7;

/// The lowest opacity of the blocks' pulse ([SheenMotion.pulse]), half way through it.
const double _pulseLow = .55;

/// How a [SheenSkeletonBlock] sizes its block inside a [SheenSkeletonScope].
///
/// {@category Feedback}
enum SheenSkeletonFit {
  /// The block takes its child's own box, such as a pill or a button.
  child,

  /// The block takes the full width it is given at its child's height, as a line of text in a column.
  width,
}

/// Turns the sheen widgets under it into a skeleton of themselves while their content loads: build the page you will
/// show, with placeholder content, inside the scope.
///
/// Each widget keeps its own geometry. A line of text in a [SheenListRow], a [SheenTileRow], a [SheenSectionLabel] or
/// a [SheenPage]'s large title and subtitle becomes a block in the track colour as wide as its column and as tall as
/// its line, with 7-point corners. So do a [SheenTextField]'s label over its box and its error, a [SheenStatRow]'s
/// figures and a [SheenDayCalendar]'s weekday heads. A [SheenSectionNote] and a [SheenActionBanner]'s message become
/// one block as wide as their column and as tall as all their lines.
///
/// A [SheenStatusPill], a [SheenPrimaryButton], a [SheenSecondaryButton], a [SheenChip] of either size or with a glyph
/// alone, the box of a [SheenTextField] or a [SheenPasswordField] with its label above it, each
/// label and value of a [SheenKeyValueCard] (the values at the rows' end), a [SheenStatusHeader]'s title and
/// message, and a [SheenActionBanner]'s title and capsule action become blocks of their own size, with 7-point
/// corners.
///
/// Other parts keep their shape in the track colour and hide what they show: a row's glyph tile, a [SheenSwitch]'s
/// capsule, a [SheenAvatar]'s circle (each face and the count of a `SheenAvatarStack`), a [SheenCheckBox]'s box, a
/// [SheenStarInput]'s stars, a [SheenPhotoCard], a [SheenStatusHeader]'s tile or circle and a [SheenActionBanner]'s
/// circle. A [SheenActionBanner] keeps its card or note, hides a flat glyph in its room and leaves its text link drawn.
///
/// A [SheenStepsLine] draws each bar, dot and joining line in the track colour, each bar's label as a block as wide as
/// its bar and each dot's label as a block of its own size. A [SheenCodeField] draws each box as a block of its size
/// and corners and waits to take its focus. A [SheenEmptyState] of either form draws its circle, or a bare glyph's
/// room, as a round block and its title, message and action as blocks of their own size. A [SheenTextField] or a
/// [SheenPasswordField] with its label inside the box ([SheenFieldLook.inset]) keeps its box, fill and ring, and draws
/// its label, value and hint as blocks as wide as the box's text column. In a [SheenPage]'s bar, which otherwise stays
/// as it is, an empty [SheenPage.barTitle] or [SheenPage.barDetail] is a block at its line's height. A
/// [SheenChoiceGroup] draws its rows as skeleton rows with no check, or its cards with their ground, ring and empty
/// mark. A `SheenChatBubble` (in `package:sheen/social.dart`) keeps its ground, draws its text and time as blocks of
/// their own size and its react button as a round block, and takes no long press, double tap or react tap.
///
/// The blocks pulse down to 55 % opacity and back every [SheenMotion.pulse] (1.4 seconds), and hold still with Reduce
/// Motion.
///
/// A [SheenPage]'s bar, back button, trailing control and bottom bar stay as they are, and so does anything under a
/// [SheenSkeletonKeep]. A [SheenStatRow]'s labels and a [SheenDayCalendar]'s days stay drawn. The blocks and the
/// widgets named here take no taps or focus, and a screen reader hears [label] in place of the placeholder content.
///
/// ```dart
/// SheenSkeletonScope(
///   label: 'Loading',
///   child: SheenPage(title: 'Orders', children: [for (var i = 0; i < 3; i++) const SheenListRow(title: 'Order')]),
/// )
/// ```
///
/// {@category Feedback}
class SheenSkeletonScope extends StatefulWidget {
  /// A skeleton of [child], announced as [label].
  const SheenSkeletonScope({super.key, required this.label, required this.child});

  /// What a screen reader hears for the content that loads, such as "Loading".
  final String label;

  /// The page or part of it to draw as a skeleton.
  final Widget child;

  /// The pulse of the nearest scope, or null outside one or under a [SheenSkeletonKeep]. A widget that draws a
  /// skeleton of itself fades its blocks with it.
  static Animation<double>? pulseOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SkeletonData>()?.pulse;

  @override
  State<SheenSkeletonScope> createState() => _SkeletonScopeState();
}

class _SkeletonScopeState extends State<SheenSkeletonScope> with SingleTickerProviderStateMixin {
  // half a pulse down to _pulseLow, half back up, each on the pulse's curve
  late final AnimationController _controller = AnimationController(vsync: this, duration: SheenMotion.pulse ~/ 2);
  late final Animation<double> _opacity = Tween<double>(
    begin: 1,
    end: _pulseLow,
  ).animate(CurvedAnimation(parent: _controller, curve: SheenMotion.easeInOut));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (SheenMotion.reduced(context)) {
      _controller
        ..stop()
        ..value = 0;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: widget.label,
    child: _SkeletonData(pulse: _opacity, child: widget.child),
  );
}

/// Keeps its [child] as it is inside a [SheenSkeletonScope], such as the tabs over a list that loads.
///
/// {@category Feedback}
class SheenSkeletonKeep extends StatelessWidget {
  /// Keeps [child] as it is.
  const SheenSkeletonKeep({super.key, required this.child});

  /// What stays as it is.
  final Widget child;

  @override
  Widget build(BuildContext context) => _SkeletonData(pulse: null, child: child);
}

/// Inside a [SheenSkeletonScope], a block in the track colour in place of [child], which keeps its room but is not
/// drawn and takes no taps; outside one, [child] as it is. The sheen widgets the scope names use it for their text;
/// use it for your own content, such as a price under a list.
///
/// {@category Feedback}
class SheenSkeletonBlock extends StatelessWidget {
  /// A block in place of [child] while a [SheenSkeletonScope] is above it.
  const SheenSkeletonBlock({super.key, required this.child, this.fit = SheenSkeletonFit.child, this.shape});

  /// What the block stands for.
  final Widget child;

  /// The block's size: the child's own box, or the full width at the child's height.
  final SheenSkeletonFit fit;

  /// The block's shape; a rectangle with 7-point corners when null.
  final ShapeBorder? shape;

  @override
  Widget build(BuildContext context) {
    final pulse = SheenSkeletonScope.pulseOf(context);
    if (pulse == null) return child;
    final hidden = Visibility(
      visible: false,
      maintainSize: true,
      maintainAnimation: true,
      maintainState: true,
      child: child,
    );
    return FadeTransition(
      key: const ValueKey('sheen-skeleton-block'),
      opacity: pulse,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: context.sheen.colors.track,
          shape: shape ?? RoundedRectangleBorder(borderRadius: BorderRadius.circular(_blockRadius)),
        ),
        child: switch (fit) {
          SheenSkeletonFit.child => hidden,
          SheenSkeletonFit.width => SizedBox(width: double.infinity, child: hidden),
        },
      ),
    );
  }
}

/// How far in from the top and from the bottom of its box a line's block paints.
const double _lineInset = 3;

/// A line's block for lines stacked with no space between them, as a [SheenTileRow]'s caption, title and subtitle, a
/// [SheenListRow]'s title and subtitle, or a [SheenActionBanner]'s title and message: the rounded block of a skeleton,
/// 3 points in from the top and bottom of the line's box, so the lines read as lines, not one block. The box keeps its
/// place, so nothing moves when the content arrives.
///
/// {@category Feedback}
class SheenSkeletonLineShape extends ShapeBorder {
  /// The inset block of one line.
  const SheenSkeletonLineShape();

  static final _block = RoundedRectangleBorder(borderRadius: BorderRadius.circular(_blockRadius));

  /// The line's box less 3 points at the top and bottom; a box too short for that keeps its height.
  Rect _inset(Rect rect) => rect.height > 4 * _lineInset
      ? Rect.fromLTRB(rect.left, rect.top + _lineInset, rect.right, rect.bottom - _lineInset)
      : rect;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      _block.getInnerPath(_inset(rect), textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      _block.getOuterPath(_inset(rect), textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => this;
}

class _SkeletonData extends InheritedWidget {
  const _SkeletonData({required this.pulse, required super.child});

  final Animation<double>? pulse;

  @override
  bool updateShouldNotify(_SkeletonData old) => old.pulse != pulse;
}
