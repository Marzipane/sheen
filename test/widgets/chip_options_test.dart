import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

SheenChip chip(String label, {String? count, bool selected = false}) =>
    SheenChip(label: label, count: count, selected: selected, onTap: () {});

void main() {
  group('SheenChip.count', () {
    testWidgets('sits 8 after the label, in the caption size, medium, tabular, the label colour at 65 %', (t) async {
      for (final b in Brightness.values) {
        await t.pumpWidget(host(chip('Home cleaning', count: '10'), brightness: b));
        final c = b == Brightness.light ? SheenColors.light() : SheenColors.dark();
        final label = t.getRect(find.text('Home cleaning'));
        final count = t.getRect(find.text('10'));
        expect(count.left - label.right, SheenSpace.s, reason: '$b');
        expect(count.center.dy, moreOrLessEquals(label.center.dy, epsilon: 1), reason: '$b');
        final style = t.widget<Text>(find.text('10')).style!;
        expect(style.fontSize, 12);
        expect(style.fontWeight, FontWeight.w500);
        expect(style.fontFeatures, contains(const FontFeature.tabularFigures()));
        expect(style.color, c.text.withValues(alpha: .65), reason: '$b');
      }
    });

    testWidgets('on a selected chip it takes the inverted label colour at 65 %', (t) async {
      await t.pumpWidget(host(chip('Maria', count: '12', selected: true)));
      expect(t.widget<Text>(find.text('12')).style!.color, SheenColors.light().background.withValues(alpha: .65));
    });

    testWidgets('a screen reader hears it after the label', (t) async {
      final h = t.ensureSemantics();
      await t.pumpWidget(host(chip('Maria', count: '12')));
      expect(find.bySemanticsLabel('Maria, 12'), findsOneWidget);
      h.dispose();
    });

    testWidgets('it sits before the trailing glyph and right to left mirrors it', (t) async {
      await t.pumpWidget(
        host(
          SheenChip(label: 'Maria', count: '12', trailingIcon: SheenIcons.starFill, selected: false, onTap: () {}),
          direction: TextDirection.rtl,
        ),
      );
      expect(t.getRect(find.text('12')).right, lessThan(t.getRect(find.text('Maria')).left));
    });

    testWidgets('without a count the chip is as before', (t) async {
      await t.pumpWidget(host(chip('Maria')));
      expect(find.byKey(const ValueKey('sheen-chip-count')), findsNothing);
      expect(t.getSize(find.byType(SheenChip)).height, greaterThanOrEqualTo(36));
    });
  });

  group('SheenChipRow.layout', () {
    final chips = [
      for (final l in ['All', 'Home cleaning', 'Deep clean', 'Sofa & carpet', 'Move in / out']) chip(l),
    ];

    testWidgets('scroll, the default, keeps one line that scrolls sideways', (t) async {
      await t.pumpWidget(host(SizedBox(width: 360, child: SheenChipRow(children: chips))));
      expect(find.byType(SingleChildScrollView), findsOneWidget);
      final tops = {
        for (final l in ['All', 'Move in / out']) t.getRect(find.text(l)).top,
      };
      expect(tops, hasLength(1));
    });

    testWidgets('wrap lays the chips out on as many lines as they need, 8 apart across and down', (t) async {
      await t.pumpWidget(
        host(
          SizedBox(
            width: 360,
            child: SheenChipRow(layout: SheenChipLayout.wrap, children: chips),
          ),
        ),
      );
      expect(find.byType(SingleChildScrollView), findsNothing);
      final rects = [for (final c in find.byType(SheenChip).evaluate()) t.getRect(find.byWidget(c.widget))];
      final lines = rects.map((r) => r.top).toSet().toList()..sort();
      expect(lines.length, greaterThan(1));
      final first = rects.where((r) => r.top == lines[0]).toList();
      final second = rects.where((r) => r.top == lines[1]).toList();
      expect(second.first.top - first.first.bottom, SheenSpace.s);
      expect(first[1].left - first[0].right, SheenSpace.s);
      // every chip stays inside the row, 16 from each side
      for (final r in rects) {
        expect(r.left, greaterThanOrEqualTo(16));
        expect(r.right, lessThanOrEqualTo(360 - 16));
      }
    });

    testWidgets('wrap starts each line at the start edge in right-to-left text', (t) async {
      await t.pumpWidget(
        host(
          SizedBox(
            width: 360,
            child: SheenChipRow(layout: SheenChipLayout.wrap, children: chips),
          ),
          direction: TextDirection.rtl,
        ),
      );
      expect(t.getRect(find.byType(SheenChip).first).right, t.getRect(find.byType(SheenChipRow)).right - 16);
    });
  });

  group('SheenFilterTag', () {
    Widget tag({
      VoidCallback? onRemove,
      TextDirection direction = TextDirection.ltr,
      Brightness b = Brightness.light,
    }) => host(
      SheenFilterTag(label: 'Maria', removeLabel: 'Remove this filter', onRemove: onRemove),
      direction: direction,
      brightness: b,
    );

    testWidgets('30 high, the accent at 10 % over the surface, a ring of it at 28 %, 13.5 semibold accent text', (
      t,
    ) async {
      for (final b in Brightness.values) {
        await t.pumpWidget(tag(onRemove: () {}, b: b));
        final c = b == Brightness.light ? SheenColors.light() : SheenColors.dark();
        final drawn = find.descendant(of: find.byType(SheenFilterTag), matching: find.byType(Container)).first;
        expect(t.getSize(drawn).height, 30);
        final box = t.widget<Container>(drawn);
        final fill = box.decoration! as ShapeDecoration;
        expect(fill.color, Color.alphaBlend(c.accent.withValues(alpha: .10), c.surface), reason: '$b');
        final ring = box.foregroundDecoration! as ShapeDecoration;
        expect((ring.shape as StadiumBorder).side.color, c.accent.withValues(alpha: .28), reason: '$b');
        expect((ring.shape as StadiumBorder).side.strokeAlign, BorderSide.strokeAlignInside);
        final style = t.widget<Text>(find.text('Maria')).style!;
        expect(style.fontSize, 13.5);
        expect(style.fontWeight, SheenWeight.semibold);
        expect(style.color, c.accentText, reason: '$b');
      }
    });

    testWidgets('only the remove button removes; the label does nothing', (t) async {
      var removed = 0;
      await t.pumpWidget(tag(onRemove: () => removed++));
      await t.tap(find.text('Maria'));
      expect(removed, 0);
      await t.tap(find.byKey(const ValueKey('sheen-filter-tag-remove')));
      expect(removed, 1);
    });

    testWidgets('the remove button sits at the end, 12 from the start, and mirrors right to left', (t) async {
      await t.pumpWidget(tag(onRemove: () {}));
      final box = t.getRect(find.byType(SheenFilterTag));
      expect(t.getRect(find.text('Maria')).left - box.left, 12);
      expect(t.getRect(find.byKey(const ValueKey('sheen-filter-tag-remove'))).right, box.right);
      await t.pumpWidget(tag(onRemove: () {}, direction: TextDirection.rtl));
      final rtl = t.getRect(find.byType(SheenFilterTag));
      expect(rtl.right - t.getRect(find.text('Maria')).right, 12);
      expect(t.getRect(find.byKey(const ValueKey('sheen-filter-tag-remove'))).left, rtl.left);
    });

    testWidgets('padded, the remove button takes a 44 × 44 tap area at the tag\'s end; the tag draws as before', (
      t,
    ) async {
      var removed = 0;
      await t.pumpWidget(
        host(
          SheenFilterTag(
            label: 'Maria',
            removeLabel: 'Remove this filter',
            onRemove: () => removed++,
            tapTargetSize: SheenTapTargetSize.padded,
          ),
        ),
      );
      final remove = find.byKey(const ValueKey('sheen-filter-tag-remove'));
      final area = t.getRect(remove);
      final drawn = t.getRect(find.descendant(of: find.byType(SheenFilterTag), matching: find.byType(Container)).first);
      expect(area.size, const Size.square(SheenSpace.hit));
      expect(area.right, drawn.right);
      expect(area.center.dy, drawn.center.dy);
      expect(t.getSize(find.byType(SheenFilterTag)).height, SheenSpace.hit);
      // the drawn button: 22 square, 4 from the tag's end and 2 after the label, its glyph in the middle
      expect(t.getRect(find.text('Maria')).right, drawn.right - SheenSpace.xs - 22 - 2);
      final glyph = t.getRect(find.descendant(of: remove, matching: find.byType(SheenIcon)));
      expect(glyph.center.dx, moreOrLessEquals(drawn.right - SheenSpace.xs - 11, epsilon: .01));
      expect(glyph.center.dy, moreOrLessEquals(drawn.center.dy, epsilon: .01));
      // the corners of the tap area lie outside the drawn tag, and a tap there removes the filter
      expect(drawn.contains(area.topLeft + const Offset(1, 1)), isFalse);
      await t.tapAt(area.topLeft + const Offset(1, 1));
      await t.tapAt(area.bottomRight - const Offset(1, 1));
      expect(removed, 2);
    });

    testWidgets('in a box wider than the tag the button stays on the tag', (t) async {
      await t.pumpWidget(
        host(
          SizedBox(
            width: 300,
            child: SheenFilterTag(label: 'Maria', removeLabel: 'Remove this filter', onRemove: () {}),
          ),
        ),
      );
      final drawn = t.getRect(find.descendant(of: find.byType(SheenFilterTag), matching: find.byType(Container)).first);
      expect(drawn.width, lessThan(300));
      expect(t.getRect(find.byKey(const ValueKey('sheen-filter-tag-remove'))).right, drawn.right);
    });

    testWidgets('a screen reader hears the label and a button with its own label', (t) async {
      final h = t.ensureSemantics();
      await t.pumpWidget(tag(onRemove: () {}));
      expect(find.bySemanticsLabel('Maria'), findsOneWidget);
      final remove = t.getSemantics(find.bySemanticsLabel('Remove this filter')).getSemanticsData();
      expect(remove.hasAction(SemanticsAction.tap), isTrue);
      h.dispose();
    });

    testWidgets('without onRemove the button dims to SheenOpacity.disabled', (t) async {
      await t.pumpWidget(tag());
      final dim = t.widget<Opacity>(
        find.ancestor(of: find.byKey(const ValueKey('sheen-filter-tag-remove')), matching: find.byType(Opacity)).first,
      );
      expect(dim.opacity, SheenOpacity.disabled);
    });
  });
}
