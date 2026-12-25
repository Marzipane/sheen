import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';
import 'package:sheen/src/widgets/beside_or_under.dart' show textWidths;

import '../helpers.dart';

/// [child] with the phone's Bold Text setting on: a Text then sets every word bold, which is wider than regular type.
Widget _bold(Widget child) => Builder(
  builder: (context) => MediaQuery(data: MediaQuery.of(context).copyWith(boldText: true), child: child),
);

void main() {
  setUpAll(loadPhoneFonts);

  testWidgets('a word is measured as wide as the Text beside it draws it', (t) async {
    const style = TextStyle(fontSize: 12, fontWeight: FontWeight.w400);
    final widths = <bool, double>{};
    for (final on in [false, true]) {
      late double measured;
      final text = Builder(
        builder: (context) {
          measured = textWidths(context, 'Recommendations', style).line;
          return const Text('Recommendations', style: style);
        },
      );
      await t.pumpWidget(host(on ? _bold(text) : text, theme: phoneFontTheme));
      expect(measured, moreOrLessEquals(t.getSize(find.text('Recommendations')).width), reason: 'bold text $on');
      widths[on] = measured;
    }
    expect(widths[true], greaterThan(widths[false]!));
  });

  testWidgets('with Bold Text on, no word of a tile breaks at the largest text sizes', (t) async {
    const stats = [
      SheenStat(value: '12', label: 'Recommendations'),
      SheenStat(value: '3', label: 'Left'),
      SheenStat(value: '4.9', label: 'Rating'),
    ];
    var beside = 0;
    for (var width = 280.0; width <= 420; width += 2) {
      await t.pumpWidget(
        host(
          _bold(
            SizedBox(
              width: width,
              child: const SheenStatRow(stats: stats),
            ),
          ),
          theme: phoneFontTheme,
          textScale: 1.35,
        ),
      );
      expect(wordsSplit(t, find.byType(SheenStatRow)), isEmpty, reason: '$width wide');
      if (t.getTopLeft(find.text('12')).dy == t.getTopLeft(find.text('3')).dy) beside++;
    }
    expect(beside, inExclusiveRange(0, 71), reason: 'the widths cover one tile and two tiles to a line');
  });
}
