import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

import '../travel/deal.dart';
import 'beside_or_under.dart' show textWidths;
import 'lead_beside.dart';

/// The corner radius of a glyph tile with [BoxShape.rectangle].
const double _tileRadius = 8;

/// The side of a glyph tile.
const double _tileSize = 30;

/// The space between a [SheenListRow]'s text and its [SheenListRow.below] widget.
const double _belowGap = 5;

/// How much room a [SheenListRow] gives its parts.
///
/// {@category Content}
enum SheenRowDensity {
  /// At least 50 high, 14 at the sides and 6 above and below, with 12 between the tile, the text, the value and the
  /// trailing widget or chevron. A one-line row with a glyph tile is 50 high.
  compact,

  /// At least 52 high, 16 at the sides and 12 above and below, with 12 between the tile, the text, the value and the
  /// trailing widget or chevron. A one-line row with a glyph tile is 54 high, as in a list of choices.
  medium,

  /// The list row of sheen's web pages: at least 52 high, 16 at the sides and 14 above and below, with 14 between the
  /// tile, the text, the value and the trailing widget or chevron. The title and the value set on the web row's line of
  /// 1.5, so a one-line row is about 54 high and one with a subtitle about 70, as the web row; one with a glyph tile is
  /// 58. At larger text sizes each of their lines keeps the room the 1.5 adds at the usual size, 3.4 points, and no
  /// more.
  comfortable,
}

/// The least height of a [SheenRowDensity.compact] row.
const double _compactHeight = 50;

/// The space at the sides of a [SheenRowDensity.compact] row.
const double _compactSide = 14;

/// The space above and below a [SheenRowDensity.compact] row's parts.
const double _compactTop = 6;

/// The space between a [SheenRowDensity.compact] row's parts.
const double _compactGap = 12;

/// The least height of a [SheenRowDensity.medium] row.
const double _mediumHeight = 52;

/// The space at the sides of a [SheenRowDensity.medium] row.
const double _mediumSide = SheenSpace.l;

/// The space above and below a [SheenRowDensity.medium] row's parts.
const double _mediumTop = SheenSpace.m;

/// The space between a [SheenRowDensity.medium] row's parts.
const double _mediumGap = SheenSpace.m;

/// The least height of a [SheenRowDensity.comfortable] row, as `.sheen-list-row` has it.
const double _comfortableHeight = 52;

/// The space at the sides of a [SheenRowDensity.comfortable] row.
const double _comfortableSide = 16;

/// The space above and below a [SheenRowDensity.comfortable] row's parts.
const double _comfortableTop = 14;

/// The space between a [SheenRowDensity.comfortable] row's parts.
const double _comfortableGap = 14;

/// The line height of a [SheenRowDensity.comfortable] row's title and value at the usual text size, a multiple of
/// their size: the 1.5 of the text of sheen's web pages (`.sheen`'s `17px/1.5`), which `.sheen-list-row` keeps.
const double _comfortableLine = 1.5;

/// The line of a [SheenRowDensity.comfortable] row's title and value in [body], at the context's text size: the web
/// row's [_comfortableLine] at the usual size. As the reader enlarges their text, the room that line adds over
/// [body]'s own (3.4 points at 17) stays as it is at the usual size, so a long title grows by its words and not by
/// the space between its lines, and the row keeps the size it had with [body]'s line, plus that room on each line.
TextStyle _comfortableLineOf(BuildContext context, TextStyle body) {
  final size = body.fontSize!;
  final own = body.height ?? _comfortableLine;
  final room = (_comfortableLine - own) * size;
  if (room <= 0) return const TextStyle();
  return TextStyle(height: own + room / MediaQuery.textScalerOf(context).scale(size));
}

/// Where a [SheenListRow] puts its [SheenListRow.value] and [SheenListRow.trailing] widget.
///
/// {@category Content}
enum SheenRowTrailingAlign {
  /// After the text, centred on the row, as a setting's value or a switch sits. A trailing widget replaces the
  /// chevron.
  center,

  /// At the end of the title's line, such as a status pill or a short value, with the subtitle running under the title
  /// and them. A tappable row keeps its chevron after them, centred on the row. The tile, the text, the value or
  /// trailing widget and the chevron sit 12 apart, and the subtitle 2 under the title's line, at either density.
  ///
  /// In a [SheenListGroup] narrower than 18 times its text size (the largest text sizes, narrow phones) every row
  /// with this alignment moves its value and trailing widget under its text, 5 below and at the start, side by side
  /// while both fit or a line each, the trailing widget 5 under the value; the chevron stays at the end. A row outside
  /// a group measures its own width.
  firstLine,
}

/// Whether a tappable [SheenListRow] ends with a chevron.
///
/// {@category Content}
enum SheenRowChevron {
  /// A chevron at the end, 16 points in the tertiary text colour, that mirrors in right-to-left text: the row opens a
  /// page. The default.
  shown,

  /// No chevron: the row ends on its text, its value or its trailing widget, as the rows of a list of messages do. The
  /// text takes the chevron's room.
  none,
}

/// The space between the parts of a [SheenRowTrailingAlign.firstLine] row, across: the tile, the text, the value or
/// trailing widget and the chevron.
const double _firstLineGap = SheenSpace.m;

