import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

Finder _face(String label) =>
    find.ancestor(of: find.text(label), matching: find.byKey(const ValueKey('sheen-chip-face')));

Widget _chips({SheenChipSize size = SheenChipSize.regular}) => SingleChildScrollView(
  child: SheenChipRow(
    layout: SheenChipLayout.wrap,
    children: [
      SheenChip(label: 'Home cleaning', selected: false, size: size, onTap: () {}),
      SheenChip(label: 'All', selected: true, size: size, onTap: () {}),
    ],
  ),
);

void main() {
  setUpAll(loadPhoneFonts);

  for (final size in SheenChipSize.values) {
    testWidgets('at the largest text a ${size.name} chip grows with its label, which keeps every line whole', (
      t,
    ) async {
      await t.pumpWidget(
        host(
          _chips(size: size),
          textScale: largestTextScale,
          theme: phoneFontTheme,
        ),
      );
      for (final label in ['Home cleaning', 'All']) {
        final words = t.renderObject<RenderParagraph>(find.text(label));
        // the height its line needs, not the height the capsule gave it
        final needs = words.getMaxIntrinsicHeight(words.size.width);
        expect(t.getSize(_face(label)).height, greaterThanOrEqualTo(needs), reason: label);
      }
    });

    testWidgets('at the default size a ${size.name} chip keeps its height', (t) async {
      await t.pumpWidget(host(_chips(size: size), theme: phoneFontTheme));
      final at1 = t.getSize(_face('All')).height;
      await t.pumpWidget(host(_chips(size: size), textScale: 0.9, theme: phoneFontTheme));
      expect(t.getSize(_face('All')).height, at1, reason: 'a smaller text never shrinks the capsule');
    });
  }
}
