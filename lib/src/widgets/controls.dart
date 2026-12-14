import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

import 'chip_cell.dart';

/// How big a [SheenChip] is.
///
/// {@category Selection}
enum SheenChipSize {
  /// 36 high, 14 at the sides, a 14-point label.
  regular,

  /// 34 high (a capsule of radius 17), 13 at the sides, a 13.5-point label, as sheen's web small chips: for a row of
  /// quick choices under a field or in a sheet.
  small,
}

/// How a [SheenChip] draws its capsule while it is off. On, a chip is inverted in either look: a [SheenColors.text]
/// fill under a label in [SheenColors.background].
///
/// {@category Selection}
enum SheenChipLook {
  /// Glass with its soft shadow, for chips over the page, a map or a photo.
  glass,

  /// Flat on the tonal fill of sheen's web chips ([SheenColors.fillTonalOnMuted]: the text colour at 5 % in light,
  /// white at 8 % in dark), with no glass and no shadow, the label in [SheenColors.text]. The fill is see-through, so
  /// the chip shows the same on the page, on a card and in a sheet. For quick choices under a field or the options of
  /// a filter.
  tonal,
}

/// The height of a [SheenChipSize.regular] and of a [SheenChipSize.small] chip.
const double _chipHeight = SheenControlSize.chip, _chipHeightSmall = SheenControlSize.chipSmall;

/// The room at each side of a regular and of a small chip's content.
const double _chipSide = 14, _chipSideSmall = 13;

/// The label size of a regular and of a small chip.
const double _chipLabel = 14, _chipLabelSmall = 13.5;

/// The size of a chip's leading glyph, and of the glyph of a [SheenChip.iconOnly] chip.
const double _chipGlyph = 16;

/// The space between a chip's leading glyph and its label.
const double _chipGlyphGap = 6;

/// The room at each side of a [SheenChip.iconOnly] chip's glyph, at either size.
const double _chipGlyphSide = 11;

/// The width of a [SheenChip.iconOnly] chip's capsule: its glyph and the room at each side.
const double _glyphChipWidth = _chipGlyphSide + _chipGlyph + _chipGlyphSide;