/// The space between a [SheenRowTrailingAlign.firstLine] row's title line and its subtitle.
const double _firstLineRowGap = 2;

/// A list narrower than this many times its text size moves the value and trailing widget of its
/// [SheenRowTrailingAlign.firstLine] rows under their text.
const double _narrowEms = 18;

/// The width of the [SheenListGroup] around its rows.
class _ListWidth extends InheritedWidget {
  const _ListWidth({required this.width, required super.child});

  final double width;

  /// The width of the group around [context], or null outside a group.
  static double? of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_ListWidth>()?.width;

  @override
  bool updateShouldNotify(_ListWidth oldWidget) => width != oldWidget.width;
}

/// The glyph tile at the start of a [SheenListRow] and a [SheenTileRow]: [icon] on a 30-point tile of [color] with
/// 8-point corners, or round. With no [color] the tile is the accent and its glyph [SheenColors.onAccent]; on a tile
/// colour of the app's the glyph is [SheenTint.glyph]. A [glyph] colour wins over both. Inside a
/// [SheenSkeletonScope] the tile keeps its shape in the track colour and hides its glyph.
Widget _glyphTile(
  BuildContext context,
  String icon, {
  Color? color,
  Color? glyph,
  BoxShape shape = BoxShape.rectangle,
}) {
  final colors = context.sheen.colors;
  return SheenSkeletonBlock(
    shape: shape == BoxShape.rectangle
        ? RoundedRectangleBorder(borderRadius: BorderRadius.circular(_tileRadius))
        : const CircleBorder(),
    child: Container(
      width: _tileSize,
      height: _tileSize,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color ?? colors.accent,
        shape: shape,
        borderRadius: shape == BoxShape.rectangle ? BorderRadius.circular(_tileRadius) : null,
      ),
      child: SheenIcon(icon, size: 18, stroke: 2, color: glyph ?? (color == null ? colors.onAccent : SheenTint.glyph)),
    ),
  );
}

/// A row's [SheenListRow.leading] or [SheenTileRow.leading] widget in the glyph tile's place: screen readers skip it,
/// and inside a [SheenSkeletonScope] it becomes a block of its own size, round when [shape] is [BoxShape.circle] and
/// with the block's usual corners otherwise.
Widget _leadingSlot(Widget leading, {BoxShape shape = BoxShape.rectangle}) => ExcludeSemantics(
  child: SheenSkeletonBlock(shape: shape == BoxShape.circle ? const CircleBorder() : null, child: leading),
);

/// A line of a row's text, a block as wide as the text column inside a [SheenSkeletonScope]. A line stacked on another
/// with no space between them takes [shape] [SheenSkeletonLineShape], so the two blocks read apart.
Widget _line(Widget text, {ShapeBorder? shape}) =>
    SheenSkeletonBlock(fit: SheenSkeletonFit.width, shape: shape, child: text);

/// The alignment of a row's own texts: at the start of their column, also inside a [DefaultTextStyle] that centres
/// its text, such as a [SheenStatusScreen]'s details.
const TextAlign _textAlign = TextAlign.start;

/// What a [SheenTileRow] or a [SheenListRow] does with its trailing widget when the row runs short of room.
///
/// {@category Content}
enum SheenTrailingWrap {
  /// The widget stays at the end of the row, and the text narrows to make room.
  ///
  /// At the usual text size the leading widget stays beside the text unless the row is too narrow for it, the value
  /// and the trailing widget or chevron side by side with their gaps (about 120 points with a tile, a short value and
  /// a chevron): then it goes on a line of its own above the text, at the start. Once the reader enlarges their text, the leading widget goes on a line of its own above the text, at the start, when the line beside it
  /// can't hold the longest word of the title or subtitle together with what ends the first line: the value, unless
  /// it has gone under the title, and the trailing widget or chevron, with their gaps.
  inline,

  /// The widget stays at the end of the row while the text keeps 5.5 times the row's text size beside it (93.5 points
  /// at the default 17, about nine letters) and room for its longest word, so no word breaks inside. Narrower, as at
  /// the largest text sizes or on a narrow phone, it moves to a
  /// line of its own under the row, at the end and 6 below, and the text takes the room up to the row's end. The
  /// leading widget and the text stay centred on the first line. When the longest word of the title or subtitle would
  /// not fit beside the leading widget at all, the leading widget goes on a line of its own above the text, at the start, and the
  /// text takes the row's whole width; a word wider than that still breaks, at the reader's text size.
  wrap,
}

/// The head of a card that names one thing, such as a booking: a glyph tile at the start, as a [SheenListRow] has, or a
/// [leading] widget in its place, then a [caption], the [title] and a [subtitle] line, and an optional [trailing]
/// widget, such as a [SheenStatusPill]. All of it centres on the row. A card often holds a [SheenButtonRow] under it.
/// With [trailingWrap] [SheenTrailingWrap.wrap] the trailing widget moves under the row when the text runs short of
/// room.
///
/// ```dart
/// SheenCard(
///   padding: const EdgeInsets.all(SheenSpace.l),
///   child: Column(
///     crossAxisAlignment: CrossAxisAlignment.stretch,
///     children: [
///       const SheenTileRow(icon: SheenIcons.calendar, caption: 'Tomorrow', title: 'Team meeting', subtitle: '10:00 to 11:00'),
///       const SizedBox(height: SheenSpace.m),
///       SheenButtonRow(
///         children: [
///           SheenPrimaryButton(label: 'Open', expand: true, height: SheenControlSize.button, onPressed: open),
///         ],
///       ),
///     ],
///   ),
/// )
/// ```
///
/// {@category Content}
class SheenTileRow extends StatelessWidget {
  /// A row titled [title].
  const SheenTileRow({
    super.key,
    this.icon,
    this.leading,
    required this.title,
    this.iconColor,
    this.glyphColor,
    this.caption,
    this.subtitle,
    this.trailing,
    this.trailingWrap = SheenTrailingWrap.inline,
    this.leadingShape = BoxShape.rectangle,
  }) : assert((icon == null) != (leading == null), 'give either icon or leading');

