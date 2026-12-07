import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

// The test font sets every glyph, the space included, as a square of its size.

// alone in a 360 bar, at 17 (glass) or 16 (satin) points, this label needs two lines: "Continue to the" and
// "payment details"
const _long = 'Continue to the payment details';

// beside a figure in a 360 bar, the row is 360 - 22 - 10 = 328 wide and the button may take 328 - 10 - 119 = 199 of
// it; on one line this label's button is wider than that, so it moves under the figure, and fits there on one line
const _pay = 'Continue to pay';

/// The width the figure keeps beside a two-line action: the web bar's text column, 7em of its 17-point text.
const double _figureMin = 7 * 17;

Widget _bar(
  String label, {
  String? value,
  String? caption = '2 nights',
  Widget? leading,
  SheenLabelLines? lines,
  double width = 360,
  SheenPrimaryVariant variant = SheenPrimaryVariant.glass,
}) => SizedBox(
  width: width,
  child: lines == null
      ? SheenActionBar(
          value: value,
          caption: value == null ? null : caption,
          leading: leading,
          actionLabel: label,
          onAction: () {},
          variant: variant,
        )
      : SheenActionBar(
          value: value,
          caption: value == null ? null : caption,
          leading: leading,
          actionLabel: label,
          onAction: () {},
          variant: variant,
          labelLines: lines,
        ),
);

RenderParagraph _paragraph(WidgetTester t, String label) => t.renderObject<RenderParagraph>(find.text(label));

/// The lines [label] takes.
int _lines(WidgetTester t, String label) => _paragraph(
  t,
  label,
).getBoxesForSelection(TextSelection(baseOffset: 0, extentOffset: label.length)).map((b) => b.top).toSet().length;

Rect _rect(WidgetTester t, Type type) => t.getRect(find.byType(type));

/// The width of [label]'s button on one line, beside a figure in a wide bar.
Future<double> _oneLineWidth(WidgetTester t, String label, SheenPrimaryVariant variant) async {
  await t.pumpWidget(host(_bar(label, value: '€ 1,240', width: 700, variant: variant)));
  expect(_lines(t, label), 1);
  return _rect(t, SheenPrimaryButton).width;
}

