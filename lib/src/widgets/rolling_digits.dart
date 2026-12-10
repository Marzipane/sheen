import 'dart:ui' show BoxHeightStyle;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

/// Text whose changed digits roll, like iOS numeric text: the new digit rises into place while the old one leaves
/// upward; unchanged characters stay still.
///
/// Digits are matched from the end, so 10:00 to 9:59 rolls the last digits and drops the first. Only the number rolls:
/// the words around it (a currency) stay whole and keep their shaping. With Reduce Motion the text changes in place.
/// Read as one label.
///
/// A text with words between its numbers ([hasWords]), such as "Tue 27 Oct · 12:00 PM", is one paragraph in the
/// page's direction, laid out as any text, so its words keep their shaping and the order the page's script gives them.
/// Each run of digits, with the separators inside it ("12:00", "2,770.80"), rolls left to right in its place. Such a
/// text wraps at its spaces, up to [maxLines] lines; a run the line breaks, the last line leaves out or the ellipsis
/// cuts changes in place. Each rolling run stays over its words in a width the text must fill, such as an [Expanded] in
/// right-to-left text, and the text answers its intrinsic sizes, so it can sit in an [IntrinsicWidth].
///
/// {@category Motion}
class SheenRollingDigits extends StatelessWidget {
  /// Rolling text showing [text].
  const SheenRollingDigits(this.text, {super.key, required this.style, this.maxLines});

  /// The text.
  final String text;

  /// The text style (use tabular figures, such as [SheenType.price]).
  final TextStyle style;

  /// The most lines a text with words between its numbers takes, ending in an ellipsis past them; any number when
  /// null. A text of one number stays on one line.
  final int? maxLines;

  /// How long a roll takes.
  static const Duration duration = Duration(milliseconds: 260);

  /// How far a character travels, as a share of its height.
  static const double rise = .35;

  static final RegExp _digit = RegExp(r'[0-9]');
  static final RegExp _letter = RegExp(r'\p{L}', unicode: true);

  /// A run of digits with the separators between them: "27", "12:00", "2,770.80".
  static final RegExp _run = RegExp(r'[0-9]+(?:[.,:][0-9]+)*');

  /// Whether [text] has words between its numbers, such as a date and a time: it rolls run by run in one paragraph.
  /// A [SheenActionBar] sets such a figure smaller, on up to two lines.
  static bool hasWords(String text) {
    final first = text.indexOf(_digit);
    return first >= 0 && _letter.hasMatch(text.substring(first, text.lastIndexOf(_digit) + 1));
  }

  static final RegExp _rtl = RegExp('[\u0590-\u08FF\uFB1D-\uFDFF\uFE70-\uFEFF]');

