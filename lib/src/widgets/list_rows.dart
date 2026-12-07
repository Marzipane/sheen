import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

import '../travel/deal.dart';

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

  /// The list row of sheen's web pages: at least 52 high, 16 at the sides and 14 above and below, with 14 between the
  /// tile, the text, the value and the trailing widget or chevron. A one-line row with a glyph tile is 58 high.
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

/// The least height of a [SheenRowDensity.comfortable] row, as `.sheen-list-row` has it.
const double _comfortableHeight = 52;

/// The space at the sides of a [SheenRowDensity.comfortable] row.
const double _comfortableSide = 16;

/// The space above and below a [SheenRowDensity.comfortable] row's parts.
const double _comfortableTop = 14;

/// The space between a [SheenRowDensity.comfortable] row's parts.
const double _comfortableGap = 14;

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
/// and inside a [SheenSkeletonScope] it becomes a block of its own size.
Widget _leadingSlot(Widget leading) => ExcludeSemantics(child: SheenSkeletonBlock(child: leading));

/// A line of a row's text, a block as wide as the text column inside a [SheenSkeletonScope].
Widget _line(Widget text) => SheenSkeletonBlock(fit: SheenSkeletonFit.width, child: text);

/// The head of a card that names one thing, such as a booking: a glyph tile at the start, as a [SheenListRow] has, or a
/// [leading] widget in its place, then a [caption], the [title] and a [subtitle] line, and an optional [trailing]
/// widget, such as a [SheenStatusPill]. All of it centres on the row. A card often holds a [SheenButtonRow] under it.
///
/// ```dart
/// SheenCard(
///   padding: const EdgeInsets.all(SheenSpace.l),
///   child: Column(
///     crossAxisAlignment: CrossAxisAlignment.stretch,
///     children: [
///       const SheenTileRow(icon: SheenIcons.calendar, caption: 'Tomorrow', title: 'Deep clean', subtitle: '10:00 to 13:00'),
///       const SizedBox(height: SheenSpace.m),
///       SheenButtonRow(
///         children: [
///           SheenPrimaryButton(label: 'Track', expand: true, height: SheenControlSize.button, onPressed: track),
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
  }) : assert((icon == null) != (leading == null), 'give either icon or leading');

  /// The glyph on the tile ([SheenIcons]); give it or [leading].
  final String? icon;

  /// A widget in the glyph tile's place, given instead of [icon], such as a `SheenAvatar` of
  /// [SheenAvatarSize.small] or a stack of them. At the tile's 30 points high the row keeps its height, and the text
  /// starts [SheenSpace.m] after it. Screen readers skip it; say what it shows in the [title] or the [caption].
  final Widget? leading;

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

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    final muted = t.colors.textSecondary;
    return Row(
      children: [
        if (icon case final name?)
          _glyphTile(context, name, color: iconColor, glyph: glyphColor)
        else
          _leadingSlot(leading!),
        const SizedBox(width: SheenSpace.m),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (caption != null) _line(Text(caption!, style: t.type.caption.copyWith(color: muted))),
              _line(Text(title, style: t.type.headline.copyWith(color: t.colors.text))),
              if (subtitle != null) _line(Text(subtitle!, style: t.type.footnote.copyWith(color: muted))),
            ],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: SheenSpace.m), trailing!],
      ],
    );
  }
}

/// Inset grouped rows, as in iOS Settings: one rounded group with hairline separators between the rows.
/// ```dart
/// SheenListGroup(children: [
///   SheenListRow(title: 'Notifications', icon: SheenIcons.bell, iconColor: SheenTint.red, onTap: openNotifications),
///   SheenListRow(title: 'Language', value: 'English', onTap: openLanguage),
/// ])
/// ```
/// {@category Content}
class SheenListGroup extends StatelessWidget {
  /// A group of [children].
  const SheenListGroup({super.key, required this.children, this.color});

  /// The rows.
  final List<Widget> children;

