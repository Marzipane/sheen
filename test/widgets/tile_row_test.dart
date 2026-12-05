import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

Widget tileRow({Widget? end}) => SizedBox(
  width: 307,
  child: SheenTileRow(
    icon: SheenIcons.sofa,
    caption: 'Tomorrow',
    title: 'Sofa & carpet',
    foot: '10:00 to 13:00',
    end: end,
  ),
);

TextStyle styleOf(WidgetTester t, String text) => t.widget<Text>(find.text(text)).style!;

void main() {
  testWidgets('the glyph tile: 30 across, 8-point corners, accent fill, a white 18-point glyph', (t) async {
    await t.pumpWidget(host(const SheenGlyphTile(icon: SheenIcons.sofa)));
    expect(t.getSize(find.byType(SheenGlyphTile)), const Size(30, 30));
    final box =
        t
                .widget<Container>(find.descendant(of: find.byType(SheenGlyphTile), matching: find.byType(Container)))
                .decoration!
            as BoxDecoration;
    expect(box.color, SheenColors.light().accent);
    expect(box.borderRadius, BorderRadius.circular(8));
    final glyph = t.widget<SheenIcon>(find.byType(SheenIcon));
    expect((glyph.size, glyph.color), (18, const Color(0xFFFFFFFF)));
  });

  testWidgets('a round tile in a colour of its own', (t) async {
    await t.pumpWidget(
      host(const SheenGlyphTile(icon: SheenIcons.check, color: SheenTint.green, shape: BoxShape.circle)),
    );
    final box =
        t
                .widget<Container>(find.descendant(of: find.byType(SheenGlyphTile), matching: find.byType(Container)))
                .decoration!
            as BoxDecoration;
    expect((box.color, box.shape, box.borderRadius), (SheenTint.green, BoxShape.circle, null));
  });

  testWidgets('caption, title and foot in the type scale, the muted lines in the secondary text colour', (t) async {
    await t.pumpWidget(host(tileRow()));
    final c = SheenColors.light();
    final type = SheenType.material;
    expect(styleOf(t, 'Tomorrow').fontSize, type.caption.fontSize);
    expect(styleOf(t, 'Tomorrow').color, c.textSecondary);
    expect(styleOf(t, 'Sofa & carpet').fontSize, type.headline.fontSize);
    expect(styleOf(t, 'Sofa & carpet').fontWeight, SheenWeight.semibold);
    expect(styleOf(t, 'Sofa & carpet').color, c.text);
    expect(styleOf(t, '10:00 to 13:00').fontSize, type.footnote.fontSize);
    expect(styleOf(t, '10:00 to 13:00').color, c.textSecondary);
  });

  testWidgets('the text starts 12 after the tile, the end widget 12 after the text; all centred; mirrored in RTL', (
    t,
  ) async {
    for (final dir in TextDirection.values) {
      await t.pumpWidget(
        host(
          tileRow(end: const SheenStatusPill(label: 'Confirmed')),
          direction: dir,
        ),
      );
      final rowBox = t.getRect(find.byType(SheenTileRow));
      final tile = t.getRect(find.byType(SheenGlyphTile));
      final title = t.getRect(find.text('Sofa & carpet'));
      final pill = t.getRect(find.byType(SheenStatusPill));
      final ltr = dir == TextDirection.ltr;
      expect(ltr ? title.left - tile.right : tile.left - title.right, SheenSpace.m, reason: '$dir');
      expect(ltr ? rowBox.right - pill.right : pill.left - rowBox.left, 0, reason: '$dir');
      expect(tile.center.dy, moreOrLessEquals(rowBox.center.dy), reason: '$dir');
      expect(pill.center.dy, moreOrLessEquals(rowBox.center.dy), reason: '$dir');
      expect(ltr ? tile.left : rowBox.right - tile.right, ltr ? rowBox.left : 0, reason: '$dir');
    }
  });

  testWidgets('only the title is required', (t) async {
    await t.pumpWidget(
      host(
        const SizedBox(
          width: 307,
          child: SheenTileRow(icon: SheenIcons.home, title: 'Home'),
        ),
      ),
    );
    expect(find.byType(Text), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