  /// The glyph on the tile ([SheenIcons]); give it or [leading].
  final String? icon;

  /// A widget in the glyph tile's place, given instead of [icon], such as a `SheenAvatar` of
  /// [SheenAvatarSize.small] or a stack of them. At the tile's 30 points high the row keeps its height, and the text
  /// starts [SheenSpace.m] after it. Screen readers skip it; say what it shows in the [title] or the [caption].
  final Widget? leading;

  /// The shape the [leading] widget takes while it loads inside a [SheenSkeletonScope]: [BoxShape.rectangle], the
  /// default, a block with the skeleton's usual 7-point corners; [BoxShape.circle] a round block, for a round leading
  /// widget such as a `SheenAvatar`, as [SheenListRow.leadingShape] does. Outside a scope, or with an [icon], it
  /// changes nothing.
  final BoxShape leadingShape;

  /// The tile colour; [SheenColors.accent] when null.
  final Color? iconColor;

  /// The glyph's colour on the tile, such as [SheenColors.onColorFor] a light tile; when null, [SheenColors.onAccent]
  /// on the accent tile and [SheenTint.glyph] on an [iconColor].
  final Color? glyphColor;

  /// A small line over the title, such as when, in [SheenType.caption] and the secondary text colour.
  final String? caption;

  /// The title, in [SheenType.headline].
  final String title;

  /// A line under the title, in [SheenType.footnote] and the secondary text colour.
  final String? subtitle;

  /// A widget at the end, [SheenSpace.m] after the text, such as a [SheenStatusPill].
  final Widget? trailing;

  /// What the row does with its [trailing] widget when it runs short of room: [SheenTrailingWrap.inline], the
  /// default, keeps it at the end of the row; [SheenTrailingWrap.wrap] moves it under the row once the text would get
  /// less than 5.5 times the text size, or less than its longest word.
  final SheenTrailingWrap trailingWrap;

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    final muted = t.colors.textSecondary;
    // the three lines stack with no space between them, so each line's block paints inset from its box's top and bottom
    Widget line(String text, TextStyle style) => SheenSkeletonBlock(
      fit: SheenSkeletonFit.width,
      shape: const SheenSkeletonLineShape(),
      child: Text(text, textAlign: _textAlign, style: style),
    );
    final lead = icon == null
        ? _leadingSlot(leading!, shape: leadingShape)
        : _glyphTile(context, icon!, color: iconColor, glyph: glyphColor);
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (caption != null) line(caption!, t.type.caption.copyWith(color: muted)),
        line(title, t.type.headline.copyWith(color: t.colors.text)),
        if (subtitle != null) line(subtitle!, t.type.footnote.copyWith(color: muted)),
      ],
    );
    if (trailing case final end? when trailingWrap == SheenTrailingWrap.wrap) {
      return _WrapRow(
        leading: lead,
        text: text,
        trailing: end,
        minText: _wrapEms * MediaQuery.textScalerOf(context).scale(t.type.body.fontSize!),
        textDirection: Directionality.of(context),
      );
    }
    return Row(
      children: [
        lead,
        const SizedBox(width: SheenSpace.m),
        Expanded(child: text),
        if (trailing != null) ...[const SizedBox(width: SheenSpace.m), trailing!],
      ],
    );
  }
}

/// A [SheenTrailingWrap.wrap] row moves its trailing widget under the row when its text would get less than this many
/// times the row's text size, as `flex: 1 1 5.5em` on the text of sheen's web cards.
const double _wrapEms = 5.5;

/// The space between a [SheenTrailingWrap.wrap] row's first line and the trailing widget under it, the `row-gap` of
/// sheen's web cards.
const double _wrapGap = 6;

enum _WrapSlot { leading, text, trailing }

/// The leading widget, the text and the trailing widget of a [SheenTrailingWrap.wrap] row, laid out by
/// [_RenderWrapRow].
class _WrapRow extends SlottedMultiChildRenderObjectWidget<_WrapSlot, RenderBox> {
  const _WrapRow({
    required this.leading,
    required this.text,
    required this.trailing,
    required this.minText,
    required this.textDirection,
    this.leadingGap = SheenSpace.m,
    this.trailingGap = SheenSpace.m,
  });

  final Widget leading, text, trailing;

  /// The room between the leading widget and the text, and between the text and the trailing widget beside it.
  final double leadingGap, trailingGap;

  /// The least width the text keeps beside the trailing widget.
  final double minText;

  final TextDirection textDirection;

  @override
  Iterable<_WrapSlot> get slots => _WrapSlot.values;

