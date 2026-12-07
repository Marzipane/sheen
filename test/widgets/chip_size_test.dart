import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// The capsule a chip draws, inside [of] (the chip, or what holds it).
Finder face([Finder? of]) =>
    find.descendant(of: of ?? find.byType(SheenChip), matching: find.byKey(const ValueKey('sheen-chip-face')));

/// The opacity right above the chip's pressable.
double dim(WidgetTester t) =>
    t.widget<Opacity>(find.ancestor(of: find.byType(SheenPressable), matching: find.byType(Opacity)).first).opacity;

SheenChip glyphChip({SheenChipSize size = SheenChipSize.regular, bool selected = false, VoidCallback? onTap}) =>
    SheenChip.iconOnly(
      icon: SheenIcons.sliders,
      semanticLabel: 'Filters',
      selected: selected,
      onTap: onTap,
      size: size,
    );

void main() {
  group('SheenChip.size', () {
    testWidgets('regular, the default, stays 36 high with 14 at the sides and a 14-point label', (t) async {
      await t.pumpWidget(host(SheenChip(label: 'Today', selected: false, onTap: () {})));
      final box = t.getRect(face());
      final label = t.getRect(find.text('Today'));
      expect(box.height, 36);
      expect(label.left - box.left, 14);
      expect(box.right - label.right, 14);
      final style = t.widget<Text>(find.text('Today')).style!;
      expect((style.fontSize, style.fontWeight), (14, FontWeight.w600));
      expect(t.getSize(find.byType(SheenChip)).height, SheenSpace.hit, reason: 'it keeps its 44-point box');
    });

    testWidgets('small is 34 high, a capsule of radius 17, 13 at the sides, a 13.5/600 label', (t) async {
      for (final selected in [false, true]) {
        await t.pumpWidget(
          host(SheenChip(label: 'Today', selected: selected, size: SheenChipSize.small, onTap: () {})),
        );
        final box = t.getRect(face());
        final label = t.getRect(find.text('Today'));
        expect(box.height, 34, reason: 'selected $selected');
        expect(label.left - box.left, 13, reason: 'selected $selected');
        expect(box.right - label.right, 13, reason: 'selected $selected');
        final style = t.widget<Text>(find.text('Today')).style!;
        expect((style.fontSize, style.fontWeight), (13.5, FontWeight.w600));
      }
      final fill = t.widget<DecoratedBox>(find.descendant(of: face(), matching: find.byType(DecoratedBox)).first);
      expect((fill.decoration as ShapeDecoration).shape, const StadiumBorder(), reason: 'radius 17 on a 34 capsule');
      expect(t.getSize(find.byType(SheenChip)).height, SheenSpace.hit, reason: 'it keeps its 44-point box');
    });

    testWidgets('small keeps the glyph, the count and the menu chevron', (t) async {
      await t.pumpWidget(
        host(
          SheenChip(
            label: 'Today',
            icon: SheenIcons.calendar,
            count: '3',
            menu: true,
            selected: false,
            size: SheenChipSize.small,
            onTap: () {},
          ),
        ),
      );
      final box = t.getRect(face());
      final glyph = find.byWidgetPredicate((w) => w is SheenIcon && w.name == SheenIcons.calendar);
      expect(t.widget<SheenIcon>(glyph).size, 16);
      expect(t.getRect(glyph).left - box.left, 13);
      expect(find.text('3'), findsOneWidget);
      expect(find.byWidgetPredicate((w) => w is SheenIcon && w.name == SheenIcons.chevronDown), findsOneWidget);
    });

    testWidgets('right to left, a small chip keeps 13 at its start, the right', (t) async {
      await t.pumpWidget(
        host(
          SheenChip(label: 'Today', selected: false, size: SheenChipSize.small, onTap: () {}),
          direction: TextDirection.rtl,
        ),
      );
      expect(t.getRect(face()).right - t.getRect(find.text('Today')).right, 13);
    });
  });

  group('SheenChip.iconOnly', () {
    testWidgets('the glyph alone, 16 points, 11 at the sides, at either size', (t) async {
      for (final (size, height) in [(SheenChipSize.regular, 36.0), (SheenChipSize.small, 34.0)]) {
        await t.pumpWidget(host(glyphChip(size: size, onTap: () {})));
        expect(find.byType(Text), findsNothing, reason: '$size');
        final box = t.getRect(face());
        final glyph = find.byWidgetPredicate((w) => w is SheenIcon && w.name == SheenIcons.sliders);
        expect(t.widget<SheenIcon>(glyph).size, 16);
        expect(box.size, Size(11 + 16 + 11, height), reason: '$size');
        expect(t.getRect(glyph).center, box.center, reason: '$size');
      }
    });

    testWidgets('it lays out in a 44 box around what it draws, or at the size it draws when shrink-wrapped', (t) async {
      await t.pumpWidget(host(glyphChip(size: SheenChipSize.small, onTap: () {})));
      expect(t.getSize(find.byType(SheenChip)), const Size.square(SheenSpace.hit));
      expect(t.getSize(face()), const Size(38, 34));
      await t.pumpWidget(
        host(
          SheenChip.iconOnly(
            icon: SheenIcons.sliders,
            semanticLabel: 'Filters',
            selected: false,
            size: SheenChipSize.small,
            tapTargetSize: SheenTapTargetSize.shrinkWrap,
            onTap: () {},
          ),
        ),
      );
      expect(t.getSize(find.byType(SheenChip)), const Size(38, 34));
    });

    testWidgets('selected, it inverts as a labelled chip does', (t) async {
      await t.pumpWidget(host(glyphChip(selected: true, onTap: () {})));
      final c = SheenColors.light();
      final fill = t.widget<DecoratedBox>(find.descendant(of: face(), matching: find.byType(DecoratedBox)).first);
      expect((fill.decoration as ShapeDecoration).color, c.text);
      expect(t.widget<SheenIcon>(find.byType(SheenIcon)).color, c.background);
      await t.pumpWidget(host(glyphChip(onTap: () {})));
      expect(t.widget<SheenIcon>(find.byType(SheenIcon)).color, c.text);
    });

    testWidgets('a screen reader hears the label as a button, with its selected state', (t) async {
      final h = t.ensureSemantics();
      await t.pumpWidget(host(glyphChip(selected: true, onTap: () {})));
      expect(
        t.getSemantics(find.byType(SheenPressable)),
        isSemantics(label: 'Filters', isButton: true, isSelected: true, isEnabled: true, hasTapAction: true),
      );
      h.dispose();
    });

    testWidgets('a count badge sits at its drawn corner, the end, also right to left', (t) async {
      for (final dir in TextDirection.values) {
        await t.pumpWidget(
          host(
            Padding(
              padding: const EdgeInsets.all(20),
              child: SheenBadge(
                count: 2,
                child: glyphChip(size: SheenChipSize.small, onTap: () {}),
              ),
            ),
            direction: dir,
          ),
        );
        final chip = t.getRect(face());
        final badge = t.getRect(find.byKey(const ValueKey('sheen-badge')));
        expect(badge.top, chip.top - 6, reason: '$dir');
        if (dir == TextDirection.ltr) {
          expect(badge.right, chip.right + 8);
        } else {
          expect(badge.left, chip.left - 8);
        }
      }
    });

    testWidgets('in a wrapping row it lines up with labelled chips', (t) async {
      await t.pumpWidget(
        host(
          SizedBox(
            width: 360,
            child: SheenChipRow(
              layout: SheenChipLayout.wrap,
              children: [
                SheenBadge(
                  count: 2,
                  child: glyphChip(size: SheenChipSize.small, onTap: () {}),
                ),
                SheenChip(label: 'Today', selected: false, size: SheenChipSize.small, onTap: () {}),
              ],
            ),
          ),
        ),
      );
      final faces = face(find.byType(SheenChipRow));
      expect(t.getRect(faces.at(0)).top, t.getRect(faces.at(1)).top);
      expect(t.getRect(faces.at(0)).bottom, t.getRect(faces.at(1)).bottom);
    });
  });

  group('a chip without onTap', () {
    testWidgets('dims to SheenOpacity.disabled, as the buttons do; with onTap it does not', (t) async {
      await t.pumpWidget(host(const SheenChip(label: 'Today', selected: false, onTap: null)));
      expect(dim(t), SheenOpacity.disabled);
      await t.pumpWidget(host(SheenChip(label: 'Today', selected: false, onTap: () {})));
      expect(dim(t), 1);
      await t.pumpWidget(host(glyphChip(onTap: null)));
      expect(dim(t), SheenOpacity.disabled);
    });

    testWidgets('reads as disabled to a screen reader and offers no tap', (t) async {
      final h = t.ensureSemantics();
      await t.pumpWidget(host(const SheenChip(label: 'Today', selected: true, onTap: null)));
      expect(
        t.getSemantics(find.byType(SheenPressable)),
        isSemantics(label: 'Today', isButton: true, isSelected: true, hasEnabledState: true, isEnabled: false),
      );
      expect(t.getSemantics(find.byType(SheenPressable)).getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
      h.dispose();
    });
  });
}
