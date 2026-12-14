import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// A settings row with a value, as an account page lists its language, 361 wide.
Widget _row(String title, String value) => SingleChildScrollView(
  child: SizedBox(
    width: 361,
    child: SheenListRow(icon: SheenIcons.globe, title: title, value: value, onTap: () {}),
  ),
);

void main() {
  setUpAll(loadPhoneFonts);

  for (final (title, value, direction, fits) in [
    ('Language', 'English', TextDirection.ltr, false),
    // in this font the Arabic name fits its share of the row, so it keeps its place at the end, whole
    ('اللغة', 'العربية', TextDirection.rtl, true),
    ('Repeats', 'Every second Tuesday morning', TextDirection.ltr, false),
  ]) {
    testWidgets(
      'at the largest text "$value" is never cut${fits ? '' : ': it goes under the title, wrapping between words'}',
      (t) async {
        await t.pumpWidget(
          host(_row(title, value), textScale: largestTextScale, theme: phoneFontTheme, direction: direction),
        );
        expect(t.takeException(), isNull);
        expect(
          t.renderObject<RenderParagraph>(find.text(value)).didExceedMaxLines,
          isFalse,
          reason: 'the value was cut',
        );
        expect(wordsSplit(t, find.byType(SheenListRow)), isEmpty);
        if (!fits) {
          expect(t.widget<Text>(find.text(value)).overflow, isNot(TextOverflow.ellipsis));
          expect(t.getRect(find.text(value)).top, greaterThanOrEqualTo(t.getRect(find.text(title)).bottom));
        }
      },
    );
  }

  testWidgets('at the usual text size the value stays on the title\'s line, one line, at the end', (t) async {
    await t.pumpWidget(host(_row('Language', 'English'), theme: phoneFontTheme));
    final title = t.getRect(find.text('Language'));
    final value = t.getRect(find.text('English'));
    final text = t.widget<Text>(find.text('English'));
    expect((text.maxLines, text.overflow), (1, TextOverflow.ellipsis));
    expect(value.center.dy, moreOrLessEquals(title.center.dy, epsilon: 1));
    expect(value.left, greaterThan(title.right));
  });
}