  @override
  Widget childForSlot(_WrapSlot slot) => switch (slot) {
    _WrapSlot.leading => leading,
    _WrapSlot.text => text,
    _WrapSlot.trailing => trailing,
  };

  @override
  _RenderWrapRow createRenderObject(BuildContext context) =>
      _RenderWrapRow(minText, textDirection, leadingGap, trailingGap);

  @override
  void updateRenderObject(BuildContext context, _RenderWrapRow renderObject) => renderObject
    ..minText = minText
    ..textDirection = textDirection
    ..leadingGap = leadingGap
    ..trailingGap = trailingGap;
}

/// Where a [_RenderWrapRow] puts its parts, and the constraints of its text.
typedef _WrapLayout = ({Size size, Offset leading, Offset text, Offset trailing, BoxConstraints textConstraints});

/// A row of a leading widget, the text and a trailing widget, [SheenSpace.m] apart and centred on the row, as a [Row]
/// with the text [Expanded] lays them out. When the text would get less than [minText] beside the trailing widget,
/// the trailing widget moves to a line of its own, [_wrapGap] under the first line and at its end, and the text takes
/// the room up to the row's end.
class _RenderWrapRow extends RenderBox with SlottedContainerRenderObjectMixin<_WrapSlot, RenderBox> {
  _RenderWrapRow(this._minText, this._textDirection, this._leadingGap, this._trailingGap);

  double _leadingGap;
  set leadingGap(double value) {
    if (value == _leadingGap) return;
    _leadingGap = value;
    markNeedsLayout();
  }

  double _trailingGap;
  set trailingGap(double value) {
    if (value == _trailingGap) return;
    _trailingGap = value;
    markNeedsLayout();
  }

  double _minText;
  set minText(double value) {
    if (value == _minText) return;
    _minText = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  RenderBox get _leading => childForSlot(_WrapSlot.leading)!;
  RenderBox get _text => childForSlot(_WrapSlot.text)!;
  RenderBox get _trailing => childForSlot(_WrapSlot.trailing)!;

  /// Whether the trailing widget goes under the row when the text would have [beside] of room next to it: less than
  /// [minText], or less than the text's longest word, which would then break inside.
  bool _wraps(double beside) => beside < math.max(_minText, _text.getMinIntrinsicWidth(double.infinity));

  /// Where the parts go in a row [width] wide whose leading widget is [lead] wide and trailing widget [end] wide: the
  /// leading widget goes [above] the text when the text's longest word would not fit beside it, so the text takes the
  /// row's width; the trailing widget goes [under] the text when the text would run short beside it.
  ({bool above, bool under, double start, double textWidth}) _plan(double width, double lead, double end) {
    final above = leadGoesAbove(
      width: width,
      lead: lead,
      gap: _leadingGap,
      longestWord: _text.getMinIntrinsicWidth(double.infinity),
    );
    final start = above ? 0.0 : lead + _leadingGap;
    final beside = width - start - _trailingGap - end;
    final under = _wraps(beside);
    return (above: above, under: under, start: start, textWidth: math.max(0.0, under ? width - start : beside));
  }

  _WrapLayout _layout(BoxConstraints constraints, ChildLayouter layoutChild) {
    assert(constraints.hasBoundedWidth, 'a SheenTileRow needs a bounded width');
    final width = constraints.maxWidth;
    final loose = BoxConstraints(maxWidth: width, maxHeight: constraints.maxHeight);
    final lead = layoutChild(_leading, loose);
    final end = layoutChild(_trailing, loose);
    final plan = _plan(width, lead.width, end.width);
    final textConstraints = BoxConstraints.tightFor(width: plan.textWidth).enforce(loose);
    final text = layoutChild(_text, textConstraints);
    // the text's block starts under the leading widget when that sits above it
    final top = plan.above ? lead.height + _wrapGap : 0.0;
    final first = plan.above ? text.height : math.max(lead.height, text.height);
    final rest = plan.under ? first + _wrapGap + end.height : math.max(first, end.height);
    final size = constraints.constrain(Size(width, top + rest));
    // the first line is the text's block unless the trailing widget sits under it
    final line = plan.under ? first : rest;
    final rtl = _textDirection == TextDirection.rtl;
    double x(double start, double w) => rtl ? width - start - w : start;
    return (
      size: size,
      leading: Offset(x(0, lead.width), plan.above ? 0 : (line - lead.height) / 2),
      text: Offset(x(plan.start, plan.textWidth), top + (line - text.height) / 2),
      trailing: Offset(
        x(width - end.width, end.width),
        top + (plan.under ? first + _wrapGap : (line - end.height) / 2),
      ),
      textConstraints: textConstraints,
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => _layout(constraints, ChildLayoutHelper.dryLayoutChild).size;

  @override
  double? computeDryBaseline(BoxConstraints constraints, TextBaseline baseline) {
    final layout = _layout(constraints, ChildLayoutHelper.dryLayoutChild);
    final distance = _text.getDryBaseline(layout.textConstraints, baseline);
    return distance == null ? null : distance + layout.text.dy;
  }

  @override
  void performLayout() {
    final layout = _layout(constraints, ChildLayoutHelper.layoutChild);
    size = layout.size;
    (_leading.parentData! as BoxParentData).offset = layout.leading;
    (_text.parentData! as BoxParentData).offset = layout.text;
    (_trailing.parentData! as BoxParentData).offset = layout.trailing;
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final distance = _text.getDistanceToActualBaseline(baseline);
    return distance == null ? null : distance + (_text.parentData! as BoxParentData).offset.dy;
  }

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    _leading.getMinIntrinsicWidth(height) + _leadingGap + _text.getMinIntrinsicWidth(height),
    _trailing.getMinIntrinsicWidth(height),
  );

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _leading.getMaxIntrinsicWidth(height) +
      _leadingGap +
      _text.getMaxIntrinsicWidth(height) +
      _trailingGap +
      _trailing.getMaxIntrinsicWidth(height);

  double _intrinsicHeight(double width, double Function(RenderBox child, double width) height) {
    final lead = _leading.getMaxIntrinsicWidth(double.infinity);
    final end = _trailing.getMaxIntrinsicWidth(double.infinity);
    final plan = _plan(width, lead, end);
    final text = height(_text, plan.textWidth);
    final top = plan.above ? height(_leading, lead) + _wrapGap : 0.0;
    final first = plan.above ? text : math.max(height(_leading, lead), text);
    return top + (plan.under ? first + _wrapGap + height(_trailing, end) : math.max(first, height(_trailing, end)));
  }

  @override
  double computeMinIntrinsicHeight(double width) => _intrinsicHeight(width, (c, w) => c.getMinIntrinsicHeight(w));

  @override
  double computeMaxIntrinsicHeight(double width) => _intrinsicHeight(width, (c, w) => c.getMaxIntrinsicHeight(w));

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in children) {
      context.paintChild(child, offset + (child.parentData! as BoxParentData).offset);
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in children.toList().reversed) {
      final hit = result.addWithPaintOffset(
        offset: (child.parentData! as BoxParentData).offset,
        position: position,
        hitTest: (result, transformed) => child.hitTest(result, position: transformed),
      );
      if (hit) return true;
    }
    return false;
  }
}

