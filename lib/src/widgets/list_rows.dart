import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

import '../travel/deal.dart';

/// The corner radius of a [SheenListRow] glyph tile with [BoxShape.rectangle].
const double _tileRadius = 8;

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

/// One row of a [SheenListGroup]: an optional 30-point glyph tile in [iconColor], the title with an optional [subtitle]
/// under it, an optional [value], then [trailing] (a switch) or, for a tappable row, a chevron that mirrors in
/// right-to-left text. At least 50 points high.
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
    this.titleWeight,
    this.tone,
    this.icon,
    this.iconColor,
    this.iconShape = BoxShape.rectangle,
    this.value,
    this.wasValue,
    this.trailing,
    this.onTap,
    this.semanticLabel,
  });

  /// The title.
  final String title;

  /// A second line under the title.
  final String? subtitle;

  /// The title's weight, a [SheenWeight] such as [SheenWeight.semibold] for rows that name things rather than settings;
  /// the body weight when null.
  final FontWeight? titleWeight;

  /// The tone of an action row, such as [SheenTone.danger] for Sign out: the title in the tone's colour, and no
  /// chevron. Null for a setting or a place to go.
  final SheenTone? tone;

  /// A glyph on a coloured tile at the start ([SheenIcons]).
  final String? icon;

  /// The tile colour; [SheenTint] has the usual ones.
  final Color? iconColor;

  /// The shape of the glyph tile: [BoxShape.rectangle], the default, rounds its corners by 8 points;
  /// [BoxShape.circle] draws it round, such as a done step's check in a list of steps.
  final BoxShape iconShape;

  /// A value before the chevron, such as the current setting.
  final String? value;

  /// On a deal, the usual [value] struck through under it, as a hotel room shows it ("AED 18,930").
  final String? wasValue;

  /// A widget at the end, such as a [SheenSwitch]; replaces the chevron.
  final Widget? trailing;

  /// Called when the row is tapped; null makes the row static.
  final VoidCallback? onTap;

  /// What a screen reader says; the title, subtitle and value when null.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    final titleStyle = t.type.body.copyWith(color: tone?.color(t.colors) ?? t.colors.text, fontWeight: titleWeight);
    final valueText = Text(
      value ?? '',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: t.type.body.copyWith(color: t.colors.textSecondary),
    );
    Widget row(bool pressed) => LayoutBuilder(
      builder: (context, box) {
        final valueMax = box.maxWidth * .45;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          constraints: const BoxConstraints(minHeight: 50),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(color: pressed ? t.colors.text.withValues(alpha: .06) : null),
          child: Row(
            children: [
              if (icon != null) ...[
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: iconColor ?? t.colors.accent,
                    shape: iconShape,
                    borderRadius: iconShape == BoxShape.rectangle ? BorderRadius.circular(_tileRadius) : null,
                  ),
                  child: SheenIcon(icon!, size: 18, stroke: 2, color: const Color(0xFFFFFFFF)),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: subtitle == null
                    ? Text(title, style: titleStyle)
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(title, style: titleStyle),
                          Text(subtitle!, style: t.type.footnote.copyWith(color: t.colors.textSecondary)),
                        ],
                      ),
              ),
              if (value != null) ...[
                const SizedBox(width: 12),
                // At most 45 % of the row, so a long value ellipsizes before the title does.
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: valueMax),
                  child: wasValue == null
                      ? valueText
                      // on a deal the usual value struck under it, as a hotel room shows it
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisSize: MainAxisSize.min,
                          children: [valueText, SheenWasPrice(wasValue!, size: 13)],
                        ),
                ),
              ],
              if (trailing != null) ...[
                const SizedBox(width: 12),
                trailing!,
              ] else if (onTap != null && tone == null) ...[
                const SizedBox(width: 12),
                SheenIcon(SheenIcons.chevron, size: 16, stroke: 2, color: t.colors.textTertiary),
              ],
            ],
          ),
        );
      },
    );
    if (onTap == null) return row(false);
    return SheenPressable(
      onTap: onTap,
      pressedScale: 1,
      semanticLabel: semanticLabel ?? [title, ?subtitle, ?value, ?wasValue].join(', '),
      builder: (context, pressed) => ExcludeSemantics(child: row(pressed)),
    );
  }
}
