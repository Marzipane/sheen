import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

import '../travel/deal.dart';

/// One row of a [SheenKeyValueCard].
///
/// {@category Content}
@immutable
class SheenKeyValue {
  /// A row naming [label] with [value].
  const SheenKeyValue(this.label, this.value, {this.onTap, this.was});

  /// What the row is, such as "Check-in".
  final String label;

  /// Its value, such as "Mon 20 Oct, from 15:00".
  final String value;

  /// Makes the value a link, in the accent colour.
  final VoidCallback? onTap;

  /// On a deal, the usual value struck through under it, as a hotel room shows it ("AED 3,214.22").
  final String? was;
}

/// How a [SheenKeyValueCard] sets its rows.
///
/// {@category Content}
enum SheenKeyValueLook {
  /// 26-point corners, 14-point text, rows 10 above and below inside 16 at the sides, and half-point lines.
  standard,

  /// The tight card of sheen's web pages: [SheenRadius.card] corners and [SheenCardInset.tight] (14 at the sides, 12
  /// above and below), [SheenType.subhead]'s 15-point text with the values semibold, rows 11 above and below, and
  /// 1-point lines. For a short summary, such as the totals of a receipt.
  tight,
}

/// The space above and below a [SheenKeyValueLook.tight] row's text.
const double _tightRow = 11;

/// The width of the line between [SheenKeyValueLook.tight] rows.
const double _tightLine = 1;

/// The inset of a [SheenKeyValueLook.standard] card's rows: 16 at the sides, 4 above the first row's 10 and 6 under
/// the last row's 10.
const EdgeInsets _standardInset = EdgeInsets.fromLTRB(SheenSpace.l, SheenSpace.xs, SheenSpace.l, 6);

/// The space between the last row and a [SheenKeyValueCard.footer], and under the footer, in a
/// [SheenKeyValueLook.standard] card: the 12-point gap between the parts of sheen's web card and its 16-point inset.
const double _footerGap = SheenSpace.m, _footerBottom = SheenSpace.l;

/// The space between the last row and a [SheenKeyValueCard.footer] in a [SheenKeyValueLook.tight] card: the 8-point
/// gap between the parts of sheen's tight web card. Under the footer the card keeps its 12-point inset.
const double _tightFooterGap = SheenSpace.s;

/// A card of label and value rows with hairlines between them, such as a booking's details or a receipt.
///
/// An optional [header] (a photo, a title) sits on top, and an optional [footer] (a "See all" button) ends the card
/// under the rows. Each row reads as "label, value". [look] [SheenKeyValueLook.tight] sets the rows as sheen's web
/// pages do, with the values in bold.
///
/// ```dart
/// SheenKeyValueCard(
///   rows: const [
///     SheenKeyValue('Reference', 'RT-20418'),
///     SheenKeyValue('Check-in', 'Mon 20 Oct, from 15:00'),
///   ],
///   footer: SheenSecondaryButton(label: 'See all', onPressed: showAll, expand: true),
/// )
/// ```
///
/// {@category Content}
class SheenKeyValueCard extends StatelessWidget {
  /// A card of [rows].
  const SheenKeyValueCard({
    super.key,
    required this.rows,
    this.header,
    this.footer,
    this.look = SheenKeyValueLook.standard,
  });

  /// The rows.
  final List<SheenKeyValue> rows;

  /// Content above the rows.
  final Widget? header;

  /// A widget that ends the card under the rows, inside the card's side insets, such as a [SheenSecondaryButton] with
  /// `expand` that opens the whole list. It sits 12 under the last row with 16 under it, or 8 under the last row with
  /// 12 under it in a [SheenKeyValueLook.tight] card. It keeps its own width at the start of the line; a full-width
  /// button fills the line. Null, the default, ends the card with its rows.
  final Widget? footer;

  /// How the rows are set: [SheenKeyValueLook.standard] (the default) or [SheenKeyValueLook.tight].
  final SheenKeyValueLook look;

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    final tight = look == SheenKeyValueLook.tight;
    final inset = tight ? SheenCardInset.tight : _standardInset;
    final (footerGap, footerBottom) = tight ? (_tightFooterGap, inset.bottom) : (_footerGap, _footerBottom);
    final style = tight ? t.type.subhead : t.type.sized(t.type.subhead, 14);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // inside a SheenSkeletonScope each label and value is a block of its own size, the value at the row's end; the
    // card then takes no taps and says nothing
    final skeleton = SheenSkeletonScope.pulseOf(context) != null;
    Widget value(SheenKeyValue r) => Text(
      r.value,
      textDirection: sheenTextDirectionOf(r.value),
      textAlign: rtl ? TextAlign.left : TextAlign.right,
      style: style.copyWith(
        color: r.onTap == null ? t.colors.text : t.colors.accentText,
        fontWeight: tight ? SheenWeight.semibold : null,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
    final card = SheenCard(
      radius: tight ? SheenRadius.card : 26,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ?header,
          Padding(
            padding: footer == null ? inset : inset.copyWith(bottom: footerBottom),
            child: Column(
              children: [
                for (final (i, r) in rows.indexed)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      border: i == 0
                          ? null
                          : Border(
                              top: BorderSide(color: t.colors.separator, width: tight ? _tightLine : .5),
                            ),
                    ),
                    child: SheenPressable(
                      onTap: r.onTap,
                      pressedScale: 1,
                      semanticLabel: [r.label, r.value, ?r.was].join(', '),
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: tight ? _tightRow : 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SheenSkeletonBlock(
                              child: Text(
                                r.label,
                                textDirection: sheenTextDirectionOf(r.label),
                                style: style.copyWith(color: t.colors.textSecondary),
                              ),
                            ),
                            const SizedBox(width: 12),
                            // a value reads in its own direction ("965 ft" in an Arabic app) and keeps to the far side
                            Expanded(
                              child: r.was == null && !skeleton
                                  ? value(r)
                                  // on a deal the usual value struck under it, as a hotel room shows it; a skeleton's
                                  // blocks keep to the far side at their own width
                                  : Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        SheenSkeletonBlock(child: value(r)),
                                        if (r.was case final was?)
                                          SheenSkeletonBlock(child: SheenWasPrice(was, size: 13)),
                                      ],
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                if (footer case final footer?) ...[
                  SizedBox(height: footerGap),
                  Align(alignment: AlignmentDirectional.centerStart, child: footer),
                ],
              ],
            ),
          ),
        ],
      ),
    );
    return skeleton ? ExcludeSemantics(child: IgnorePointer(child: card)) : card;
  }
}