/// A filter or sort chip: a 36-point capsule. Selected, it is inverted (text-coloured fill); unselected, it is glass,
/// or with [look] [SheenChipLook.tonal] flat on the tonal fill. It can lead with a glyph, end with one
/// ([trailingIcon]) and show a menu chevron ([menu]). [size] [SheenChipSize.small] makes it 34 high.
/// [SheenChip.iconOnly] shows a glyph alone, such as a Filters button at the start of a row of chips.
///
/// With [onTap] null the chip is disabled: dimmed to [SheenOpacity.disabled], as [SheenPrimaryButton] is, and a screen
/// reader hears it as disabled.
///
/// Put chips in a [SheenChipRow], which scrolls sideways or, with [SheenChipLayout.wrap], wraps onto more lines. In a
/// [SheenChipLayout.grid] cell the capsule fills the cell's width and centres its label with no room at its sides and
/// tabular figures ([SheenFigures.tabular]), and the chip's box reaches 4 above and 4 below the capsule at either size,
/// so the grid's rows keep its spacing between their capsules.
///
/// {@category Selection}
class SheenChip extends StatelessWidget {
  /// A chip labelled [label].
  const SheenChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.menu = false,
    this.trailingIcon,
    this.count,
    this.size = SheenChipSize.regular,
    this.look = SheenChipLook.glass,
    this.tapTargetSize = SheenTapTargetSize.padded,
  }) : _glyphOnly = false;

  /// A chip that shows [icon] alone, 16 points with 11 at each side, such as a Filters button; a screen reader hears
  /// [semanticLabel]. Selected, it inverts as a labelled chip does.
  ///
  /// By default ([SheenTapTargetSize.padded]) it lays out in a [SheenSpace.hit] square with its 38-point capsule in
  /// the middle, as a labelled chip takes a 44-point box, and the whole square takes taps. A [SheenBadge] around it
  /// still sits at the capsule's corner:
  ///
  /// ```dart
  /// SheenBadge(
  ///   count: applied,
  ///   tone: SheenTone.info,
  ///   child: SheenChip.iconOnly(icon: SheenIcons.sliders, semanticLabel: 'Filters', selected: false, onTap: open),
  /// )
  /// ```
  ///
  /// With [tapTargetSize] [SheenTapTargetSize.shrinkWrap] it lays out at the size it draws, as [SheenIconButton] does,
  /// 38 wide and as high as its [size], and takes taps only there.
  const SheenChip.iconOnly({
    super.key,
    required String this.icon,
    required String semanticLabel,
    required this.selected,
    required this.onTap,
    this.size = SheenChipSize.regular,
    this.look = SheenChipLook.glass,
    this.tapTargetSize = SheenTapTargetSize.padded,
  }) : label = semanticLabel,
       menu = false,
       trailingIcon = null,
       count = null,
       _glyphOnly = true;

  /// The label. A [SheenChip.iconOnly] chip does not show it: it is what a screen reader says.
  final String label;

  /// Whether the chip is on.
  final bool selected;

  /// Called on a tap; null disables the chip.
  final VoidCallback? onTap;

  /// A glyph before the label ([SheenIcons]); the only content of a [SheenChip.iconOnly] chip.
  final String? icon;

  /// [SheenChipSize.regular], the default, or [SheenChipSize.small].
  final SheenChipSize size;

  /// How the capsule draws while the chip is off: [SheenChipLook.glass], the default, or flat on the tonal fill with
  /// [SheenChipLook.tonal]. It never changes the chip's size or its selected look.
  final SheenChipLook look;

  /// The chip's tap area, which never changes what it draws.
  ///
  /// [SheenTapTargetSize.padded], the default, gives it a box at least [SheenSpace.hit] high and wide with the capsule
  /// in its middle, and the whole box takes taps. [SheenTapTargetSize.shrinkWrap] keeps the box and the tap area to the
  /// capsule.
  ///
  /// A padded [SheenChip.iconOnly] chip takes taps 3 past each side of its 38-point capsule and 4 above and below it
  /// (5 for a [SheenChipSize.small] one). A [SheenBadge] around it sits at the capsule's corner at either size
  /// ([capsuleOutset]).
  ///
  /// In a [SheenChipLayout.grid] cell the cell sets the box, 4 above and below the capsule and the cell wide, and this
  /// has no effect.
  final SheenTapTargetSize tapTargetSize;

  /// How far a [SheenChip.iconOnly] chip's box reaches past the capsule it draws, outside a grid cell: 3 at the sides
  /// and 4 above and below when [SheenTapTargetSize.padded] (5 for a [SheenChipSize.small] one), none when
  /// [SheenTapTargetSize.shrinkWrap]. A [SheenBadge] around the chip moves in by it, so the badge sits at the capsule's
  /// corner. Null for a labelled chip, whose width follows its label: a badge around one sits at its box's corner.
  EdgeInsets? get capsuleOutset {
    if (!_glyphOnly) return null;
    final height = switch (size) {
      SheenChipSize.regular => _chipHeight,
      SheenChipSize.small => _chipHeightSmall,
    };
    return switch (tapTargetSize) {
      SheenTapTargetSize.shrinkWrap => EdgeInsets.zero,
      SheenTapTargetSize.padded => EdgeInsets.symmetric(
        horizontal: (SheenSpace.hit - _glyphChipWidth) / 2,
        vertical: (SheenSpace.hit - height) / 2,
      ),
    };
  }

  /// Whether the chip shows its [icon] alone ([SheenChip.iconOnly]).
  final bool _glyphOnly;

  /// Ends with a chevron, for a chip that opens a menu.
  final bool menu;

  /// A glyph after the label (e.g. a filled star for "3 ★").
  final String? trailingIcon;

  /// A number after the label, such as how many results the chip leads to ("Free parking 10"): [SheenSpace.s]
  /// after it, in [SheenType.caption]'s size, the medium weight, tabular figures and the label's colour at 65 %. A
  /// screen reader hears it after the label.
  final String? count;

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    final fg = selected ? t.colors.background : t.colors.text;
    final cell = SheenChipCellScope.of(context);
    final (base, side, labelSize) = switch (size) {
      SheenChipSize.regular => (_chipHeight, _chipSide, _chipLabel),
      SheenChipSize.small => (_chipHeightSmall, _chipSideSmall, _chipLabelSmall),
    };
    // a labelled capsule grows with its label at larger text sizes, keeping the room above and below it, so the
    // words never clip; a glyph-only chip keeps its size, as its glyph does
    final height = _glyphOnly
        ? base
        : base + math.max(0.0, MediaQuery.textScalerOf(context).scale(labelSize) - labelSize);
    // a grid cell sets its content edge to edge, with no room at the sides, and its figures of one width, so a column
    // of times lines up
    final content = _glyphOnly
        ? Padding(
            padding: EdgeInsets.symmetric(horizontal: cell ? 0 : _chipGlyphSide),
            child: SheenIcon(icon!, size: _chipGlyph, stroke: 2, color: fg),
          )
        // the room above and below a one-line label, kept when the label wraps onto more lines; whole points, as the
        // text engine rounds a line's height, so a one-line capsule keeps its height
        : Padding(
            padding: EdgeInsets.symmetric(
              vertical: ((base - math.max(labelSize, icon == null ? 0 : _chipGlyph)) / 2).floorToDouble(),
            ),
            child: _labelled(
              t,
              fg,
              side: cell ? 0 : side,
              labelSize: labelSize,
              figures: cell ? SheenFigures.tabular : SheenFigures.proportional,
            ),
          );
    // inside a SheenSkeletonScope the capsule is a block of its size, undimmed, with no taps and nothing to read
    final skeleton = SheenSkeletonScope.pulseOf(context) != null;
    // the chip says its label (and count) once: the visible words stay out of its node
    final chip = Opacity(
      opacity: onTap == null && !skeleton ? SheenOpacity.disabled : 1,
      child: SheenPressable(
        onTap: onTap,
        selected: selected,
        semanticLabel: [label, ?count].join(', '),
        // shrink-wrapped, the chip lays out at the size it draws, as an icon button does; in a grid cell every chip's
        // box reaches the same room past its capsule, so the rows' capsules sit the grid's spacing apart whatever their
        // size
        minSize: cell
            ? height + SheenChipCellScope.room
            : switch (tapTargetSize) {
                SheenTapTargetSize.padded => SheenSpace.hit,
                SheenTapTargetSize.shrinkWrap => 0,
              },
        child: ExcludeSemantics(
          child: SheenSkeletonBlock(
            child: ConstrainedBox(
              key: const ValueKey('sheen-chip-face'),
              // in a grid cell the capsule takes the cell's width and centres its content; a label given less width
              // than it needs wraps, and the capsule grows past its one-line height, keeping the room above and below
              constraints: BoxConstraints(
                minWidth: cell ? double.infinity : 0,
                minHeight: height,
                maxHeight: _glyphOnly ? height : double.infinity,
              ),
              child: switch ((selected, look)) {
                (true, _) => DecoratedBox(
                  decoration: ShapeDecoration(shape: const StadiumBorder(), color: t.colors.text),
                  child: Center(widthFactor: 1, heightFactor: 1, child: content),
                ),
                (false, SheenChipLook.glass) => SheenGlass(
                  child: Center(widthFactor: 1, heightFactor: 1, child: content),
                ),
                (false, SheenChipLook.tonal) => DecoratedBox(
                  decoration: ShapeDecoration(shape: const StadiumBorder(), color: t.colors.fillTonalOnMuted),
                  child: Center(widthFactor: 1, heightFactor: 1, child: content),
                ),
              },
            ),
          ),
        ),
      ),
    );
    return skeleton ? ExcludeSemantics(child: IgnorePointer(child: chip)) : chip;
  }

  /// The label with its glyphs and count, [side] in from each end, the label at [labelSize] with [figures].
  Widget _labelled(
    SheenThemeData t,
    Color fg, {
    required double side,
    required double labelSize,
    required SheenFigures figures,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: side),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            SheenIcon(icon!, size: _chipGlyph, stroke: 2, color: fg),
            const SizedBox(width: _chipGlyphGap),
          ],
          // a long label (a long translation, a narrow phone, the largest text) wraps onto more lines inside the
          // chip rather than ending in an ellipsis
          Flexible(
            child: Text(
              label,
              style: figures.apply(
                t.type.sized(t.type.subhead, labelSize).copyWith(fontWeight: FontWeight.w600, color: fg, height: 1),
              ),
            ),
          ),
          if (count case final n?) ...[
            const SizedBox(width: SheenSpace.s),
            Text(
              n,
              key: const ValueKey('sheen-chip-count'),
              maxLines: 1,
              style: t.type.caption.copyWith(
                fontWeight: FontWeight.w500,
                color: fg.withValues(alpha: _countAlpha),
                height: 1,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
          if (trailingIcon != null) ...[
            const SizedBox(width: 4),
            SheenIcon(trailingIcon!, size: 13, filled: true, color: fg),
          ],
          if (menu) ...[const SizedBox(width: 6), SheenIcon(SheenIcons.chevronDown, size: 14, stroke: 2.4, color: fg)],
        ],
      ),
    );
  }
}