void main() {
  group('SheenActionBar.labelLines', () {
    testWidgets('one by default: a long label keeps one line and the bar its 72', (t) async {
      await t.pumpWidget(host(_bar(_long)));
      expect(t.widget<SheenActionBar>(find.byType(SheenActionBar)).labelLines, SheenLabelLines.one);
      expect(t.widget<SheenPrimaryButton>(find.byType(SheenPrimaryButton)).labelLines, SheenLabelLines.one);
      expect(_lines(t, _long), 1);
      expect(_paragraph(t, _long).didExceedMaxLines, isTrue, reason: 'it ends in an ellipsis');
      expect(_rect(t, SheenActionBar).height, 72);

      await t.pumpWidget(host(_bar(_pay, value: '€ 1,240')));
      expect(_lines(t, _pay), 1);
      expect(_rect(t, SheenActionBar).height, 72);
    });

    for (final variant in SheenPrimaryVariant.values) {
      testWidgets('two, the action alone ($variant): the label wraps and the bar grows, 10 around the button', (
        t,
      ) async {
        await t.pumpWidget(host(_bar(_long, lines: SheenLabelLines.two, variant: variant)));
        expect(t.widget<SheenPrimaryButton>(find.byType(SheenPrimaryButton)).labelLines, SheenLabelLines.two);
        expect(_lines(t, _long), 2);
        expect(_paragraph(t, _long).didExceedMaxLines, isFalse, reason: 'nothing is cut');
        final bar = _rect(t, SheenActionBar);
        final button = _rect(t, SheenPrimaryButton);
        expect(bar.height, greaterThan(72));
        expect(button.top - bar.top, moreOrLessEquals(10));
        expect(bar.bottom - button.bottom, moreOrLessEquals(10), reason: 'the bar does not clip its button');
      });
    }

    for (final variant in SheenPrimaryVariant.values) {
      for (final dir in TextDirection.values) {
        testWidgets('two, beside a figure, a button that does not fit ($variant, $dir): it moves under the figure, '
            '8 below it at the end, on one line at its own width', (t) async {
          final own = await _oneLineWidth(t, _pay, variant);
          await t.pumpWidget(
            host(
              _bar(_pay, value: '€ 1,240', lines: SheenLabelLines.two, variant: variant),
              direction: dir,
            ),
          );
          expect(_lines(t, _pay), 1);
          expect(_paragraph(t, _pay).didExceedMaxLines, isFalse);
          final bar = _rect(t, SheenActionBar);
          final button = _rect(t, SheenPrimaryButton);
          final figure = _rect(t, SheenRollingDigits);
          final caption = t.getRect(find.text('2 nights'));
          expect(own + 10 + _figureMin, greaterThan(360 - 22 - 10), reason: 'it does not fit beside the figure');
          expect(button.width, moreOrLessEquals(own), reason: 'its own width, not stretched');
          expect(button.top - caption.bottom, moreOrLessEquals(8), reason: 'the web bar\'s row gap');
          expect(figure.top - bar.top, moreOrLessEquals(10));
          expect(bar.bottom - button.bottom, moreOrLessEquals(10), reason: 'the bar does not clip its button');
          expect(bar.height, moreOrLessEquals(10 + (caption.bottom - figure.top) + 8 + button.height + 10));
          if (dir == TextDirection.ltr) {
            expect(button.right, moreOrLessEquals(bar.right - 10));
            expect(figure.left, moreOrLessEquals(bar.left + 22));
          } else {
            expect(button.left, moreOrLessEquals(bar.left + 10));
            expect(figure.right, moreOrLessEquals(bar.right - 22));
          }
        });
      }
    }

    for (final variant in SheenPrimaryVariant.values) {
      testWidgets('two with a label that fits ($variant): the bar lays out as with one line', (t) async {
        for (final value in [null, '€ 1,240']) {
          await t.pumpWidget(host(_bar('Book', value: value, variant: variant)));
          final (bar, button) = (_rect(t, SheenActionBar), _rect(t, SheenPrimaryButton));
          final figure = value == null ? null : _rect(t, SheenRollingDigits);
          await t.pumpWidget(host(_bar('Book', value: value, variant: variant, lines: SheenLabelLines.two)));
          expect(_rect(t, SheenActionBar), bar, reason: 'value $value');
          expect(_rect(t, SheenPrimaryButton), button, reason: 'value $value');
          if (figure != null) expect(_rect(t, SheenRollingDigits), figure);
          expect(_lines(t, 'Book'), 1);
        }
      });
    }

    for (final variant in SheenPrimaryVariant.values) {
      for (final dir in TextDirection.values) {
        testWidgets('two beside a figure: the button stays beside it while it leaves the figure 119 ($variant, '
            '$dir)', (t) async {
          const label = 'Book now';
          final own = await _oneLineWidth(t, label, variant);
          // the narrowest bar that keeps the button beside the figure: 22, 119, 10, the button and 10
          final fits = 22 + _figureMin + 10 + own + 10;
          for (final (width, beside) in [(fits, true), (fits - 1, false)]) {
            await t.pumpWidget(
              host(
                _bar(label, value: '€ 1,240', lines: SheenLabelLines.two, variant: variant, width: width),
                direction: dir,
              ),
            );
            final bar = _rect(t, SheenActionBar);
            final button = _rect(t, SheenPrimaryButton);
            final figure = _rect(t, SheenRollingDigits);
            expect(_lines(t, label), 1, reason: 'width $width');
            expect(button.width, moreOrLessEquals(own), reason: 'width $width');
            expect(button.top > figure.bottom, !beside, reason: 'width $width');
            if (beside) expect(bar.height, 72, reason: 'width $width');
          }
        });
      }
    }

    for (final variant in SheenPrimaryVariant.values) {
      testWidgets('two beside a figure, a label wider than the whole line ($variant): it wraps to two lines under the '
          'figure, as wide as the line', (t) async {
        await t.pumpWidget(host(_bar(_long, value: '€ 1,240', lines: SheenLabelLines.two, variant: variant)));
        expect(_lines(t, _long), 2);
        expect(_paragraph(t, _long).didExceedMaxLines, isFalse, reason: 'nothing is cut');
        final bar = _rect(t, SheenActionBar);
        final button = _rect(t, SheenPrimaryButton);
        expect(button.width, moreOrLessEquals(360 - 22 - 10));
        expect(button.top - t.getRect(find.text('2 nights')).bottom, moreOrLessEquals(8));
        expect(bar.bottom - button.bottom, moreOrLessEquals(10));
      });
    }

    for (final dir in TextDirection.values) {
      testWidgets('two with a leading widget or a figure with no caption: the same rule ($dir)', (t) async {
        const note = 'Arrives in 12 min';
        final ltr = dir == TextDirection.ltr;
        await t.pumpWidget(
          host(
            // the note at the start of the leading widget's line
            _bar(
              _pay,
              leading: const Row(children: [Text(note)]),
              lines: SheenLabelLines.two,
            ),
            direction: dir,
          ),
        );
        var bar = _rect(t, SheenActionBar);
        var button = _rect(t, SheenPrimaryButton);
        final leading = t.getRect(find.text(note));
        expect(_lines(t, _pay), 1);
        expect(button.top - leading.bottom, moreOrLessEquals(8));
        expect(ltr ? button.right : button.left, moreOrLessEquals(ltr ? bar.right - 10 : bar.left + 10));
        expect(ltr ? leading.left : leading.right, moreOrLessEquals(ltr ? bar.left + 22 : bar.right - 22));

        await t.pumpWidget(
          host(
            _bar(_pay, value: '€ 1,240', caption: null, lines: SheenLabelLines.two),
            direction: dir,
          ),
        );
        bar = _rect(t, SheenActionBar);
        button = _rect(t, SheenPrimaryButton);
        expect(button.top - _rect(t, SheenRollingDigits).bottom, moreOrLessEquals(8));
        expect(bar.bottom - button.bottom, moreOrLessEquals(10));
      });
    }

    testWidgets('two beside a figure keeps its layout at a large text size, as the bar keeps its text', (t) async {
      final rects = <List<Rect>>[];
      for (final scale in [1.0, 2.0]) {
        for (final label in ['Book', _pay]) {
          await t.pumpWidget(
            host(
              _bar(label, value: '€ 1,240', lines: SheenLabelLines.two),
              textScale: scale,
            ),
          );
          rects.add([_rect(t, SheenActionBar), _rect(t, SheenPrimaryButton), _rect(t, SheenRollingDigits)]);
        }
      }
      expect(rects[2], rects[0]);
      expect(rects[3], rects[1]);
    });
  });
}
