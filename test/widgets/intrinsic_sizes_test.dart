import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// The widgets that change their layout at the largest text sizes, each as a page sets it.
final _widgets = <String, Widget>{
  'SheenKeyValueCard': const SheenKeyValueCard(
    rows: [SheenKeyValue('Supplier', 'Northwind Cleaning Services LLC'), SheenKeyValue('Total', 'AED 212.27')],
  ),
  'SheenSectionLabel with an action': SheenSectionLabel('Today', actionLabel: 'See all 18', onAction: () {}),
  'SheenDayCalendar': SheenDayCalendar(
    month: DateTime(2026, 12),
    weekdayLabels: const ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
    onDay: (_) {},
  ),
  'SheenTimeline with times': const SheenTimeline(
    steps: [SheenTimelineStep('Refund approved', state: SheenStepState.done, detail: 'By Finance', time: 'Sat 3 Oct')],
  ),
  'SheenEmptyState with an action': SheenEmptyState(
    icon: SheenIcons.calendar,
    title: 'No times on Sunday',
    action: SheenSecondaryButton(label: 'Request a call-back', expand: true, onPressed: () {}),
  ),
};

void main() {
  setUpAll(loadPhoneFonts);

  for (final MapEntry(key: name, value: widget) in _widgets.entries) {
    for (final scale in [1.0, largestTextScale]) {
      testWidgets('$name answers its intrinsic height inside an IntrinsicHeight, at text scale $scale', (t) async {
        await t.pumpWidget(
          host(
            SizedBox(width: 361, child: IntrinsicHeight(child: widget)),
            textScale: scale,
            theme: phoneFontTheme,
          ),
        );
        expect(t.takeException(), isNull);
        expect(t.getSize(find.byType(IntrinsicHeight)).height, greaterThan(0));
      });

      testWidgets('$name answers its intrinsic width inside an IntrinsicWidth, at text scale $scale', (t) async {
        await t.pumpWidget(
          host(
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 361),
              child: IntrinsicWidth(child: widget),
            ),
            textScale: scale,
            theme: phoneFontTheme,
          ),
        );
        expect(t.takeException(), isNull);
        expect(t.getSize(find.byType(IntrinsicWidth)).width, greaterThan(0));
      });
    }
  }
}
