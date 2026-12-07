import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// The capsule each chip draws.
final _faces = find.byKey(const ValueKey('sheen-chip-face'));

/// The fill under the capsule at [i]: its first decorated box.
ShapeDecoration fillOf(WidgetTester t, [int i = 0]) =>
    t.widget<DecoratedBox>(find.descendant(of: _faces.at(i), matching: find.byType(DecoratedBox)).first).decoration
        as ShapeDecoration;

SheenChip labelled({
  SheenChipLook look = SheenChipLook.tonal,
  SheenChipSize size = SheenChipSize.regular,
  bool selected = false,
  VoidCallback? onTap,
  String label = 'Today',
}) => SheenChip(label: label, selected: selected, look: look, size: size, onTap: onTap ?? () {});

SheenChip glyph({
  SheenChipLook look = SheenChipLook.tonal,
  SheenChipSize size = SheenChipSize.regular,
  bool selected = false,
}) => SheenChip.iconOnly(
  icon: SheenIcons.sliders,
  semanticLabel: 'Filters',
  selected: selected,
  look: look,
  size: size,
  onTap: () {},
);

SheenColors colorsOf(Brightness b) => b == Brightness.light ? SheenColors.light() : SheenColors.dark();

void main() {
  group('SheenChipLook.tonal', () {
    testWidgets('off, a flat capsule on the tonal fill: no glass, no shadow, the label in the text colour', (t) async {
      for (final b in Brightness.values) {
        for (final size in SheenChipSize.values) {
          await t.pumpWidget(host(labelled(size: size), brightness: b));
          final why = '$b $size';
          final fill = fillOf(t);
          expect(fill.color, colorsOf(b).fillTonalOnMuted, reason: why);
          expect(fill.shape, const StadiumBorder(), reason: why);
          expect(fill.shadows, anyOf(isNull, isEmpty), reason: why);
          expect(find.descendant(of: find.byType(SheenChip), matching: find.byType(SheenGlass)), findsNothing);
          expect(t.widget<Text>(find.text('Today')).style!.color, colorsOf(b).text, reason: why);
        }
      }
      // the web chip's --sheen-tonal: the text colour at 5 % in light, white at 8 % in dark
      expect(SheenColors.light().fillTonalOnMuted, SheenColors.light().text.withValues(alpha: .05));
      expect(SheenColors.dark().fillTonalOnMuted, const Color.fromRGBO(255, 255, 255, .08));
    });

    testWidgets('on, inverted as the glass chip is: a text-coloured fill under a label in the background colour', (
      t,
    ) async {
      for (final b in Brightness.values) {
        for (final size in SheenChipSize.values) {
          await t.pumpWidget(host(labelled(size: size, selected: true), brightness: b));
          final why = '$b $size';
          expect(fillOf(t).color, colorsOf(b).text, reason: why);
          expect(fillOf(t).shape, const StadiumBorder(), reason: why);
          expect(t.widget<Text>(find.text('Today')).style!.color, colorsOf(b).background, reason: why);
          expect(find.descendant(of: find.byType(SheenChip), matching: find.byType(SheenGlass)), findsNothing);
        }
      }
    });

    testWidgets('an icon-only chip at either size: the tonal fill off, the text fill on, the glyph inverted', (
      t,
    ) async {
      for (final size in SheenChipSize.values) {
        for (final selected in [false, true]) {
          await t.pumpWidget(host(glyph(size: size, selected: selected)));
          final why = '$size selected $selected';
          final c = SheenColors.light();
          expect(fillOf(t).color, selected ? c.text : c.fillTonalOnMuted, reason: why);
          expect(find.descendant(of: find.byType(SheenChip), matching: find.byType(SheenGlass)), findsNothing);
          expect(t.widget<SheenIcon>(find.byType(SheenIcon)).color, selected ? c.background : c.text, reason: why);
          // the glyph-only box keeps its size: 38 wide, as high as the size
          expect(t.getSize(_faces).height, size == SheenChipSize.regular ? 36 : 34, reason: why);
          expect(t.getSize(_faces).width, 38, reason: why);
        }
      }
    });

    testWidgets('the sizes stay those of the glass chip: 36 high with 14 at the sides, small 34 with 13', (t) async {
      for (final (size, height, side) in [(SheenChipSize.regular, 36.0, 14.0), (SheenChipSize.small, 34.0, 13.0)]) {
        for (final look in SheenChipLook.values) {
          await t.pumpWidget(host(labelled(size: size, look: look)));
          final face = t.getRect(_faces);
          final label = t.getRect(find.text('Today'));
          expect(face.height, height, reason: '$look $size');
          expect(label.left - face.left, side, reason: '$look $size');
          expect(face.right - label.right, side, reason: '$look $size');
        }
      }
    });

    testWidgets('inside a sheet the fill stays the tonal one, see-through on the sheet\'s ground', (t) async {
      for (final b in Brightness.values) {
        await t.pumpWidget(host(SheenNested(child: labelled()), brightness: b));
        expect(fillOf(t).color, colorsOf(b).fillTonalOnMuted, reason: '$b');
      }
    });

    testWidgets('with onTap null it dims to SheenOpacity.disabled, as the glass chip does', (t) async {
      await t.pumpWidget(
        host(const SheenChip(label: 'Today', selected: false, look: SheenChipLook.tonal, onTap: null)),
      );
      final dim = t.widget<Opacity>(
        find.ancestor(of: find.byType(SheenPressable), matching: find.byType(Opacity)).first,
      );
      expect(dim.opacity, SheenOpacity.disabled);
    });

    for (final layout in SheenChipLayout.values) {
      testWidgets('in a ${layout.name} row every chip is tonal, off and on, labelled and icon-only', (t) async {
        await t.pumpWidget(
          host(
            SizedBox(
              width: 360,
              child: SheenChipRow(
                layout: layout,
                children: [
                  glyph(),
                  labelled(label: 'Today'),
                  labelled(label: 'Tomorrow', selected: true),
                  labelled(label: 'This week', size: SheenChipSize.small),
                ],
              ),
            ),
          ),
        );
        expect(t.takeException(), isNull);
        expect(_faces, findsNWidgets(4));
        final c = SheenColors.light();
        expect(
          [for (var i = 0; i < 4; i++) fillOf(t, i).color],
          [c.fillTonalOnMuted, c.fillTonalOnMuted, c.text, c.fillTonalOnMuted],
        );
        expect(find.descendant(of: find.byType(SheenChipRow), matching: find.byType(SheenGlass)), findsNothing);
      });
    }
  });

  group('SheenChipLook.glass', () {
    testWidgets('is the default: an unselected chip sits on glass, labelled or icon-only', (t) async {
      expect(const SheenChip(label: 'Today', selected: false, onTap: null).look, SheenChipLook.glass);
      expect(
        const SheenChip.iconOnly(icon: SheenIcons.sliders, semanticLabel: 'Filters', selected: false, onTap: null).look,
        SheenChipLook.glass,
      );
      await t.pumpWidget(host(SheenChip(label: 'Today', selected: false, onTap: () {})));
      expect(find.descendant(of: _faces, matching: find.byType(SheenGlass)), findsOneWidget);
      await t.pumpWidget(host(glyph(look: SheenChipLook.glass)));
      expect(find.descendant(of: _faces, matching: find.byType(SheenGlass)), findsOneWidget);
    });
  });
}
