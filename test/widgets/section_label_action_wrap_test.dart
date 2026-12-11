import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

Widget _label() => SingleChildScrollView(
  child: SizedBox(
    width: 361,
    child: SheenSectionLabel('Today · 5 new', actionLabel: 'Mark all read', onAction: () {}),
  ),
);

void main() {
  setUpAll(loadPhoneFonts);

  testWidgets('at the largest text the action goes under the label, and no word splits', (t) async {
    await t.pumpWidget(host(_label(), textScale: largestTextScale, theme: phoneFontTheme));
    expect(wordsSplit(t, find.byType(SheenSectionLabel)), isEmpty);
    expect(
      t.getRect(find.text('Mark all read')).top,
      greaterThanOrEqualTo(t.getRect(find.text('TODAY · 5 NEW')).bottom),
    );
  });

  testWidgets('at the default size the action ends the label line, on its baseline', (t) async {
    await t.pumpWidget(host(_label(), theme: phoneFontTheme));
    final label = t.getRect(find.text('TODAY · 5 NEW'));
    final action = t.getRect(find.text('Mark all read'));
    expect(action.left, greaterThan(label.right));
    expect(action.bottom, closeTo(label.bottom, 2));
  });
}