  @override
  Widget build(BuildContext context) {
    if (hasWords(text)) return _paragraph(context);
    final reduced = SheenMotion.reduced(context);
    final first = text.indexOf(_digit);
    final last = text.lastIndexOf(_digit);
    final before = first < 0 ? text : text.substring(0, first);
    final number = first < 0 ? '' : text.substring(first, last + 1);
    final after = first < 0 ? '' : text.substring(last + 1);
    final chars = number.characters.toList();
    return Semantics(
      label: text,
      excludeSemantics: true,
      // A number reads left to right in every language: 12:48 must not become 84:21. Around it, a currency in Arabic
      // script follows the reading direction ("2,770.80 د.إ" shows the currency on the left); Latin text and digits
      // alone form one left-to-right run, as the bidi algorithm lays them out.
      child: Directionality(
        textDirection: _rtl.hasMatch(text) ? Directionality.of(context) : TextDirection.ltr,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (before.isNotEmpty) Text(before, style: style),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final (i, ch) in chars.indexed)
                    _Slot(key: ValueKey('slot-${chars.length - 1 - i}'), char: ch, style: style, reduced: reduced),
                ],
              ),
            ),
            if (after.isNotEmpty) Text(after, style: style),
          ],
        ),
      ),
    );
  }

  // The whole text as one paragraph in the page's direction, so the bidi algorithm orders its words and numbers as it
  // orders any text, with each run of digits drawn clear and a left-to-right row of rolling slots laid over its box.
  // A run that the line breaks or the last line cuts stays drawn in the paragraph, without the roll.
  Widget _paragraph(BuildContext context) {
    final reduced = SheenMotion.reduced(context);
    final direction = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    // the style a Text would draw with, given to the paragraph, the measure and the slots alike
    var drawn = DefaultTextStyle.of(context).style.merge(style);
    if (MediaQuery.boldTextOf(context)) drawn = drawn.merge(const TextStyle(fontWeight: FontWeight.bold));
    // a run under its rolling slots: the paragraph's own colour, made clear
    final clear = TextStyle(color: (drawn.color ?? context.sheen.colors.text).withValues(alpha: 0));
    final runs = _run.allMatches(text).toList();
    final overflow = maxLines == null ? TextOverflow.clip : TextOverflow.ellipsis;
    final whole = TextSpan(text: text, style: drawn);
    return Semantics(
      label: text,
      excludeSemantics: true,
      child: _ParagraphIntrinsics(
        text: whole,
        direction: direction,
        scaler: scaler,
        maxLines: maxLines,
        child: LayoutBuilder(
          builder: (context, constraints) {
            // laid out as the paragraph lays itself out, at least as wide as it must be: in a width it must fill, such
            // as an Expanded, a right-to-left paragraph ends at the right, and its runs' boxes with it
            final measure = TextPainter(
              text: whole,
              textDirection: direction,
              textScaler: scaler,
              maxLines: maxLines,
              ellipsis: maxLines == null ? null : _ellipsis,
            )..layout(minWidth: constraints.minWidth, maxWidth: constraints.maxWidth);
            // whether the ellipsis leaves [run] whole: the character after it is still laid out. The ellipsis folds
            // into the box of the last character it keeps, so a cut run's box alone can't tell
            bool uncut(Match run) =>
                !measure.didExceedMaxLines ||
                run.end < text.length &&
                    measure
                        .getBoxesForSelection(TextSelection(baseOffset: run.end, extentOffset: run.end + 1))
                        .isNotEmpty;

            final boxes = [
              for (final run in runs)
                // the whole line's height, as a slot's text takes it; a run the line breaks, the last line leaves out
                // or the ellipsis cuts stays drawn in the paragraph
                switch (measure.getBoxesForSelection(
                  TextSelection(baseOffset: run.start, extentOffset: run.end),
                  boxHeightStyle: BoxHeightStyle.max,
                )) {
                  [final box] when box.bottom <= measure.height + _slack && uncut(run) => box,
                  _ => null,
                },
            ];
            measure.dispose();
            final spans = <TextSpan>[];
            var at = 0;
            for (final (r, run) in runs.indexed) {
              if (run.start > at) spans.add(TextSpan(text: text.substring(at, run.start)));
              spans.add(TextSpan(text: run[0], style: boxes[r] == null ? null : clear));
              at = run.end;
            }
            if (at < text.length) spans.add(TextSpan(text: text.substring(at)));
            // the paragraph takes the constraints the measure took, so the runs' boxes lie where it draws them
            return Stack(
              fit: StackFit.passthrough,
              children: [
                RichText(
                  text: TextSpan(style: drawn, children: spans),
                  textDirection: direction,
                  textScaler: scaler,
                  maxLines: maxLines,
                  overflow: overflow,
                ),
                for (final (r, run) in runs.indexed)
                  if (boxes[r] case final box?)
                    Positioned(
                      left: box.left,
                      top: box.top,
                      child: Directionality(
                        // counted from the end, as the digits of a run are, so a new run before the others rolls in
                        key: ValueKey('run-${runs.length - 1 - r}'),
                        textDirection: TextDirection.ltr,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (final (i, ch) in run[0]!.characters.indexed)
                              _Slot(
                                key: ValueKey('slot-${run[0]!.characters.length - 1 - i}'),
                                char: ch,
                                style: drawn,
                                reduced: reduced,
                              ),
                          ],
                        ),
                      ),
                    ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The ellipsis that ends a cut last line.
const String _ellipsis = '…';

/// How far a run's box may reach past the paragraph's measured height and still count as shown.
const double _slack = .5;

/// Answers the intrinsic sizes and the dry layout of [text] laid out as a paragraph, for the [LayoutBuilder] under it,
/// which can't: a text with words between its numbers can then sit in an [IntrinsicWidth].
class _ParagraphIntrinsics extends SingleChildRenderObjectWidget {
  const _ParagraphIntrinsics({
    required this.text,
    required this.direction,
    required this.scaler,
    required this.maxLines,
    required super.child,
  });

  final InlineSpan text;
  final TextDirection direction;
  final TextScaler scaler;
  final int? maxLines;

  @override
  _RenderParagraphIntrinsics createRenderObject(BuildContext context) => _RenderParagraphIntrinsics(
    TextPainter(
      text: text,
      textDirection: direction,
      textScaler: scaler,
      maxLines: maxLines,
      ellipsis: maxLines == null ? null : _ellipsis,
    ),
  );

  @override
  void updateRenderObject(BuildContext context, _RenderParagraphIntrinsics renderObject) =>
      renderObject.configure(text: text, direction: direction, scaler: scaler, maxLines: maxLines);
}

class _RenderParagraphIntrinsics extends RenderProxyBox {
  _RenderParagraphIntrinsics(this._painter);

  final TextPainter _painter;

  void configure({
    required InlineSpan text,
    required TextDirection direction,
    required TextScaler scaler,
    required int? maxLines,
  }) {
    if (_painter.text == text &&
        _painter.textDirection == direction &&
        _painter.textScaler == scaler &&
        _painter.maxLines == maxLines) {
      return;
    }
    _painter
      ..text = text
      ..textDirection = direction
      ..textScaler = scaler
      ..maxLines = maxLines
      ..ellipsis = maxLines == null ? null : _ellipsis;
    markNeedsLayout();
  }

  /// The painter laid out in [width] at most, and at least [min].
  TextPainter _laidOut(double width, {double min = 0}) => _painter..layout(minWidth: min, maxWidth: width);

  @override
  double computeMinIntrinsicWidth(double height) => _laidOut(double.infinity).minIntrinsicWidth;

  @override
  double computeMaxIntrinsicWidth(double height) => _laidOut(double.infinity).maxIntrinsicWidth;

  @override
  double computeMinIntrinsicHeight(double width) => _laidOut(width).height;

  @override
  double computeMaxIntrinsicHeight(double width) => _laidOut(width).height;

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      constraints.constrain(_laidOut(constraints.maxWidth, min: constraints.minWidth).size);

  @override
  void dispose() {
    _painter.dispose();
    super.dispose();
  }
}

class _Slot extends StatelessWidget {
  const _Slot({super.key, required this.char, required this.style, required this.reduced});

  final String char;
  final TextStyle style;
  final bool reduced;

  @override
  Widget build(BuildContext context) {
    final current = ValueKey(char);
    return ClipRect(
      child: AnimatedSwitcher(
        duration: reduced ? Duration.zero : SheenRollingDigits.duration,
        switchInCurve: SheenMotion.easeOut,
        switchOutCurve: SheenMotion.easeIn,
        layoutBuilder: (cur, previous) => Stack(alignment: Alignment.center, children: [...previous, ?cur]),
        transitionBuilder: (child, a) {
          // the incoming character comes up from below; the outgoing one (played backwards) leaves upward
          final incoming = child.key == current;
          final from = Offset(0, incoming ? SheenRollingDigits.rise : -SheenRollingDigits.rise);
          return FadeTransition(
            opacity: a,
            child: SlideTransition(
              position: Tween(begin: from, end: Offset.zero).animate(a),
              child: child,
            ),
          );
        },
        child: Text(char, key: current, style: style),
      ),
    );
  }
}
