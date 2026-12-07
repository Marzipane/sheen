import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

import 'chip_cell.dart';

/// How a [SheenChipRow] lays out chips that do not fit its width.
///
/// {@category Selection}
enum SheenChipLayout {
  /// One line that scrolls sideways, its edges fading where more chips wait.
  scroll,

  /// As many lines as the chips need, [SheenChipRow.spacing] apart across and down, from the start of the line; the
  /// row does not scroll and fades no edge. For a handful of choices that should all show, such as the options of a
  /// filter in a sheet.
  wrap,

  /// Equal cells, [SheenChipRow.columns] across, from the start of the line: each chip's capsule fills its cell and
  /// centres its label. The capsules sit [SheenChipRow.spacing] apart across and down. At the largest text sizes
  /// ([SheenType.isLargeText]) the grid takes one column fewer. For a set of like choices, such as start times.
  grid,
}

/// A row of chips that scrolls sideways and never wraps, its edges fading into the page only where more chips wait;
/// with [layout] [SheenChipLayout.wrap] the chips wrap onto more lines instead, and with [SheenChipLayout.grid] they
/// fill a grid of equal cells.
///
/// ```dart
/// SheenChipRow(children: [
///   SheenChip(label: 'Price', menu: true, selected: false, onTap: sort),
///   SheenChip(label: 'Free cancellation', selected: free, onTap: toggleFree),
/// ])
/// ```
///
/// {@category Selection}
class SheenChipRow extends StatefulWidget {
  /// A scrolling row of [children].
  const SheenChipRow({
    super.key,
    required this.children,
    this.spacing = 8,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
    this.fadeEdges = true,
    this.layout = SheenChipLayout.scroll,
    this.columns = 4,
  }) : assert(columns > 0, 'columns must be at least 1');

  /// The chips.
  final List<Widget> children;

  /// The space between chips, and between lines when they wrap. In a [SheenChipLayout.grid] it is the space between
  /// the capsules, across and down: a chip's 44-point box already holds 4 above and 4 below a regular capsule
  /// ([SheenControlSize.chip]), so the rows' boxes sit that much closer.
  final double spacing;

  /// One scrolling line (the default), as many lines as the chips need, or a grid of equal cells.
  final SheenChipLayout layout;

  /// The cells across a [SheenChipLayout.grid]: 4 by default, one fewer at the largest text sizes, and never fewer
  /// than one. The other layouts ignore it.
  final int columns;

  /// The space before the first chip and after the last.
  final EdgeInsetsGeometry padding;

  /// Fades the edges where more chips wait into the page background ([SheenEdgeFade]); turn it off over a photo.
  final bool fadeEdges;

  @override
  State<SheenChipRow> createState() => _SheenChipRowState();
}

class _SheenChipRowState extends State<SheenChipRow> {
  /// Room around the chips for their soft shadows.
  static const EdgeInsets _shadowRoom = EdgeInsets.fromLTRB(16, 16, 16, 32);

  /// How far a chip's box reaches past a regular capsule, above and below together.
  static const double _chipBoxRoom = SheenSpace.hit - SheenControlSize.chip;

  bool _before = false, _after = false;

  bool _onMetrics(ScrollMetrics m) {
    final before = m.extentBefore > .5, after = m.extentAfter > .5;
    if (before != _before || after != _after) {
      setState(() {
        _before = before;
        _after = after;
      });
    }
    return false;
  }