/// How much of the label's colour a [SheenChip.count] takes.
const double _countAlpha = .65;

/// The height of a [SheenFilterTag].
const double _tagHeight = 30;

/// The side of a [SheenFilterTag]'s remove button, and the size of its glyph.
const double _tagRemove = 22, _tagGlyph = 12;

/// How much of the accent a [SheenFilterTag] lays over the surface, and its ring.
const double _tagTint = .10, _tagRing = .28;

/// The space between a [SheenFilterTag]'s label and its remove button.
const double _tagGap = 2;

/// The text size of a [SheenFilterTag].
const double _tagText = 13.5;

/// How big a small control's tap area is, such as the remove button of a [SheenFilterTag], a [SheenChip.iconOnly] chip
/// or a [SheenCheckBox], in the manner of Flutter's `MaterialTapTargetSize`.
///
/// {@category Selection}
enum SheenTapTargetSize {
  /// The tap area stays inside the control's own drawn box, so the control lays out at the size it draws.
  shrinkWrap,

  /// The tap area is at least [SheenSpace.hit] square, the size [SheenPressable] gives other controls; the control
  /// takes a layout box that tall and draws in the middle of it.
  padded,
}

/// A filter that is on, shown as a tag with a remove button, such as "Maria ×" over a filtered list: 30 points high,
/// the accent at 10 % over the surface with a hairline ring of it at 28 %, the label in the accent text colour at 13.5
/// points, and a 22-point round remove button at the end.
///
/// Only the remove button acts. A screen reader hears the label, then the button as [removeLabel], such as "Remove
/// this filter": the tag is a semantics node of its own that holds the label, with the button as the one node inside
/// it, so neither joins a search field, a text or a row beside or around the tag. A [MergeSemantics] above the tag
/// still takes in both, as it takes in every node under it. [tapTargetSize] sets the button's tap area: by default it
/// covers the button, the 2 points before it and the 4 after it, the tag's full height, so the tag lays out 30 high
/// and a row of tags keeps its height.
///
/// ```dart
/// SheenFilterTag(label: 'Maria', removeLabel: 'Remove this filter', onRemove: () => drop(maria))
/// ```
///
/// {@category Selection}
class SheenFilterTag extends StatelessWidget {
  /// A tag showing [label].
  const SheenFilterTag({
    super.key,
    required this.label,
    required this.removeLabel,
    required this.onRemove,
    this.tapTargetSize = SheenTapTargetSize.shrinkWrap,
  });

  /// What the filter keeps, such as a person's name.
  final String label;

  /// What a screen reader says for the remove button, such as "Remove this filter".
  final String removeLabel;

  /// Called by the remove button; null dims it and leaves the tag as it is.
  final VoidCallback? onRemove;

