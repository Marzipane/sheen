import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

import '../travel/deal.dart';

/// What a row of a [SheenKeyValueCard] is within the card, such as a line of a price breakdown or its total.
///
/// {@category Content}
enum SheenKeyValueKind {
  /// A row at the card's own size: the label in the secondary text colour, the value in the text colour.
  regular,

  /// The row that sums up the card, such as a receipt's total: the label and the value at 17 points, bold, both in
  /// [SheenColors.text], in any [SheenKeyValueLook].
  total,

  /// A line that details the row above it, such as one of the extras a price includes: the label and the value at 13
  /// points in [SheenColors.textSecondary], the label 14 in from the start. The value keeps the look's weight.
  sub,
}

/// One row of a [SheenKeyValueCard].
///
/// {@category Content}
@immutable
class SheenKeyValue {
  /// A row naming [label] with [value].
  const SheenKeyValue(this.label, this.value, {this.onTap, this.was, this.kind = SheenKeyValueKind.regular, this.tone});

  /// What the row is, such as "Check-in".
  final String label;

  /// Its value, such as "Mon 20 Oct, from 15:00".
  final String value;

  /// Makes the value a link, in the accent colour.
  final VoidCallback? onTap;

  /// On a deal, the usual value struck through under it, as a hotel room shows it ("AED 3,214.22").
  final String? was;

  /// A regular row (the default), the card's [SheenKeyValueKind.total] or a [SheenKeyValueKind.sub] line under the
  /// row above it.
  final SheenKeyValueKind kind;

  /// The value's colour, such as [SheenTone.success] for a discount ("−AED 20.00"). It wins over the colour of the
  /// row's [kind] and of a link. Null, the default, keeps those colours. The label keeps its own colour.
  final SheenTone? tone;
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

  /// The price breakdown of sheen's web pages: the [tight] card with denser rows, 7 above and below their text at
  /// 14.5 points. A row without `onTap` lays out at that height, under [SheenSpace.hit]; a row with one keeps a tap
  /// area [SheenSpace.hit] high. With a [SheenKeyValueKind.total] row at the end, for the lines and the total of a
  /// payment.
  price,
}

/// The space above and below a [SheenKeyValueLook.tight] row's text.
const double _tightRow = 11;

/// The space above and below a [SheenKeyValueLook.price] row's text, and its text size.
const double _priceRow = 7, _priceText = 14.5;

/// The text size of a [SheenKeyValueKind.total] row.
const double _totalText = 17;

/// The text size of a [SheenKeyValueKind.sub] row, and how far in from the start its label sits.
const double _subText = 13, _subIndent = SheenSpace.ml;

