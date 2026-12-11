import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// A refund's steps, each with its day at the end, on a phone-wide page in a scroll view.
Widget _timeline() => const SingleChildScrollView(
  child: SizedBox(
    width: 345,
    child: SheenTimeline(
      steps: [
        SheenTimelineStep('Refund approved', state: SheenStepState.done, detail: 'By Finance', time: 'Sat 3 Oct'),
        SheenTimelineStep('Sent by Stripe', state: SheenStepState.done, detail: 'Refund re_3Qx7Hq', time: 'Sat 3 Oct'),
        SheenTimelineStep(
          'On your statement',
          state: SheenStepState.current,
          detail: 'Usually 5 to 10 working days',
          time: 'By Fri 16 Oct',
        ),
      ],
    ),
  ),
);

void main() {
  setUpAll(loadPhoneFonts);

  testWidgets('at the largest text no step label or detail breaks inside a word', (t) async {
    await t.pumpWidget(host(_timeline(), textScale: largestTextScale, theme: phoneFontTheme));
    expect(wordsSplit(t, find.byType(SheenTimeline)), isEmpty);
  });

  testWidgets('at the largest text a time with no room beside its label goes under it', (t) async {
    await t.pumpWidget(host(_timeline(), textScale: largestTextScale, theme: phoneFontTheme));
    final label = t.getRect(find.text('On your statement'));
    expect(t.getRect(find.text('By Fri 16 Oct')).top, greaterThanOrEqualTo(label.top + 1));
  });

  testWidgets('at the default size a time sits beside its label, on its line', (t) async {
    await t.pumpWidget(host(_timeline(), theme: phoneFontTheme));
    expect(t.getRect(find.text('By Fri 16 Oct')).top, t.getRect(find.text('On your statement')).top);
  });
}