  /// The remove button's tap area. [SheenTapTargetSize.shrinkWrap], the default, keeps it inside the tag: 28 wide (the
  /// button, the 2 before it, the 4 after it) and 30 high, so the tag lays out at 30. [SheenTapTargetSize.padded]
  /// makes it [SheenSpace.hit] square over the tag's last 44 points, the end of the label included, and the tag takes a
  /// box 44 high and draws in the middle of it.
  final SheenTapTargetSize tapTargetSize;

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    final accent = t.colors.accent;
    final tag = Container(
      height: _tagHeight,
      padding: const EdgeInsetsDirectional.only(start: SheenSpace.m),
      decoration: ShapeDecoration(
        color: Color.alphaBlend(accent.withValues(alpha: _tagTint), t.colors.surface),
        shape: const StadiumBorder(),
      ),
      // the ring lies inside the edge and takes no room from the content
      foregroundDecoration: ShapeDecoration(
        shape: StadiumBorder(
          side: BorderSide(
            color: accent.withValues(alpha: _tagRing),
            strokeAlign: BorderSide.strokeAlignInside,
          ),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: t.type
                  .sized(t.type.subhead, _tagText)
                  .copyWith(fontWeight: SheenWeight.semibold, color: t.colors.accentText, height: 1),
            ),
          ),
          // the room of the remove button, which the tap area below draws
          const SizedBox(width: _tagGap + _tagRemove + SheenSpace.xs),
        ],
      ),
    );
    // Shrink-wrapped, the tap area is the tag's own end: the button, the gap before it and the end padding, the tag's
    // full height, so the layout stays 30 high and the label takes no taps. Padded, the box is SheenSpace.hit high, the
    // tap area spans the tag's last 44 points, and the tag draws 30 high in the middle. A wider box than the tag keeps
    // the tag at its start, the button on it.
    final area = switch (tapTargetSize) {
      SheenTapTargetSize.shrinkWrap => const Size(_tagGap + _tagRemove + SheenSpace.xs, _tagHeight),
      SheenTapTargetSize.padded => const Size.square(SheenSpace.hit),
    };
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      // a node of its own, labelled by the label's text, with the button inside it: without it the label joins the
      // nearest node above, such as a search field's, and a screen reader never stops on the tag
      child: Semantics(
        container: true,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: area.height),
          child: Stack(
            alignment: AlignmentDirectional.centerStart,
            children: [
              tag,
              PositionedDirectional(
                top: 0,
                bottom: 0,
                end: 0,
                child: Opacity(
                  opacity: onRemove == null ? SheenOpacity.disabled : 1,
                  child: SheenPressable(
                    key: const ValueKey('sheen-filter-tag-remove'),
                    onTap: onRemove,
                    semanticLabel: removeLabel,
                    minSize: 0,
                    child: SizedBox.fromSize(
                      size: area,
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: Padding(
                          padding: const EdgeInsetsDirectional.only(end: SheenSpace.xs),
                          child: SizedBox.square(
                            dimension: _tagRemove,
                            child: Center(
                              child: SheenIcon(
                                SheenIcons.close,
                                size: _tagGlyph,
                                stroke: 2.4,
                                color: t.colors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One segment of a [SheenSegmentedControl], with an optional count line (Explore: "Visa-free / 126").
@immutable
/// One segment of a [SheenSegmentedControl], with an optional count line under the label (for example "Visa-free" over
/// "126").
///
/// {@category Selection}
class SheenSegment {
  /// A segment labelled [label].
  const SheenSegment(this.label, {this.count});

  /// The label.
  final String label;

  /// A second line, such as a count.
  final String? count;
}

/// How a [SheenSegmentedControl] draws its track and the chosen segment.
///
/// {@category Selection}
enum SheenSegmentedLook {
  /// A glass track 36 high (48 with counts), the chosen segment on a glass lens and its label bold. Inside a sheet
  /// ([SheenNested]) the track is [SheenColors.surfaceMuted] and the chosen segment sits on a raised thumb with a soft
  /// shadow.
  glass,

  /// The flat tabs of sheen's web pages, the same on a page and in a sheet: a [SheenColors.fillTonalOnMuted] track 48
  /// high with 4 on every side, segments 40 high and 2 apart, and the chosen segment on a [SheenColors.surface] pill,
  /// with no ring and no shadow. Every label is 15-point semibold, in [SheenColors.text] when chosen and
  /// [SheenColors.textSecondary] else. With counts the label is 13 points over a 14-point count.
  tonal,
}

/// What a [SheenSegmentedControl] does when a label does not fit its equal share of the track.
///
/// {@category Selection}
enum SheenSegmentOverflow {
  /// The segments share the track equally, and a label that does not fit its share ends in an ellipsis.
  ellipsis,

  /// The segments share the track equally while every label fits its share with 18 at each side, as sheen's web
  /// tabs set them. Otherwise each segment takes its label's width and 18 at each side: when the segments fit the
  /// track together they share what it leaves equally, and when they do not they scroll sideways inside it, with no
  /// scrollbar, and the chosen one scrolls into view. The lens or pill moves with the chosen segment. For labels set
  /// elsewhere, such as texts that can be long in another language.
  scroll,
}

/// The room at each side of a segment's label when [SheenSegmentOverflow.scroll] sizes the segment by its label, as
/// sheen's web tabs pad theirs.
const double _segmentSide = 18;

/// How a [SheenSegmentedControl] lays its segments out along the row.
enum _SegmentWidths {
  /// The segments share the row equally, as they always have.
  shared,

  /// Each segment takes the width it is given.
  given,
}

/// The space between a [SheenSegmentedLook.tonal] track's edge and its segments, on every side.
const double _tonalInset = SheenSpace.xs;

/// The height of a [SheenSegmentedLook.tonal] segment, and of the pill under the chosen one.
const double _tonalSegment = 40;

/// The space between [SheenSegmentedLook.tonal] segments.
const double _tonalGap = 2;

/// The room at each side of a [SheenSegmentedLook.tonal] segment's label.
const double _tonalLabelInset = 18;

/// The size of a [SheenSegmentedLook.tonal] label, alone and over a count.
const double _tonalLabel = 15, _tonalCountLabel = 13;

/// The size of a segment's count line, in both looks.
const double _segmentCount = 14;

/// The line heights of a segment's label and of its count line, in both looks.
const double _segmentLabelLine = 1.1, _segmentCountLine = 1.15;

/// A segmented control on glass: 2 to 4 segments, the selected one on a lens that slides on the snappy spring.
///
/// [look] [SheenSegmentedLook.tonal] draws the flat tabs of sheen's web pages instead: a tonal track with the chosen
/// segment on a surface pill, which slides on the same spring.
///
/// ```dart
/// SheenSegmentedControl(
///   segments: const [SheenSegment('Day'), SheenSegment('Week'), SheenSegment('Month')],
///   index: range,
///   onChanged: (i) => setState(() => range = i),
/// )
/// ```
/// {@category Selection}
class SheenSegmentedControl extends StatefulWidget {
  /// A control showing [segments].
  const SheenSegmentedControl({
    super.key,
    required this.segments,
    required this.index,
    required this.onChanged,
    this.look = SheenSegmentedLook.glass,
    this.overflow = SheenSegmentOverflow.ellipsis,
  });

  /// The segments, 2 to 4.
  final List<SheenSegment> segments;

  /// The chosen segment; -1 for none yet (a choice the user has to make, such as a guest's title).
  final int index;

  /// Called with the tapped segment.
  final ValueChanged<int> onChanged;

  /// How the track and the chosen segment are drawn: [SheenSegmentedLook.glass] (the default) or
  /// [SheenSegmentedLook.tonal].
  final SheenSegmentedLook look;

  /// What happens when a label does not fit its equal share of the track: it ends in an ellipsis
  /// ([SheenSegmentOverflow.ellipsis], the default), or the segments take their labels' widths and scroll sideways
  /// when they need to ([SheenSegmentOverflow.scroll]).
  final SheenSegmentOverflow overflow;

  @override
  State<SheenSegmentedControl> createState() => _SegmentedControlState();
}

class _SegmentedControlState extends State<SheenSegmentedControl> with SingleTickerProviderStateMixin {
  // made on first use: a control with no choice yet may never need it, and must not make it while it is unmounted
  AnimationController? _lensController;
  AnimationController get _lens =>
      _lensController ??= AnimationController.unbounded(vsync: this, value: widget.index.clamp(0, 1 << 20).toDouble());

  // made on first use: only segments that scroll need it
  ScrollController? _scrollController;
  ScrollController get _scroll => _scrollController ??= ScrollController();

  // the segment last scrolled into view; null until the segments scroll
  int? _revealed;

  @override
  void didUpdateWidget(SheenSegmentedControl old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index) {
      // from no choice the lens appears where the choice is, it does not slide in from the first segment
      if (SheenMotion.reduced(context) || old.index < 0) {
        _lens.value = widget.index.toDouble();
      } else {
        _lens.animateWith(SpringSimulation(SheenMotion.snappy, _lens.value, widget.index.toDouble(), _lens.velocity));
      }
    }
  }

  @override
  void dispose() {
    _lensController?.dispose();
    _scrollController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MediaQuery.withNoTextScaling(child: Builder(builder: _build));

  // Its text stays at the system size, as UISegmentedControl's does under Dynamic Type.
  Widget _build(BuildContext context) {
    return switch (widget.look) {
      SheenSegmentedLook.glass => _glass(context),
      SheenSegmentedLook.tonal => _tonal(context),
    };
  }

  /// Whether a segment has a count line under its label.
  bool get _counts => widget.segments.any((s) => s.count != null);

  Widget _tonal(BuildContext context) {
    final t = context.sheen;
    return SizedBox(
      height: _tonalSegment + 2 * _tonalInset,
      child: DecoratedBox(
        key: const ValueKey('sheen-segmented-track'),
        decoration: ShapeDecoration(shape: const StadiumBorder(), color: t.colors.fillTonalOnMuted),
        child: _segments(
          padding: const EdgeInsets.all(_tonalInset),
          thumb: DecoratedBox(
            key: const ValueKey('sheen-segmented-pill'),
            decoration: ShapeDecoration(shape: const StadiumBorder(), color: t.colors.surface),
          ),
          top: 0,
          height: _tonalSegment,
          gap: _tonalGap,
          label: (i) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: _tonalLabelInset),
            child: _label(t, i, size: _counts ? _tonalCountLabel : _tonalLabel, weight: SheenWeight.semibold),
          ),
          labelWidth: (c, i) =>
              _labelWidth(c, t, i, size: _counts ? _tonalCountLabel : _tonalLabel, weight: SheenWeight.semibold),
        ),
      ),
    );
  }

  Widget _glass(BuildContext context) {
    final t = context.sheen;
    final h = _counts ? 48.0 : 36.0;
    // inside a sheet: the iOS look on the nested surface (a grey track, a raised thumb), not glass on a white ground
    final nested = SheenNested.of(context);
    Widget track({required Widget child}) => nested
        ? DecoratedBox(
            decoration: ShapeDecoration(shape: const StadiumBorder(), color: t.colors.surfaceMuted),
            child: child,
          )
        : SheenGlass(child: child);
    final thumb = nested
        ? DecoratedBox(
            decoration: ShapeDecoration(
              shape: const StadiumBorder(),
              color: t.isDark ? t.colors.track : t.colors.surface,
              shadows: [
                BoxShadow(
                  color: t.colors.text.withValues(alpha: t.isDark ? 0 : .10),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
          )
        : const SheenLens();
    return SizedBox(
      height: h,
      child: track(
        child: _segments(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          thumb: thumb,
          top: 3,
          height: h - 6,
          gap: 0,
          label: (i) =>
              _label(t, i, size: _counts ? 12 : 13, weight: i == widget.index ? FontWeight.w700 : FontWeight.w600),
          // measured bold, as the chosen label is drawn, so the segments keep their widths when the choice moves
          labelWidth: (c, i) => _labelWidth(c, t, i, size: _counts ? 12 : 13, weight: FontWeight.w700),
        ),
      ),
    );
  }

  // The segments in a row inside [padding], [gap] apart and [height] high, over the [thumb]: it sits [top] under the
  // row's top and slides to the chosen segment. The segments share the row equally and centre what [label] builds.
  // With [SheenSegmentOverflow.scroll], a label wider than its share ([labelWidth] and [_segmentSide] at each side)
  // gives each segment its label's width: the segments share what the row leaves, or scroll when they overflow it.
  Widget _segments({
    required EdgeInsets padding,
    required Widget thumb,
    required double top,
    required double height,
    required double gap,
    required Widget Function(int index) label,
    required double Function(BuildContext context, int index) labelWidth,
  }) {
    final n = widget.segments.length;
    // The thumb under the chosen segment and the segments over it, at [starts] and [widths], laid out as [sizing] says.
    Widget row(List<double> starts, List<double> widths, _SegmentWidths sizing) => Stack(
      children: [
        if (widget.index >= 0)
          AnimatedBuilder(
            animation: _lens,
            builder: (c, _) {
              final (start, width) = _thumbAt(_lens.value, starts, widths);
              return PositionedDirectional(start: start, top: top, width: width, height: height, child: thumb);
            },
          ),
        Row(
          spacing: gap,
          children: [
            for (var i = 0; i < n; i++)
              switch (sizing) {
                _SegmentWidths.shared => Expanded(child: _segment(i, height, label)),
                _SegmentWidths.given => SizedBox(width: widths[i], child: _segment(i, height, label)),
              },
          ],
        ),
      ],
    );
    List<double> startsOf(List<double> widths) => [for (var i = 0, x = 0.0; i < n; x += widths[i] + gap, i++) x];
    if (widget.overflow == SheenSegmentOverflow.ellipsis) {
      return Padding(
        padding: padding,
        child: LayoutBuilder(
          builder: (context, box) {
            final widths = List.filled(n, (box.maxWidth - gap * (n - 1)) / n);
            return row(startsOf(widths), widths, _SegmentWidths.shared);
          },
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, box) {
        final room = box.maxWidth - padding.horizontal;
        final share = (room - gap * (n - 1)) / n;
        final own = [for (var i = 0; i < n; i++) labelWidth(context, i) + 2 * _segmentSide];
        final total = own.fold(0.0, (sum, w) => sum + w) + gap * (n - 1);
        if (own.every((w) => w <= share) || total <= room) {
          _revealed = null;
          final equal = own.every((w) => w <= share);
          // as sheen's web tabs grow: each its label's width and an equal share of what the row leaves
          final widths = equal ? List.filled(n, share) : [for (final w in own) w + (room - total) / n];
          return Padding(
            padding: padding,
            child: row(startsOf(widths), widths, equal ? _SegmentWidths.shared : _SegmentWidths.given),
          );
        }
        final starts = startsOf(own);
        _reveal(starts, own, padding, box.maxWidth);
        return ClipPath(
          // the segments scroll under the track's rounded ends
          clipper: const ShapeBorderClipper(shape: StadiumBorder()),
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
            child: SingleChildScrollView(
              controller: _scroll,
              scrollDirection: Axis.horizontal,
              padding: padding,
              child: SizedBox(width: total, child: row(starts, own, _SegmentWidths.given)),
            ),
          ),
        );
      },
    );
  }

  // Segment [i], [height] high, with what [label] builds centred in it.
  Widget _segment(int i, double height, Widget Function(int index) label) => SheenPressable(
    minSize: 0,
    selected: i == widget.index,
    semanticLabel: widget.segments[i].count == null
        ? widget.segments[i].label
        : '${widget.segments[i].label}, ${widget.segments[i].count}',
    onTap: () {
      if (i != widget.index) HapticFeedback.selectionClick();
      widget.onChanged(i);
    },
    child: SizedBox(
      height: height,
      child: Center(child: ExcludeSemantics(child: label(i))),
    ),
  );

  /// The start and width of the thumb at the lens's [value], between the segments at [starts] of [widths]; past the
  /// first or last segment, as the spring overshoots, it carries on at the same rate.
  static (double, double) _thumbAt(double value, List<double> starts, List<double> widths) {
    if (starts.length < 2) return (starts.first, widths.first);
    final i = value.floor().clamp(0, starts.length - 2);
    final f = value - i;
    return (starts[i] * (1 - f) + starts[i + 1] * f, widths[i] * (1 - f) + widths[i + 1] * f);
  }

  /// After this frame, scrolls the segments at [starts] of [widths], inside [padding], so the chosen one shows whole
  /// in a [viewport] that wide: at once the first time, then on the lens's spring, at once under reduced motion.
  void _reveal(List<double> starts, List<double> widths, EdgeInsets padding, double viewport) {
    final i = widget.index;
    if (i < 0 || i == _revealed) return;
    final first = _revealed == null;
    _revealed = i;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients || i != widget.index) return;
      final position = _scroll.position;
      final start = starts[i], end = starts[i] + widths[i] + padding.horizontal;
      var to = position.pixels;
      if (start < to) {
        to = start;
      } else if (end > to + viewport) {
        to = end - viewport;
      }
      to = to.clamp(position.minScrollExtent, position.maxScrollExtent);
      if (to == position.pixels) return;
      if (first || SheenMotion.reduced(context)) {
        position.jumpTo(to);
      } else {
        position.animateTo(to, duration: SheenMotion.snappySettle, curve: SheenMotion.curveOf(SheenMotion.snappy));
      }
    });
  }

  /// The width segment [i]'s label at [size] in [weight], and its count line, take on one line, rounded up to a point.
  double _labelWidth(
    BuildContext context,
    SheenThemeData t,
    int i, {
    required double size,
    required FontWeight weight,
  }) {
    final s = widget.segments[i];
    final base = DefaultTextStyle.of(context).style;
    double width(String text, TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: base.merge(style)),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      final w = painter.width;
      painter.dispose();
      return w;
    }

    final label = width(
      s.label,
      t.type.sized(t.type.footnote, size).copyWith(fontWeight: weight, height: _segmentLabelLine),
    );
    final count = switch (s.count) {
      final count? => width(count, t.type.sized(t.type.price, _segmentCount).copyWith(height: _segmentCountLine)),
      null => 0.0,
    };
    return math.max(label, count).ceilToDouble();
  }

  // The label of segment [i] at [size] in [weight], over its count line when it has one; both in the text colour
  // when it is the chosen one.
  Widget _label(SheenThemeData t, int i, {required double size, required FontWeight weight}) {
    final s = widget.segments[i];
    final color = i == widget.index ? t.colors.text : t.colors.textSecondary;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          s.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: t.type
              .sized(t.type.footnote, size)
              .copyWith(fontWeight: weight, color: color, height: _segmentLabelLine),
        ),
        if (s.count case final count?)
          Text(
            count,
            style: t.type.sized(t.type.price, _segmentCount).copyWith(color: color, height: _segmentCountLine),
          ),
      ],
    );
  }
}

/// How a [SheenStepper] draws its buttons and its value.
///
/// {@category Inputs}
enum SheenStepperLook {
  /// Glass circles 10 from the value (their 44-point hit areas 6 from it), the value in [SheenType.price] at
  /// semibold; a side that can't step shows at [SheenOpacity.disabled].
  glass,

  /// Flat circles on the tonal fill of sheen's web stepper ([SheenColors.fillTonalOnMuted]), with no glass and no
  /// shadow, 14 from the value, the value in [SheenType.price] (bold, tabular figures) at least two figures wide; a
  /// side that can't step shows at 35 %.
  tonal,
}

/// The side of a stepper's round buttons, and the room their hit area reaches past them at each side.
const double _stepButton = 36, _stepReach = (SheenSpace.hit - _stepButton) / 2;

/// The space between a glass stepper's hit areas and its value, and between a tonal stepper's circles and its value.
const double _stepGap = 6, _stepGapTonal = 14;

/// The narrowest a glass stepper's value gets.
const double _stepValueMin = 18;

/// How much of a tonal stepper's side that can't step shows.
const double _stepOffTonal = .35;

/// Two figures, the room a tonal stepper keeps for its value: laid out unseen, never shown or read.
const String _stepRoom = '00';

/// Minus, value, plus: 36-point circles with a 44-point hit area; reaching [min] or [max] disables that side. The
/// circles are glass ([SheenStepperLook.glass], the default) or flat on the tonal fill ([SheenStepperLook.tonal]).
///
/// Inside a [SheenSkeletonScope] each circle is a round block and the value a block of its size; a side that can't
/// step isn't dimmed, and the stepper takes no taps and says nothing.
///
/// {@category Inputs}
class SheenStepper extends StatelessWidget {
  /// A stepper showing [value].
  const SheenStepper({
    super.key,
    required this.value,
    required this.onChanged,
    required this.decreaseLabel,
    required this.increaseLabel,
    this.min = 0,
    this.max = 99,
    this.look = SheenStepperLook.glass,
  });

  /// The value.
  final int value;

  /// The smallest value.
  final int min;

  /// The largest value.
  final int max;

  /// Called with the new value.
  final ValueChanged<int> onChanged;

  /// The minus button's label for screen readers.
  final String decreaseLabel;

  /// The plus button's label for screen readers.
  final String increaseLabel;

  /// How the stepper draws its buttons and its value: glass ([SheenStepperLook.glass], the default) or flat on the
  /// tonal fill ([SheenStepperLook.tonal]).
  final SheenStepperLook look;

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    // inside a SheenSkeletonScope the circles are round blocks and the value a block, undimmed, with no taps
    final skeleton = SheenSkeletonScope.pulseOf(context) != null;
    final (gap, off) = switch (look) {
      SheenStepperLook.glass => (_stepGap, SheenOpacity.disabled),
      // the circles' hit areas reach past them, so the space between leaves the circles 14 from the value
      SheenStepperLook.tonal => (_stepGapTonal - _stepReach, _stepOffTonal),
    };
    // the button that steps to [to]: down while it stays at [min] or above, up while it stays at [max] or below
    Widget button(String icon, String label, int to) {
      final enabled = to < value ? to >= min : to <= max;
      final glyph = SizedBox.square(
        dimension: _stepButton,
        child: Center(child: SheenIcon(icon, size: 18, stroke: 2.2, color: t.colors.text)),
      );
      return Opacity(
        opacity: enabled || skeleton ? 1 : off,
        child: SheenPressable(
          onTap: enabled
              ? () {
                  HapticFeedback.selectionClick();
                  onChanged(to);
                }
              : null,
          semanticLabel: label,
          child: SheenSkeletonBlock(
            shape: const CircleBorder(),
            child: switch (look) {
              SheenStepperLook.glass => SheenGlass(shape: const CircleBorder(), child: glyph),
              SheenStepperLook.tonal => DecoratedBox(
                decoration: ShapeDecoration(shape: const CircleBorder(), color: t.colors.fillTonalOnMuted),
                child: glyph,
              ),
            },
          ),
        ),
      );
    }

    final number = Text(
      '$value',
      textAlign: TextAlign.center,
      style: t.type.price.copyWith(color: t.colors.text),
    );
    final shown = switch (look) {
      SheenStepperLook.glass => ConstrainedBox(
        constraints: const BoxConstraints(minWidth: _stepValueMin),
        child: Text(
          '$value',
          textAlign: TextAlign.center,
          style: t.type.price.copyWith(fontWeight: FontWeight.w600, color: t.colors.text),
        ),
      ),
      // at least two figures wide, so the buttons stay put from 9 to 10
      SheenStepperLook.tonal => Stack(
        alignment: Alignment.center,
        children: [
          Visibility(
            visible: false,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: Text(_stepRoom, style: t.type.price),
          ),
          number,
        ],
      ),
    };
    final stepper = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        button(SheenIcons.minus, decreaseLabel, value - 1),
        SizedBox(width: gap),
        SheenSkeletonBlock(child: shown),
        SizedBox(width: gap),
        button(SheenIcons.plus, increaseLabel, value + 1),
      ],
    );
    return skeleton ? ExcludeSemantics(child: IgnorePointer(child: stepper)) : stepper;
  }
}

/// An iOS-style switch, 51 × 31 points, in the accent colour when on; the knob slides on the snappy spring.
///
/// {@category Inputs}
class SheenSwitch extends StatelessWidget {
  /// A switch showing [value].
  const SheenSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
    this.activeColor,
  });

  /// Whether the switch is on.
  final bool value;

  /// Called with the new value; null disables the switch.
  final ValueChanged<bool>? onChanged;

  /// What a screen reader says for the switch.
  final String semanticLabel;

  /// The track colour when on; [SheenColors.accent] when null.
  final Color? activeColor;

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    final reduced = SheenMotion.reduced(context);
    final d = reduced ? Duration.zero : SheenMotion.snappySettle;
    final curve = SheenMotion.curveOf(SheenMotion.snappy);
    final toggle = Semantics(
      toggled: value,
      enabled: onChanged != null,
      label: semanticLabel,
      onTap: onChanged == null ? null : () => onChanged!(!value),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onChanged == null
            ? null
            : () {
                HapticFeedback.lightImpact();
                onChanged!(!value);
              },
        child: Opacity(
          opacity: onChanged == null ? SheenOpacity.disabled : 1,
          child: AnimatedContainer(
            duration: d,
            width: 51,
            height: 31,
            decoration: ShapeDecoration(
              shape: const StadiumBorder(),
              color: value ? activeColor ?? t.colors.accent : t.colors.track,
            ),
            child: AnimatedAlign(
              duration: d,
              curve: curve,
              alignment: value ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: Container(
                  width: 27,
                  height: 27,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFFFFF),
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: Color(0x4D000000), offset: Offset(0, 2), blurRadius: 5)],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    // inside a SheenSkeletonScope, a capsule of the switch's size with no knob
    return SheenSkeletonBlock(shape: const StadiumBorder(), child: toggle);
  }
}

