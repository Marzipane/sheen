import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _labels = ['Ironing', 'Inside fridge', 'Balcony', 'Windows (inside)'];

Widget _row() => SingleChildScrollView(
  child: SizedBox(
    width: 361,
    child: SheenChipRow(
      layout: SheenChipLayout.wrap,
      children: [for (final l in _labels) SheenChip(label: l, selected: false, onTap: () {})],
    ),
  ),
);

void main() {
  setUpAll(loadPhoneFonts);

  testWidgets('at the largest text a wrapping row\'s chip wraps a long label inside the capsule, with no ellipsis', (
    t,
  ) async {
    await t.pumpWidget(host(_row(), textScale: largestTextScale, theme: phoneFontTheme));
    for (final l in _labels) {
      expect(t.renderObject<RenderParagraph>(find.text(l)).didExceedMaxLines, isFalse, reason: '$l is cut');
    }
    expect(wordsSplit(t, find.byType(SheenChipRow)), isEmpty);
    // the label stays inside its capsule
    final face = t.getRect(
      find.descendant(
        of: find.widgetWithText(SheenChip, 'Windows (inside)'),
        matching: find.byKey(const ValueKey('sheen-chip-face')),
      ),
    );
    final label = t.getRect(find.text('Windows (inside)'));
    expect(face.top, lessThanOrEqualTo(label.top));
    expect(face.bottom, greaterThanOrEqualTo(label.bottom));
  });

  testWidgets('at the default size a chip keeps its one-line capsule', (t) async {
    await t.pumpWidget(host(_row(), theme: phoneFontTheme));
    final face = t.getRect(
      find.descendant(
        of: find.widgetWithText(SheenChip, 'Windows (inside)'),
        matching: find.byKey(const ValueKey('sheen-chip-face')),
      ),
    );
    expect(face.height, SheenControlSize.chip);
  });
}
