import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// A full-width button on a 402-point phone, its page's sides taken off.
const _phoneRow = 361.0;

/// The phone's own fonts at its largest text size: labels this long need more than one line of the row.
Widget _phone(Widget button) => host(
  SizedBox(width: _phoneRow, child: button),
  textScale: largestTextScale,
  theme: phoneFontTheme,
);

void main() {
  setUpAll(loadPhoneFonts);

  final buttons = <String, Widget Function(String)>{
    'SheenPrimaryButton': (label) => SheenPrimaryButton(label: label, expand: true, onPressed: () {}),
    'SheenSecondaryButton': (label) => SheenSecondaryButton(label: label, expand: true, onPressed: () {}),
  };

  for (final MapEntry(key: type, value: button) in buttons.entries) {
    for (final label in ['Notify me when you arrive', 'Use another address']) {
      testWidgets('$type at the largest text: "$label" wraps between words, whole, centred, and the button grows', (
        t,
      ) async {
        await t.pumpWidget(_phone(button(label)));
        expect(t.takeException(), isNull);
        final paragraph = t.renderObject<RenderParagraph>(find.text(label));
        expect(paragraph.didExceedMaxLines, isFalse, reason: 'the label was cut');
        expect(t.widget<Text>(find.text(label)).overflow, isNot(TextOverflow.ellipsis));
        expect(wordsSplit(t, find.byWidgetPredicate((w) => w.runtimeType.toString() == type)), isEmpty);
        final text = t.getRect(find.text(label));
        final box = t.getRect(find.byWidgetPredicate((w) => w.runtimeType.toString() == type));
        // more than one line, inside the button, centred in it
        expect(paragraph.size.height, greaterThan(paragraph.preferredLineHeight * 1.5));
        expect(box.top, lessThan(text.top));
        expect(box.bottom, greaterThan(text.bottom));
        expect(text.center.dx, moreOrLessEquals(box.center.dx, epsilon: 1));
      });
    }
  }

  for (final MapEntry(key: type, value: button) in buttons.entries) {
    testWidgets('$type just above the usual text size: a label that fits keeps its one line', (t) async {
      await t.pumpWidget(
        host(
          SizedBox(width: _phoneRow, child: button('Continue')),
          textScale: 1.1,
          theme: phoneFontTheme,
        ),
      );
      final paragraph = t.renderObject<RenderParagraph>(find.text('Continue'));
      expect(paragraph.didExceedMaxLines, isFalse);
      expect(paragraph.size.height, lessThan(paragraph.preferredLineHeight * 1.5), reason: 'the label took two lines');
    });
  }
}