/// A pill counting down time left, such as a hold, an offer or a one-time code: in the warning colour while time
/// remains, red with one pulse in the last two minutes ([warnAt]), grey at 0:00.
///
/// Pass the remaining time; the pill does not tick by itself, so drive [remaining] from a timer or a stream.
///
/// {@category Feedback}
class SheenCountdownPill extends StatefulWidget {
  /// A pill showing [remaining].
  const SheenCountdownPill({super.key, required this.remaining, required this.semanticLabel});

  /// The time left.
  final Duration remaining;

  /// What a screen reader says before the time, such as "Room held for".
  final String semanticLabel;

  /// Under this the hold is nearly over: the pill turns red and pulses once.
  static const Duration warnAt = Duration(minutes: 2);

  /// The time as minutes and seconds, m:ss (an hour and a quarter is 75:00).
  static String format(Duration d) {
    final s = d.isNegative ? 0 : d.inSeconds;
    return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
  }

  @override
  State<SheenCountdownPill> createState() => _HoldTimerPillState();
}

class _HoldTimerPillState extends State<SheenCountdownPill> with TickerProviderStateMixin {
  // one pulse when the hold crosses 2:00; three shakes of 4 pt when it runs out
  late final AnimationController _pulse = AnimationController(vsync: this, duration: SheenMotion.snappySettle);
  late final AnimationController _shake = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));

  @override
  void didUpdateWidget(SheenCountdownPill old) {
    super.didUpdateWidget(old);
    final was = old.remaining, now = widget.remaining;
    final reduced = SheenMotion.reduced(context);
    if (was > SheenCountdownPill.warnAt && now <= SheenCountdownPill.warnAt && now > Duration.zero) {
      HapticFeedback.warningNotification();
      if (!reduced) _pulse.forward(from: 0);
    }
    if (was > Duration.zero && now <= Duration.zero) {
      HapticFeedback.errorNotification();
      if (!reduced) _shake.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    final remaining = widget.remaining;
    final color = remaining <= Duration.zero
        ? t.colors.textTertiary
        : remaining <= SheenCountdownPill.warnAt
        ? t.colors.danger
        : t.colors.warning;
    final text = SheenCountdownPill.format(remaining);
    return Semantics(
      label: '${widget.semanticLabel}, $text',
      excludeSemantics: true,
      child: AnimatedBuilder(
        animation: Listenable.merge([_pulse, _shake]),
        builder: (context, child) {
          // the pulse: up 8 % and back; the shake: three swings that fade out
          final p = _pulse.isAnimating ? math.sin(_pulse.value * math.pi) : 0.0;
          final k = _shake.isAnimating ? math.sin(_shake.value * math.pi * 6) * 4 * (1 - _shake.value) : 0.0;
          return Transform.translate(
            offset: Offset(k, 0),
            child: Transform.scale(scale: 1 + .08 * p, child: child),
          );
        },
        child: SheenGlass(
          child: SizedBox(
            height: 44,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SheenIcon(SheenIcons.hourglass, size: 16, stroke: 2.2, color: color),
                  const SizedBox(width: 6),
                  SheenRollingDigits(text, style: t.type.sized(t.type.timer, 15).copyWith(color: color)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
