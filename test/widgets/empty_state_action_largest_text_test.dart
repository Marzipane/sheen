import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// A phone-wide page, in a scroll view, whose empty state offers two ways out, as a day with no free time does. The
/// labels may take two lines, as a label that can be long in another language does.
Widget _page() => SingleChildScrollView(
  child: SizedBox(
    width: 361,
    child: SheenEmptyState(
      icon: SheenIcons.calendar,
      title: 'No times on Sunday',
      message: 'Every time is booked.',
      action: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheenPrimaryButton(label: 'See Monday', expand: true, labelLines: SheenLabelLines.two, onPressed: () {}),
          const SizedBox(height: SheenSpace.s),
          SheenSecondaryButton(
            label: 'Request a call-back',
            expand: true,
            labelLines: SheenLabelLines.two,
            onPressed: () {},
          ),
        ],
      ),
    ),
  ),
);

/// The labels under [within] that their lines cut short.
List<String> _cut(WidgetTester t, Finder within) => [
  for (final paragraph in t.renderObjectList<RenderParagraph>(
    find.descendant(of: within, matching: find.byWidgetPredicate((w) => w is RichText)),
  ))
    if (paragraph.didExceedMaxLines) paragraph.text.toPlainText(),
];

void main() {
  setUpAll(loadPhoneFonts);

  testWidgets('at the largest text an empty state\'s action takes the page\'s width, its labels whole', (t) async {
    await t.pumpWidget(host(_page(), textScale: largestTextScale, theme: phoneFontTheme));
    final action = find.byType(SheenSecondaryButton);
    expect(t.getSize(action).width, 361);
    expect(_cut(t, action), isEmpty);
  });

  testWidgets('at the default size an empty state\'s action keeps its 280 point width, as before', (t) async {
    await t.pumpWidget(host(_page(), theme: phoneFontTheme));
    expect(t.getSize(find.byType(SheenSecondaryButton)).width, 280);
  });

  testWidgets('below the default size an empty state\'s action keeps its 280 point width', (t) async {
    await t.pumpWidget(host(_page(), textScale: .85, theme: phoneFontTheme));
    expect(t.getSize(find.byType(SheenSecondaryButton)).width, 280);
  });
}