/// Inset grouped rows, as in iOS Settings: one rounded group with hairline separators between the rows.
///
/// When the group is narrower than 18 times its text size (the largest text sizes, narrow phones), its rows with
/// [SheenRowTrailingAlign.firstLine] move their values and trailing widgets under their text, all of them together.
/// There a value and a trailing widget sit side by side while both fit the text's width; otherwise each takes a line,
/// the trailing widget 5 under the value. Each takes at most the text's width: a longer value wraps onto more lines,
/// and a [SheenStatusPill] wider than that wraps its label.
///
/// A row wrapped in a [SheenDisabled] dims the hairline above it with it.
///
/// ```dart
/// SheenListGroup(children: [
///   SheenListRow(title: 'Notifications', icon: SheenIcons.bell, iconColor: SheenTint.red, onTap: openNotifications),
///   SheenListRow(title: 'Language', value: 'English', onTap: openLanguage),
/// ])
/// ```
/// {@category Content}
class SheenListGroup extends StatelessWidget {
  /// A group of [children].
  const SheenListGroup({super.key, required this.children, this.color, this.shadow = SheenCardShadow.soft});

  /// The rows.
  final List<Widget> children;

  /// The group's ground; by default [SheenColors.surface] on the page (as cards) and [SheenColors.surfaceMuted] inside a sheet ([SheenNested]).
  final Color? color;

  /// The group's shadow in the light theme, as [SheenCard.shadow]: the card's soft shadow (the default), or
  /// [SheenCardShadow.none] for a flat group, as sheen's web pages set a grouped list.
  final SheenCardShadow shadow;

  @override
  Widget build(BuildContext context) {
    final sep = context.sheen.colors.separator;
    final hairline = SizedBox(height: .5, child: ColoredBox(color: sep));
    // SheenCard picks the level's surface (the surface on the page, the muted surface flat inside a sheet)
    final card = SheenCard(
      color: color,
      shadow: shadow,
      radius: 20,
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            // a SheenDisabled row dims the hairline above it, its top border on sheen's web pages
            if (i > 0)
              children[i] is SheenDisabled ? Opacity(opacity: SheenOpacity.disabled, child: hairline) : hairline,
            children[i],
          ],
        ],
      ),
    );
    // the rows learn the group's width, so they switch their layout as one list
    return LayoutBuilder(
      builder: (context, box) => _ListWidth(width: box.maxWidth, child: card),
    );
  }
}