  /// The group's ground; by default [SheenColors.surface] on the page (as cards) and [SheenColors.surfaceMuted] inside a sheet ([SheenNested]).
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final sep = context.sheen.colors.separator;
    // SheenCard picks the level's surface (the surface on the page, the muted surface flat inside a sheet)
    return SheenCard(
      color: color,
      radius: 20,
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) SizedBox(height: .5, child: ColoredBox(color: sep)),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// One row of a [SheenListGroup]: an optional 30-point glyph tile in [iconColor] or a [leading] widget in its place,
/// the title with an optional [subtitle]
/// and an optional [below] widget under it, an optional [value], then [trailing] (a switch) or, for a tappable row, a
/// chevron that mirrors in right-to-left text. At least 50 points high, or 52 with [density]
/// [SheenRowDensity.comfortable], which gives the parts the room of sheen's web list rows.
///
/// A row with a [tone] is an action rather than a setting, such as Sign out in [SheenTone.danger]: its title takes the
/// tone's colour and it has no chevron.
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
    this.glyphColor,
    this.value,
    this.wasValue,
    this.trailing,
    this.onTap,
    this.semanticLabel,
    this.density = SheenRowDensity.compact,
  }) : assert(icon == null || leading == null, 'give icon or leading, not both');

  /// The title.
  final String title;

  /// A second line under the title.
  final String? subtitle;

  /// A small widget at the start of the [subtitle]'s line, [SheenSpace.xs] before its text and centred on it, such
  /// as the faces of the people the row names (a `SheenAvatarStack` of 18-point avatars). The subtitle then keeps to
  /// one line and ends in an ellipsis. Screen readers skip it; say what it shows in the [subtitle] or the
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

  /// The glyph's colour on the tile, such as [SheenColors.onColorFor] a light [iconColor]; when null,
  /// [SheenColors.onAccent] on the accent tile and [SheenTint.glyph] on an [iconColor].
  final Color? glyphColor;

  /// A value before the chevron, such as the current setting.
  final String? value;

  /// On a deal, the usual [value] struck through under it, as a hotel room shows it ("AED 18,930").
  final String? wasValue;

  /// A widget at the end, such as a [SheenSwitch]; replaces the chevron.
  final Widget? trailing;

  /// Called when the row is tapped; null makes the row static.
  final VoidCallback? onTap;

  /// What a screen reader says; the title, subtitle and value when null. A [below] widget adds its own words after it.
  final String? semanticLabel;

  /// The row's height, padding and gaps: [SheenRowDensity.compact], the default, or [SheenRowDensity.comfortable].
  final SheenRowDensity density;

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    final (minHeight, side, top, gap) = switch (density) {
      SheenRowDensity.compact => (_compactHeight, _compactSide, _compactTop, _compactGap),
      SheenRowDensity.comfortable => (_comfortableHeight, _comfortableSide, _comfortableTop, _comfortableGap),
    };
    final titleStyle = t.type.body.copyWith(color: tone?.color(t.colors) ?? t.colors.text, fontWeight: titleWeight);
    // inside a SheenSkeletonScope the row is a skeleton: blocks for its parts, no chevron, no taps, nothing to read
    final skeleton = SheenSkeletonScope.pulseOf(context) != null;
    final valueText = SheenSkeletonBlock(
      child: Text(
        value ?? '',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: t.type.body.copyWith(color: t.colors.textSecondary),
      ),
    );
    // A tappable row says its label once; only the below widget keeps its own words, which follow the label.
    Widget quiet(Widget child) => onTap == null ? child : ExcludeSemantics(child: child);
    final subStyle = t.type.footnote.copyWith(color: t.colors.textSecondary);
    final lines = subtitle == null
        ? _line(Text(title, style: titleStyle))
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _line(Text(title, style: titleStyle)),
              if (subtitleLeading case final lead?)
                Row(
                  children: [
                    ExcludeSemantics(child: SheenSkeletonBlock(child: lead)),
                    const SizedBox(width: SheenSpace.xs),
                    Flexible(
                      child: _line(Text(subtitle!, maxLines: 1, overflow: TextOverflow.ellipsis, style: subStyle)),
                    ),
                  ],
                )
              else
                _line(Text(subtitle!, style: subStyle)),
            ],
          );
    final chevron = SheenIcon(SheenIcons.chevron, size: 16, stroke: 2, color: t.colors.textTertiary);
    Widget row(bool pressed) => LayoutBuilder(
      builder: (context, box) {
        final valueMax = box.maxWidth * .45;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          constraints: BoxConstraints(minHeight: minHeight),
          padding: EdgeInsets.symmetric(horizontal: side, vertical: top),
          decoration: BoxDecoration(color: pressed ? t.colors.text.withValues(alpha: .06) : null),
          child: Row(
            children: [
              if (icon case final name?) ...[
                quiet(_glyphTile(context, name, color: iconColor, glyph: glyphColor, shape: iconShape)),
                SizedBox(width: gap),
              ] else if (leading case final lead?) ...[
                _leadingSlot(lead),
                SizedBox(width: gap),
              ],
              Expanded(
                child: below == null
                    ? quiet(lines)
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          quiet(lines),
                          const SizedBox(height: _belowGap),
                          below!,
                        ],
                      ),
              ),
              if (value != null) ...[
                SizedBox(width: gap),
                // At most 45 % of the row, so a long value ellipsizes before the title does.
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: valueMax),
                  child: quiet(
                    wasValue == null
                        ? valueText
                        // on a deal the usual value struck under it, as a hotel room shows it
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            mainAxisSize: MainAxisSize.min,
                            children: [valueText, SheenWasPrice(wasValue!, size: 13)],
                          ),
                  ),
                ),
              ],
              if (trailing != null) ...[
                SizedBox(width: gap),
                quiet(trailing!),
              ] else if (onTap != null && tone == null) ...[
                SizedBox(width: gap),
                if (skeleton) Visibility.maintain(visible: false, child: chevron) else chevron,
              ],
            ],
          ),
        );
      },
    );
    if (skeleton) return ExcludeSemantics(child: IgnorePointer(child: row(false)));
    if (onTap == null) return row(false);
    return SheenPressable(
      onTap: onTap,
      pressedScale: 1,
      semanticLabel: semanticLabel ?? [title, ?subtitle, ?value, ?wasValue].join(', '),
      builder: (context, pressed) => row(pressed),
    );
  }
}