  /// The chips in rows of equal cells, [SheenChipRow.columns] across or one fewer at the largest text sizes.
  Widget _grid(BuildContext context) {
    final large = SheenType.isLargeText(MediaQuery.textScalerOf(context));
    final across = math.max(1, large ? widget.columns - 1 : widget.columns);
    // the capsules sit [spacing] apart down too: the boxes of two rows already keep the room around their capsules
    final down = math.max(0.0, widget.spacing - _chipBoxRoom);
    final cells = widget.children;
    return Padding(
      padding: widget.padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var first = 0; first < cells.length; first += across) ...[
            if (first > 0) SizedBox(height: down),
            Row(
              children: [
                for (var i = first; i < first + across; i++) ...[
                  if (i > first) SizedBox(width: widget.spacing),
                  Expanded(child: i < cells.length ? SheenChipCellScope(child: cells[i]) : const SizedBox.shrink()),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.layout == SheenChipLayout.grid) return _grid(context);
    if (widget.layout == SheenChipLayout.wrap) {
      return Padding(
        padding: widget.padding,
        // centred on each line, so a chip that lays out at its drawn size (a glyph alone) lines up with the others
        child: Wrap(
          spacing: widget.spacing,
          runSpacing: widget.spacing,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: widget.children,
        ),
      );
    }
    // the scroll view reports its extents once laid out, then on every scroll
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (n) => _onMetrics(n.metrics),
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) => _onMetrics(n.metrics),
        child: ClipRect(
          clipper: const _SideClipper(_shadowRoom),
          child: SheenEdgeFade(
            start: widget.fadeEdges && _before,
            end: widget.fadeEdges && _after,
            overhang: _shadowRoom,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              // the clip below leaves room for the chips' soft shadows; a plain clip would cut them into a band
              clipBehavior: Clip.none,
              padding: widget.padding,
              child: Row(
                children: [
                  for (final (i, c) in widget.children.indexed) ...[if (i > 0) SizedBox(width: widget.spacing), c],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Clips the row with [room] around it for shadows.
class _SideClipper extends CustomClipper<Rect> {
  const _SideClipper(this.room);

  final EdgeInsets room;

  @override
  Rect getClip(Size size) => Rect.fromLTRB(-room.left, -room.top, size.width + room.right, size.height + room.bottom);

  @override
  bool shouldReclip(_SideClipper old) => old.room != room;
}

/// Fades the [start] and [end] edges of a horizontal [child] into [color] over [width] points, to say that it scrolls
/// on. Use it around any sideways list on a plain background; [SheenChipRow] does.
///
/// The fade is a gradient of the background colour laid over the edges, not a mask: a mask does not fade backdrop blurs,
/// so glass at the edge would end in a hard line. Over a photo, where no single colour fades well, leave it out.
///
/// {@category Layout}
class SheenEdgeFade extends StatelessWidget {
  /// Fades the chosen edges of [child].
  const SheenEdgeFade({
    super.key,
    required this.child,
    this.start = false,
    this.end = true,
    this.width = 24,
    this.color,
    this.overhang = EdgeInsets.zero,
  });

  /// The content, usually a horizontal scroll view.
  final Widget child;

  /// Fades the leading edge.
  final bool start;

  /// Fades the trailing edge.
  final bool end;

  /// The width of each fade.
  final double width;

  /// The colour the edges fade into; the theme's background when null.
  final Color? color;

  /// How far around [child] the fades reach, to cover shadows that fall outside it (the left value is used for both
  /// sides).
  final EdgeInsets overhang;

  @override
  Widget build(BuildContext context) {
    if (!start && !end) return child;
    final c = color ?? context.sheen.colors.background;
    // past the child's sides (the overhang) the fade is solid, so content scrolled out stays hidden
    final side = overhang.left;
    final solid = side / (side + width);
    Widget edge(bool atStart) => PositionedDirectional(
      start: atStart ? -side : null,
      end: atStart ? null : -side,
      top: -overhang.top,
      bottom: -overhang.bottom,
      width: width + side,
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: atStart ? AlignmentDirectional.centerStart : AlignmentDirectional.centerEnd,
              end: atStart ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
              colors: [c, c, c.withValues(alpha: 0)],
              stops: [0, solid, 1],
            ),
          ),
        ),
      ),
    );
    return Stack(clipBehavior: Clip.none, children: [child, if (start) edge(true), if (end) edge(false)]);
  }
}