/// One row of a [SheenListGroup]: an optional 30-point glyph tile in [iconColor] or a [leading] widget in its place,
/// the title with an optional [subtitle] and an optional [below] widget under it, an optional [value], then [trailing]
/// (a switch) or, for a tappable row, a chevron that mirrors in right-to-left text. At least 50 points high, or 52 with
/// [density] [SheenRowDensity.medium] or [SheenRowDensity.comfortable], which gives the parts the room of sheen's web
/// list rows. With
/// [trailingAlign] [SheenRowTrailingAlign.firstLine] the value or trailing widget ends the title's line instead.
///
/// A row with a [tone] is an action rather than a setting, such as Sign out in [SheenTone.danger]: its title takes the
/// tone's colour and it has no chevron. [chevron] [SheenRowChevron.none] leaves the chevron off any tappable row.
///
/// {@category Content}
class SheenListRow extends StatelessWidget {
  /// A row titled [title].
  const SheenListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.subtitleLeading,
    this.below,
    this.titleWeight,
    this.tone,
    this.icon,
    this.leading,
    this.iconColor,
    this.iconShape = BoxShape.rectangle,
    this.leadingShape = BoxShape.rectangle,
    this.glyphColor,
    this.value,
    this.wasValue,
    this.trailing,
    this.onTap,
    this.semanticLabel,
    this.density = SheenRowDensity.compact,
    this.trailingAlign = SheenRowTrailingAlign.center,
    this.valueFigures = SheenFigures.proportional,
    this.chevron = SheenRowChevron.shown,
    this.trailingWrap = SheenTrailingWrap.inline,
  }) : assert(icon == null || leading == null, 'give icon or leading, not both');

  /// The title.
  final String title;

  /// A second line under the title.
  final String? subtitle;

  /// A small widget at the start of the [subtitle]'s line, [SheenSpace.xs] before its text and centred on it, such
  /// as the faces of the people the row names (a `SheenAvatarStack` of [SheenAvatarSize.xs] faces). The subtitle then
  /// keeps to one line and ends in an ellipsis. Screen readers skip it; say what it shows in the [subtitle] or the
  /// [semanticLabel].
  final Widget? subtitleLeading;

  /// A widget under the title and [subtitle], at the start and 5 points below them, such as a [SheenStatusPill] that
  /// names the state of what the row shows. On a tappable row a screen reader hears it after the row's label.
  final Widget? below;

  /// The title's weight, a [SheenWeight] such as [SheenWeight.semibold] for rows that name things rather than settings;
  /// the body weight when null.
  final FontWeight? titleWeight;

  /// The tone of an action row, such as [SheenTone.danger] for Sign out: the title in the tone's colour, and no
  /// chevron. Null for a setting or a place to go.
  final SheenTone? tone;

  /// A glyph on a coloured tile at the start ([SheenIcons]).
  final String? icon;

  /// A widget in the glyph tile's place, given instead of [icon], such as a `SheenAvatar` of
  /// [SheenAvatarSize.small]. At the tile's 30 points high the row keeps the height and the text the place it has with
  /// a tile. Screen readers skip it; say what it shows in the [title] or the [semanticLabel].
  final Widget? leading;

  /// The tile colour; [SheenTint] has the usual ones.
  final Color? iconColor;

  /// The shape of the glyph tile: [BoxShape.rectangle], the default, rounds its corners by 8 points;
  /// [BoxShape.circle] draws it round, such as a done step's check in a list of steps.
  final BoxShape iconShape;

  /// The shape the [leading] widget takes while it loads inside a [SheenSkeletonScope]: [BoxShape.rectangle], the
  /// default, a block with the skeleton's usual 7-point corners; [BoxShape.circle] a round block, for a round leading
  /// widget such as a `SheenAvatar`. Outside a scope it changes nothing.
  final BoxShape leadingShape;

  /// The glyph's colour on the tile, such as [SheenColors.onColorFor] a light [iconColor]; when null,
  /// [SheenColors.onAccent] on the accent tile and [SheenTint.glyph] on an [iconColor].
  final Color? glyphColor;

  /// A value before the chevron, such as the current setting.
  final String? value;

  /// The figures of the [value]: [SheenFigures.proportional], the default, as the body text sets them, or
  /// [SheenFigures.tabular] for counts, times and amounts that should line up from row to row.
  final SheenFigures valueFigures;

  /// What a [trailing] widget does when the row runs short of room, as on a [SheenTileRow]:
  /// [SheenTrailingWrap.inline], the default, keeps it at the row's end and narrows the text;
  /// [SheenTrailingWrap.wrap] keeps it there while the text keeps 5.5 times the row's text size and its longest word
  /// beside it, and moves it
  /// under the text, at the end, otherwise, as at the largest text sizes, where a switch beside its title would leave
  /// the title room for a few letters a line. It applies to a row with a [trailing] widget and no [value] whose ends
  /// centre on the row ([SheenRowTrailingAlign.center]).
  final SheenTrailingWrap trailingWrap;

  /// On a deal, the usual [value] struck through under it, as a hotel room shows it ("AED 18,930").
  final String? wasValue;

  /// A widget at the end, such as a [SheenSwitch], which replaces the chevron; with [trailingAlign]
  /// [SheenRowTrailingAlign.firstLine], a widget at the end of the title's line, such as a [SheenStatusPill], and a
  /// tappable row keeps its chevron.
  final Widget? trailing;

  /// Called when the row is tapped; null makes the row static.
  final VoidCallback? onTap;

  /// What a screen reader says; the title, subtitle and value when null, and on a tappable row the label of a
  /// [SheenStatusPill] given as [trailing], after the value, wherever the pill sits. A [below] widget adds its own words
  /// after it.
  final String? semanticLabel;

  /// The row's height, padding and gaps: [SheenRowDensity.compact], the default, [SheenRowDensity.medium] or
  /// [SheenRowDensity.comfortable].
  final SheenRowDensity density;

  /// Where the [value] and [trailing] widget sit: [SheenRowTrailingAlign.center], the default, centres them on the
  /// row after the text; [SheenRowTrailingAlign.firstLine] ends the title's line with them.
  final SheenRowTrailingAlign trailingAlign;

  /// Whether a tappable row ends with a chevron: [SheenRowChevron.shown], the default, or [SheenRowChevron.none]. A
  /// row with a [tone], a static row and a row whose [trailing] widget sits centred have none either way.
  final SheenRowChevron chevron;

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    final (minHeight, side, top, densityGap) = switch (density) {
      SheenRowDensity.compact => (_compactHeight, _compactSide, _compactTop, _compactGap),
      SheenRowDensity.medium => (_mediumHeight, _mediumSide, _mediumTop, _mediumGap),
      SheenRowDensity.comfortable => (_comfortableHeight, _comfortableSide, _comfortableTop, _comfortableGap),
    };
    final firstLine = trailingAlign == SheenRowTrailingAlign.firstLine;
    final gap = firstLine ? _firstLineGap : densityGap;
    // the web row sets its title and value on the page's line of 1.5; the denser rows keep the type's own
    final line = switch (density) {
      SheenRowDensity.comfortable => _comfortableLineOf(context, t.type.body),
      SheenRowDensity.compact || SheenRowDensity.medium => const TextStyle(),
    };
    final titleStyle = t.type.body
        .copyWith(color: tone?.color(t.colors) ?? t.colors.text, fontWeight: titleWeight)
        .merge(line);
    // inside a SheenSkeletonScope the row is a skeleton: blocks for its parts, no chevron, no taps, nothing to read
    final skeleton = SheenSkeletonScope.pulseOf(context) != null;
    final valueStyle = valueFigures.apply(t.type.body.copyWith(color: t.colors.textSecondary).merge(line));
    // on one line beside the text, ellipsized when it runs out of room
    final valueText = SheenSkeletonBlock(
      child: Text(value ?? '', textAlign: _textAlign, maxLines: 1, overflow: TextOverflow.ellipsis, style: valueStyle),
    );
    // A tappable row says its label once; only the below widget keeps its own words, which follow the label.
    Widget quiet(Widget child) => onTap == null ? child : ExcludeSemantics(child: child);
    // on a deal the usual value struck under it, as a hotel room shows it
    Widget valueBlock(CrossAxisAlignment align, Widget shown) => quiet(
      wasValue == null
          ? shown
          : Column(
              crossAxisAlignment: align,
              mainAxisSize: MainAxisSize.min,
              children: [shown, SheenWasPrice(wasValue!, size: 13)],
            ),
    );
    final subStyle = t.type.footnote.copyWith(color: t.colors.textSecondary);
    // the title and the subtitle stack with no space between them: as blocks they would touch
    final stackedShape = subtitle == null ? null : const SheenSkeletonLineShape();
    final titleLine = _line(
      Text(title, textAlign: _textAlign, style: titleStyle),
      shape: stackedShape,
    );
    final subtitleLine = switch ((subtitle, subtitleLeading)) {
      (null, _) => null,
      (final sub?, null) => _line(
        Text(sub, textAlign: _textAlign, style: subStyle),
        shape: stackedShape,
      ),
      (final sub?, final lead?) => Row(
        children: [
          ExcludeSemantics(child: SheenSkeletonBlock(child: lead)),
          const SizedBox(width: SheenSpace.xs),
          Flexible(
            child: _line(
              Text(sub, textAlign: _textAlign, maxLines: 1, overflow: TextOverflow.ellipsis, style: subStyle),
              shape: stackedShape,
            ),
          ),
        ],
      ),
    };
    final lines = subtitleLine == null
        ? titleLine
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [titleLine, subtitleLine],
          );
    final arrow = SheenIcon(SheenIcons.chevron, size: 16, stroke: 2, color: t.colors.textTertiary);
    final chevronSlot = [
      SizedBox(width: gap),
      if (skeleton) Visibility.maintain(visible: false, child: arrow) else arrow,
    ];
    // a tappable row that is no action ends with the chevron, unless it is left off
    final chevroned = onTap != null && tone == null && chevron == SheenRowChevron.shown;
    final ends = value != null || trailing != null;
    // a first-line row in a narrow list: the value and the trailing widget under the text, at the start, side by side
    // while both fit the text's width. Otherwise each takes a line, the trailing widget 5 under the value, as the
    // mockups set them in a narrow list. Each takes at most the text's width, so at the largest text sizes a value wider
    // than that wraps over more lines, whole, and a pill wraps its label instead of running past the row's end.
    Widget stacked() => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        quiet(lines),
        if (ends) ...[
          const SizedBox(height: _belowGap),
          Wrap(
            spacing: gap,
            runSpacing: _belowGap,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (value != null)
                valueBlock(
                  CrossAxisAlignment.start,
                  SheenSkeletonBlock(
                    child: Text(value!, textAlign: _textAlign, style: valueStyle),
                  ),
                ),
              if (trailing != null) quiet(trailing!),
            ],
          ),
        ],
        if (below != null) ...[const SizedBox(height: _belowGap), below!],
      ],
    );
    Widget row(bool pressed) => LayoutBuilder(
      builder: (context, box) {
        final valueMax = box.maxWidth * .45;
        // At most 45 % of the row, so a long value ellipsizes before the title does.
        final cappedValue = ConstrainedBox(
          constraints: BoxConstraints(maxWidth: valueMax),
          child: valueBlock(CrossAxisAlignment.end, valueText),
        );
        // Once the reader enlarges their text, a value wider than its share goes under the title at the text's width,
        // wrapping between words, so it is never cut; at the usual size it keeps its share and its one line.
        final enlarged = MediaQuery.textScalerOf(context).scale(1) > 1;
        final valueUnder = switch (value) {
          final shown? => enlarged && textWidths(context, shown, valueStyle).line > valueMax,
          null => false,
        };
        final wholeValue = valueBlock(
          CrossAxisAlignment.start,
          SheenSkeletonBlock(
            child: Text(value ?? '', textAlign: _textAlign, style: valueStyle),
          ),
        );
        // a list narrower than 18 times its text size moves the ends of its first-line rows under their text
        final em = MediaQuery.textScalerOf(context).scale(t.type.body.fontSize!);
        final under = firstLine && (_ListWidth.of(context) ?? box.maxWidth) < _narrowEms * em;
        final Widget text;
        if (!firstLine) {
          text = below == null && !valueUnder
              ? quiet(lines)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    quiet(lines),
                    if (valueUnder) ...[const SizedBox(height: _firstLineRowGap), wholeValue],
                    if (below != null) ...[const SizedBox(height: _belowGap), below!],
                  ],
                );
        } else if (under) {
          text = stacked();
        } else {
          // the title's line ends with the value and the trailing widget; the subtitle runs under all of them
          text = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(child: quiet(titleLine)),
                  if (value != null && !valueUnder) ...[SizedBox(width: gap), cappedValue],
                  if (trailing != null) ...[SizedBox(width: gap), quiet(trailing!)],
                ],
              ),
              if (valueUnder) ...[const SizedBox(height: _firstLineRowGap), wholeValue],
              if (subtitleLine != null) ...[const SizedBox(height: _firstLineRowGap), quiet(subtitleLine)],
              if (below != null) ...[const SizedBox(height: _belowGap), below!],
            ],
          );
        }
        return AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          constraints: BoxConstraints(minHeight: minHeight),
          padding: EdgeInsets.symmetric(horizontal: side, vertical: top),
          decoration: BoxDecoration(color: pressed ? t.colors.text.withValues(alpha: .06) : null),
          child: switch (trailing) {
            final end? when trailingWrap == SheenTrailingWrap.wrap && !firstLine && value == null => _WrapRow(
              leading: switch ((icon, leading)) {
                (final name?, _) => quiet(
                  _glyphTile(context, name, color: iconColor, glyph: glyphColor, shape: iconShape),
                ),
                (_, final lead?) => _leadingSlot(lead, shape: leadingShape),
                _ => const SizedBox.shrink(),
              },
              leadingGap: icon != null || leading != null ? gap : 0,
              text: text,
              trailing: quiet(end),
              trailingGap: gap,
              minText: _wrapEms * em,
              textDirection: Directionality.of(context),
            ),
            _ => () {
              final ends = [
                if (firstLine) ...[
                  // on a first-line row the chevron follows the value or trailing widget, centred on the row
                  if (chevroned) ...chevronSlot,
                ] else ...[
                  if (value != null && !valueUnder) ...[SizedBox(width: gap), cappedValue],
                  if (trailing != null) ...[SizedBox(width: gap), quiet(trailing!)] else if (chevroned) ...chevronSlot,
                ],
              ];
              final lead = switch ((icon, leading)) {
                (final name?, _) => quiet(
                  _glyphTile(context, name, color: iconColor, glyph: glyphColor, shape: iconShape),
                ),
                (_, final lead?) => _leadingSlot(lead, shape: leadingShape),
                _ => null,
              };
              if (lead == null) {
                return Row(
                  children: [
                    Expanded(child: text),
                    ...ends,
                  ],
                );
              }
              // The leading widget goes above when the row's fixed parts (it, the value, the trailing widget or chevron
              // and their gaps) don't fit beside the text. Once the reader enlarges their text, the text's longest word
              // counts too; at the usual size the text narrows instead, as it always has.
              return SheenLeadBeside(
                lead: lead,
                gap: gap,
                child: Row(
                  children: [
                    Expanded(child: enlarged ? text : _NoLeastWidth(child: text)),
                    ...ends,
                  ],
                ),
              );
            }(),
          },
        );
      },
    );
    if (skeleton) return ExcludeSemantics(child: IgnorePointer(child: row(false)));
    if (onTap == null) return row(false);
    // the row keeps its trailing widget quiet, so it speaks a status pill's words itself, after the value it follows
    final pill = switch (trailing) {
      SheenStatusPill(:final label) => label,
      _ => null,
    };
    return SheenPressable(
      onTap: onTap,
      pressedScale: 1,
      semanticLabel: semanticLabel ?? [title, ?subtitle, ?value, ?wasValue, ?pill].join(', '),
      builder: (context, pressed) => row(pressed),
    );
  }
}

/// Its child, with no least width of its own: a part that may narrow to nothing, so only the parts beside it count
/// towards the least width of the row around it.
class _NoLeastWidth extends SingleChildRenderObjectWidget {
  const _NoLeastWidth({required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderNoLeastWidth();
}

/// Lays out a [_NoLeastWidth].
class _RenderNoLeastWidth extends RenderProxyBox {
  @override
  double computeMinIntrinsicWidth(double height) => 0;
}