/// The width of the line between [SheenKeyValueLook.tight] and [SheenKeyValueLook.price] rows.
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
/// pages do, with the values in bold, and [SheenKeyValueLook.price] sets them as a price breakdown.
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
/// A price breakdown details a line with [SheenKeyValueKind.sub] rows, colours a discount with
/// [SheenKeyValue.tone] and ends with a [SheenKeyValueKind.total]:
///
/// ```dart
/// SheenKeyValueCard(
///   look: SheenKeyValueLook.price,
///   rows: const [
///     SheenKeyValue('Extras', '40.00'),
///     SheenKeyValue('Inside the oven', '25.00', kind: SheenKeyValueKind.sub),
///     SheenKeyValue('Discount', '−20.00', tone: SheenTone.success),
///     SheenKeyValue('Total', '230.00', kind: SheenKeyValueKind.total),
///   ],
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
  /// 12 under it in a [SheenKeyValueLook.tight] or [SheenKeyValueLook.price] card. It keeps its own width at the start
  /// of the line; a full-width button fills the line. Null, the default, ends the card with its rows.
  final Widget? footer;

  /// How the rows are set: [SheenKeyValueLook.standard] (the default), [SheenKeyValueLook.tight] or
  /// [SheenKeyValueLook.price].
  final SheenKeyValueLook look;

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    // the price look is the tight card with denser rows
    final tight = look != SheenKeyValueLook.standard;
    final inset = tight ? SheenCardInset.tight : _standardInset;
    final (footerGap, footerBottom) = tight ? (_tightFooterGap, inset.bottom) : (_footerGap, _footerBottom);
    final (style, rowPad) = switch (look) {
      SheenKeyValueLook.standard => (t.type.sized(t.type.subhead, 14), 10.0),
      SheenKeyValueLook.tight => (t.type.subhead, _tightRow),
      SheenKeyValueLook.price => (t.type.sized(t.type.subhead, _priceText), _priceRow),
    };
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // inside a SheenSkeletonScope each label and value is a block of its own size, the value at the row's end; the
    // card then takes no taps and says nothing
    final skeleton = SheenSkeletonScope.pulseOf(context) != null;
    // the size and weight of a row's label and value
    TextStyle styleOf(SheenKeyValueKind kind) => switch (kind) {
      SheenKeyValueKind.regular => style,
      SheenKeyValueKind.total => t.type.sized(style, _totalText).copyWith(fontWeight: SheenWeight.bold),
      SheenKeyValueKind.sub => t.type.sized(style, _subText),
    };
    Color labelColor(SheenKeyValueKind kind) => switch (kind) {
      SheenKeyValueKind.total => t.colors.text,
      SheenKeyValueKind.regular || SheenKeyValueKind.sub => t.colors.textSecondary,
    };
    // the tone wins, then a link's accent, then the colour of the row's kind
    Color valueColor(SheenKeyValue r) =>
        r.tone?.color(t.colors) ??
        (r.onTap != null
            ? t.colors.accentText
            : switch (r.kind) {
                SheenKeyValueKind.regular || SheenKeyValueKind.total => t.colors.text,
                SheenKeyValueKind.sub => t.colors.textSecondary,
              });
    Widget value(SheenKeyValue r) => Text(
      r.value,
      textDirection: sheenTextDirectionOf(r.value),
      textAlign: rtl ? TextAlign.left : TextAlign.right,
      style: styleOf(r.kind).copyWith(
        color: valueColor(r),
        // a total keeps its bold
        fontWeight: tight && r.kind != SheenKeyValueKind.total ? SheenWeight.semibold : null,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
    Widget label(SheenKeyValue r) {
      final block = SheenSkeletonBlock(
        child: Text(
          r.label,
          textDirection: sheenTextDirectionOf(r.label),
          style: styleOf(r.kind).copyWith(color: labelColor(r.kind)),
        ),
      );
      return switch (r.kind) {
        SheenKeyValueKind.sub => Padding(
          padding: const EdgeInsetsDirectional.only(start: _subIndent),
          child: block,
        ),
        SheenKeyValueKind.regular || SheenKeyValueKind.total => block,
      };
    }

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
                      // a price row lays out at its text and room; a link keeps its tap area
                      minSize: look == SheenKeyValueLook.price && r.onTap == null ? 0 : SheenSpace.hit,
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: rowPad),
                        child: _LabelAndValue(
                          label: label(r),
                          labelWidth:
                              (r.kind == SheenKeyValueKind.sub ? _subIndent : 0) +
                              _width(context, r.label, styleOf(r.kind)),
                          valueWord: _width(context, r.value, styleOf(r.kind), longestWord: true),
                          // a value reads in its own direction ("965 ft" in an Arabic app) and keeps to the far side
                          value: r.was == null && !skeleton
                              ? value(r)
                              // on a deal the usual value struck under it, as a hotel room shows it; a skeleton's
                              // blocks keep to the far side at their own width
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    SheenSkeletonBlock(child: value(r)),
                                    if (r.was case final was?) SheenSkeletonBlock(child: SheenWasPrice(was, size: 13)),
                                  ],
                                ),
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

/// The gap between a row's label and its value.
const double _labelGap = 12;

/// The gap between a label and the value under it, when the value goes under its label.
const double _stackGap = 2;

/// How wide [text] sets in [style] at the context's text scale: on one line, or its longest word.
double _width(BuildContext context, String text, TextStyle style, {bool longestWord = false}) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: DefaultTextStyle.of(context).style.merge(style)),
    // text with no letters (an amount) takes the page's direction, as its Text does
    textDirection: sheenTextDirectionOf(text) ?? Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  final width = longestWord ? painter.minIntrinsicWidth : painter.maxIntrinsicWidth;
  painter.dispose();
  return width;
}

/// A row's label at the start and its value in the room left at the far side, the value wrapping between its words.
/// When that room is narrower than the value's longest word, as at the largest text sizes, the value goes under its
/// label at the far side instead, so no word breaks inside.
class _LabelAndValue extends StatelessWidget {
  const _LabelAndValue({required this.label, required this.labelWidth, required this.value, required this.valueWord});

  final Widget label;

  /// The label's width on one line.
  final double labelWidth;

  final Widget value;

  /// The width of the value's longest word.
  final double valueWord;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final room = constraints.maxWidth - labelWidth - _labelGap;
      if (valueWord <= room) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            label,
            const SizedBox(width: _labelGap),
            Expanded(child: value),
          ],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          label,
          const SizedBox(height: _stackGap),
          Align(alignment: AlignmentDirectional.centerEnd, child: value),
        ],
      );
    },
  );
}
