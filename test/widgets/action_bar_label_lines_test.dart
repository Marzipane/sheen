import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

// The test font sets every glyph, the space included, as a square of its size.

// alone in a 360 bar, at 17 (glass) or 16 (satin) points, this label needs two lines: "Continue to the" and
// "payment details"
const _long = 'Continue to the payment details';

// beside a figure in a 360 bar, the button may take 360 - 22 - 10 - 10 - 119 = 199 of the row, and its label
// 199 - 44 = 155: "Continue" and "to pay" on two lines
const _pay = 'Continue to pay';

/// The width the figure keeps beside a two-line action: the web bar's text column, 7em of its 17-point text.
const double _figureMin = 7 * 17;

Widget _bar(
  String label, {
  String? value,
  SheenLabelLines? lines,
  double width = 360,
  SheenPrimaryVariant variant = SheenPrimaryVariant.glass,
}) => SizedBox(
  width: width,
  child: lines == null
      ? SheenActionBar(
          value: value,
          caption: value == null ? null : '2 nights',
          actionLabel: label,
          onAction: () {},
          variant: variant,
        )
      : SheenActionBar(
          value: value,
          caption: value == null ? null : '2 nights',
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
        testWidgets('two, beside a figure ($variant, $dir): the figure keeps 7em, the label wraps beside it, the bar '
            'grows', (t) async {
          await t.pumpWidget(
            host(
              _bar(_pay, value: '€ 1,240', lines: SheenLabelLines.two, variant: variant),
              direction: dir,
            ),
          );
          expect(_lines(t, _pay), 2);
          expect(_paragraph(t, _pay).didExceedMaxLines, isFalse);
          final bar = _rect(t, SheenActionBar);
          final button = _rect(t, SheenPrimaryButton);
          final figure = _rect(t, SheenRollingDigits);
          // the row: 22 at the start, 10 at the end, 10 between the figure's column and the button
          expect(button.width, moreOrLessEquals(360 - 22 - 10 - 10 - _figureMin));
          expect(bar.height, greaterThan(72));
          expect(button.top - bar.top, moreOrLessEquals(10));
          expect(bar.bottom - button.bottom, moreOrLessEquals(10));
          expect(figure.width, greaterThan(0));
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
  });
}
