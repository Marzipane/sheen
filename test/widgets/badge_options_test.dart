import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

final _badge = find.byKey(const ValueKey('sheen-badge'));

/// The fill and the ring of the badge on screen.
(Color fill, BorderSide ring) paint(WidgetTester t) {
  final box = t.widget<DecoratedBox>(find.descendant(of: _badge, matching: find.byType(DecoratedBox)).first);
  return switch (box.decoration) {
    ShapeDecoration(:final color, :final StadiumBorder shape) => (color!, shape.side),
    BoxDecoration(:final color, :final Border border) => (color!, border.top),
    final d => throw StateError('unexpected $d'),
  };
}

Widget bell(Widget Function(Widget child) badge, {TextDirection direction = TextDirection.ltr, Brightness? b}) => host(
  Padding(
    padding: const EdgeInsets.all(20),
    child: badge(SheenIconButton(icon: SheenIcons.bell, semanticLabel: 'Notifications', onTap: () {})),
  ),
  direction: direction,
  brightness: b ?? Brightness.light,
);

void main() {
  group('colours', () {
    testWidgets('a count paints SheenColors.badge with white figures and a ring of the surface, in both themes', (
      t,
    ) async {
      for (final b in Brightness.values) {
        final c = b == Brightness.light ? SheenColors.light() : SheenColors.dark();
        await t.pumpWidget(bell((child) => SheenBadge(count: 3, child: child), b: b));
        final (fill, ring) = paint(t);
        expect(fill, c.badge, reason: '$b');
        expect(fill, b == Brightness.light ? const Color(0xFFC62828) : const Color(0xFFD93036), reason: '$b');
        expect((ring.color, ring.width), (c.surface, 1.5), reason: '$b');
        expect(t.widget<Text>(find.text('3')).style!.color, SheenColors.onColorFor(c.badge), reason: '$b');
        expect(t.widget<Text>(find.text('3')).style!.color, const Color(0xFFFFFFFF), reason: '$b');
      }
    });

    testWidgets('a dot paints the same red, ringed with the surface', (t) async {
      for (final b in Brightness.values) {
        final c = b == Brightness.light ? SheenColors.light() : SheenColors.dark();
        await t.pumpWidget(bell((child) => SheenBadge.dot(child: child), b: b));
        final (fill, ring) = paint(t);
        expect((fill, ring.color, ring.width), (c.badge, c.surface, 1.5), reason: '$b');
      }
    });

    testWidgets('the danger tone is the default; the info tone draws the accent with on-accent figures and no ring', (
      t,
    ) async {
      for (final b in Brightness.values) {
        final c = b == Brightness.light ? SheenColors.light() : SheenColors.dark();
        await t.pumpWidget(
          bell(
            (child) => SheenBadge(count: 3, tone: SheenTone.danger, child: child),
            b: b,
          ),
        );
        expect(paint(t).$1, c.badge);
        await t.pumpWidget(
          bell(
            (child) => SheenBadge(count: 3, tone: SheenTone.info, child: child),
            b: b,
          ),
        );
        expect(paint(t).$1, c.accent, reason: '$b');
        expect(paint(t).$2, BorderSide.none, reason: '$b');
        expect(t.widget<Text>(find.text('3')).style!.color, c.onAccent, reason: '$b');
        await t.pumpWidget(
          bell(
            (child) => SheenBadge.dot(tone: SheenTone.info, child: child),
            b: b,
          ),
        );
        final (dotFill, dotRing) = paint(t);
        expect((dotFill, dotRing.color, dotRing.width), (c.accent, c.surface, 1.5), reason: '$b');
      }
    });

    testWidgets('the other tones draw their tone colour with the figures that read on it', (t) async {
      final c = SheenColors.light();
      for (final tone in [SheenTone.success, SheenTone.warning, SheenTone.neutral]) {
        await t.pumpWidget(bell((child) => SheenBadge(count: 3, tone: tone, child: child)));
        expect(paint(t).$1, tone.color(c), reason: '$tone');
        expect(t.widget<Text>(find.text('3')).style!.color, SheenColors.onColorFor(tone.color(c)), reason: '$tone');
      }
    });
  });

  group('geometry', () {
    testWidgets('a count keeps its place and size: 18 high, at least 18 wide, 5 at the sides, 11/700 figures', (
      t,
    ) async {
      await t.pumpWidget(bell((child) => SheenBadge(count: 3, child: child)));
      final button = t.getRect(find.byType(SheenIconButton));
      final badge = t.getRect(_badge);
      // the test font draws each figure as wide as it is high, so one figure takes 11 + 2 × 5
      expect(badge.size, const Size(21, 18));
      expect(t.widget<ConstrainedBox>(_badge).constraints.minWidth, 18);
      expect((badge.top - button.top, badge.right - button.right), (-6, 8));
      final style = t.widget<Text>(find.text('3')).style!;
      expect((style.fontSize, style.fontWeight), (11, FontWeight.w700));
      await t.pumpWidget(bell((child) => SheenBadge(count: 120, child: child)));
      final wide = t.getRect(_badge);
      expect(wide.width, t.getSize(find.text('99+')).width + 2 * 5);
      expect(wide.height, 18);
    });

    testWidgets('an info count sits 4 past the top and the end with no ring; a danger count keeps 6, 8 and its ring', (
      t,
    ) async {
      final c = SheenColors.light();
      for (final dir in TextDirection.values) {
        for (final (tone, top, end, ring) in [
          (SheenTone.info, 4.0, 4.0, BorderSide.none),
          (SheenTone.danger, 6.0, 8.0, BorderSide(color: c.surface, width: 1.5)),
        ]) {
          await t.pumpWidget(
            bell(
              (child) => SheenBadge(count: 3, tone: tone, child: child),
              direction: dir,
            ),
          );
          final button = t.getRect(find.byType(SheenIconButton));
          final badge = t.getRect(_badge);
          final pastEnd = dir == TextDirection.ltr ? badge.right - button.right : button.left - badge.left;
          expect((button.top - badge.top, pastEnd), (top, end), reason: '$tone $dir');
          expect(badge.size, const Size(21, 18), reason: '$tone $dir');
          expect(paint(t).$2, ring, reason: '$tone $dir');
        }
        await t.pumpWidget(
          bell(
            (child) => SheenBadge.dot(tone: SheenTone.info, child: child),
            direction: dir,
          ),
        );
        final round = t.getRect(find.byType(SheenIconButton));
        final dot = t.getRect(_badge);
        final dotPastEnd = dir == TextDirection.ltr ? dot.right - round.right : round.left - dot.left;
        expect((round.top - dot.top, dotPastEnd), (2, 2), reason: 'info dot $dir');
      }
    });

    testWidgets('the corner, the default, keeps a 10-point dot 2 past the top and the end', (t) async {
      for (final placement in [null, SheenBadgePlacement.corner]) {
        await t.pumpWidget(
          bell(
            (child) =>
                placement == null ? SheenBadge.dot(child: child) : SheenBadge.dot(placement: placement, child: child),
          ),
        );
        final button = t.getRect(find.byType(SheenIconButton));
        final dot = t.getRect(_badge);
        expect(dot.size, const Size(10, 10));
        expect((dot.top - button.top, dot.right - button.right), (-2, 2));
      }
    });

    testWidgets('inset: a 9-point dot 9 from the top and 10 from the end of a 44-point circle, ringed 2 outside', (
      t,
    ) async {
      for (final b in Brightness.values) {
        final c = b == Brightness.light ? SheenColors.light() : SheenColors.dark();
        await t.pumpWidget(
          bell(
            (child) => SheenBadge.dot(placement: SheenBadgePlacement.inset, child: child),
            b: b,
          ),
        );
        final button = t.getRect(find.byType(SheenIconButton));
        expect(button.size, const Size(44, 44));
        final dot = t.getRect(_badge);
        expect(dot.size, const Size(9, 9));
        expect((dot.top - button.top, button.right - dot.right), (9, 10));
        final (fill, ring) = paint(t);
        expect(
          (fill, ring.color, ring.width, ring.strokeAlign),
          (c.badge, c.surface, 2, BorderSide.strokeAlignOutside),
        );
      }
    });

    testWidgets('right to left the end is the left, for both placements', (t) async {
      await t.pumpWidget(
        bell(
          (child) => SheenBadge.dot(placement: SheenBadgePlacement.inset, child: child),
          direction: TextDirection.rtl,
        ),
      );
      var button = t.getRect(find.byType(SheenIconButton));
      var dot = t.getRect(_badge);
      expect((dot.top - button.top, dot.left - button.left), (9, 10));
      await t.pumpWidget(bell((child) => SheenBadge.dot(child: child), direction: TextDirection.rtl));
      button = t.getRect(find.byType(SheenIconButton));
      dot = t.getRect(_badge);
      expect((dot.top - button.top, button.left - dot.left), (-2, 2));
      await t.pumpWidget(bell((child) => SheenBadge(count: 3, child: child), direction: TextDirection.rtl));
      button = t.getRect(find.byType(SheenIconButton));
      expect(button.left - t.getRect(_badge).left, 8);
    });
  });

  testWidgets('a count of 0 still hides the badge, whatever the tone', (t) async {
    await t.pumpWidget(bell((child) => SheenBadge(count: 0, tone: SheenTone.info, child: child)));
    expect(_badge, findsNothing);
  });
}
