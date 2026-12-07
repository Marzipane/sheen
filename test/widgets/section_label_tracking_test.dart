import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

// The test font sets every glyph as a square of its size: "NEXT" at 13 points is 52 wide before its letter spacing,
// which Flutter adds after each of its four letters.

TextStyle _style(WidgetTester t) => t.widget<Text>(find.text('NEXT')).style!;

/// The width the label's letters take, whatever the box they sit in.
double _textWidth(WidgetTester t) =>
    t.renderObject<RenderParagraph>(find.text('NEXT')).getMaxIntrinsicWidth(double.infinity);

Widget _label({String? action}) => SizedBox(
  width: 320,
  child: SheenSectionLabel('Next', actionLabel: action, onAction: action == null ? null : () {}),
);

void main() {
  group('SheenSectionLabel letter spacing', () {
    for (final action in [null, 'See all']) {
      testWidgets('left to right: .06em, 0.78 at 13 (action: $action)', (t) async {
        await t.pumpWidget(host(_label(action: action)));
        final style = _style(t);
        expect(style.fontSize, 13);
        expect(style.letterSpacing, moreOrLessEquals(.06 * 13));
        // the engine lays text out in single precision
        expect(_textWidth(t), moreOrLessEquals(4 * 13 + 4 * .06 * 13, epsilon: .001));
        // the rest of the label as before
        expect(style.fontWeight, FontWeight.w600);
        expect(style.color, SheenColors.light().textSecondary);
      });

      testWidgets('right to left: none, so joined letters stay joined (action: $action)', (t) async {
        await t.pumpWidget(host(_label(action: action), direction: TextDirection.rtl));
        expect(_style(t).letterSpacing, 0);
        expect(_textWidth(t), 4 * 13);
      });
    }

    testWidgets('at a larger text size the spacing stays .06 of the style\'s size', (t) async {
      await t.pumpWidget(host(_label(), textScale: 2));
      final style = _style(t);
      expect(style.letterSpacing, moreOrLessEquals(.06 * style.fontSize!));
    });
  });
}
