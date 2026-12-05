import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

Widget tileRow({Widget? end, Color? iconColor}) => SizedBox(
  width: 307,
  child: SheenTileRow(
    icon: SheenIcons.sofa,
    iconColor: iconColor,
    caption: 'Tomorrow',
    title: 'Sofa & carpet',
    foot: '10:00 to 13:00',
    end: end,
  ),
);

TextStyle styleOf(WidgetTester t, String text) => t.widget<Text>(find.text(text)).style!;

/// The glyph [name] and the tile under it.
Finder glyph(String name) => find.byWidgetPredicate((w) => w is SheenIcon && w.name == name);
Finder tileOf(String name) => find.ancestor(of: glyph(name), matching: find.byType(Container)).first;
BoxDecoration tileDecoration(WidgetTester t, String name) =>
    t.widget<Container>(tileOf(name)).decoration! as BoxDecoration;

void main() {
  testWidgets('the tile: 30 across, 8-point corners, the accent, a white 18-point glyph, as a list row draws it', (
    t,
  ) async {
    await t.pumpWidget(
      host(
        Column(
          children: [
            tileRow(),
            const SizedBox(
              width: 307,
              child: SheenListRow(title: 'Home', icon: SheenIcons.home),
            ),
          ],
        ),
      ),
    );
    for (final name in [SheenIcons.sofa, SheenIcons.home]) {
      expect(t.getSize(tileOf(name)), const Size(30, 30), reason: name);
      final box = tileDecoration(t, name);
      expect((box.color, box.borderRadius), (SheenColors.light().accent, BorderRadius.circular(8)), reason: name);
      final icon = t.widget<SheenIcon>(glyph(name));
      expect((icon.size, icon.color), (18, const Color(0xFFFFFFFF)), reason: name);
    }
  });

  testWidgets('every tint keeps a white glyph; a light tile colour of your own takes a near-black one', (t) async {
    for (final tint in SheenTint.all) {
      await t.pumpWidget(host(tileRow(iconColor: tint)));
      expect(tileDecoration(t, SheenIcons.sofa).color, tint);
      expect(t.widget<SheenIcon>(glyph(SheenIcons.sofa)).color, const Color(0xFFFFFFFF), reason: '$tint');
    }
    const light = Color(0xFFFFE9A8);
    await t.pumpWidget(host(tileRow(iconColor: light)));
    expect(t.widget<SheenIcon>(glyph(SheenIcons.sofa)).color, SheenColors.onColorFor(light));
    expect(SheenColors.onColorFor(light), isNot(const Color(0xFFFFFFFF)));
  });

  testWidgets('a round list-row tile keeps its colour', (t) async {
    await t.pumpWidget(
      host(
        const SizedBox(
          width: 307,
          child: SheenListRow(
            title: 'Done',
            icon: SheenIcons.check,
            iconColor: SheenTint.green,
            iconShape: BoxShape.circle,
          ),
        ),
      ),
    );
    final box = tileDecoration(t, SheenIcons.check);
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
      final tile = t.getRect(tileOf(SheenIcons.sofa));
      final title = t.getRect(find.text('Sofa & carpet'));
      final pill = t.getRect(find.byType(SheenStatusPill));
      final ltr = dir == TextDirection.ltr;
      expect(ltr ? title.left - tile.right : tile.left - title.right, SheenSpace.m, reason: '$dir');
      expect(ltr ? rowBox.right - pill.right : pill.left - rowBox.left, 0, reason: '$dir');
      expect(tile.center.dy, moreOrLessEquals(rowBox.center.dy), reason: '$dir');
      expect(pill.center.dy, moreOrLessEquals(rowBox.center.dy), reason: '$dir');
      expect(ltr ? tile.left - rowBox.left : rowBox.right - tile.right, 0, reason: '$dir');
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
