import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// The largest text scale the tests take, as the other largest-text tests do.
const double _largest = 3.1;

/// Two addresses that can be picked and one that can't, with its reason.
const _places = [
  SheenChoice(value: 'home', title: 'Home', detail: 'Lake View, tower 2', icon: SheenIcons.home),
  SheenChoice(value: 'work', title: 'Work', detail: 'Harbour Road 5', icon: SheenIcons.suitcase),
  SheenChoice(
    value: 'mum',
    title: 'Mum',
    detail: 'Garden Street 9',
    icon: SheenIcons.heart,
    enabled: false,
    reason: 'Not covered yet',
  ),
];

Widget _group({
  String? current = 'home',
  ValueChanged<String>? onPick,
  List<SheenChoice<String>> choices = _places,
  SheenChoiceLook look = SheenChoiceLook.list,
  TextDirection direction = TextDirection.ltr,
  double textScale = 1,
  bool scoped = false,
}) {
  Widget group = SizedBox(
    width: 360,
    child: SheenChoiceGroup<String>(choices: choices, current: current, look: look, onPick: onPick ?? (_) {}),
  );
  if (scoped) group = SheenSkeletonScope(label: 'Loading', child: group);
  return host(
    SingleChildScrollView(child: group),
    direction: direction,
    textScale: textScale,
  );
}

Finder _row(String title) => find.ancestor(of: find.text(title), matching: find.byType(SheenListRow));

Finder _checkIn(Finder row) =>
    find.descendant(of: row, matching: find.byWidgetPredicate((w) => w is SheenIcon && w.name == SheenIcons.check));

/// The [SheenDisabled] around the widget [of] finds, if any.
Finder _disabledAround(Finder of) => find.ancestor(of: of, matching: find.byType(SheenDisabled));

void main() {
  group('SheenChoice.enabled false in a SheenChoiceGroup list', () {
    test('a choice can be picked by default, with no reason', () {
      const c = SheenChoice(value: 1, title: 'One');
      expect(c.enabled, isTrue);
      expect(c.reason, isNull);
    });

    for (final dir in TextDirection.values) {
      for (final scale in [1.0, _largest]) {
        final name = '${dir.name}, text scale $scale';

        testWidgets(
          'dimmed as a SheenDisabled, its reason in place of its detail, no check and no room for one ($name)',
          (t) async {
            await t.pumpWidget(_group(direction: dir, textScale: scale));
            expect(t.takeException(), isNull);
            expect(_disabledAround(find.text('Mum')), findsOneWidget);
            expect(_disabledAround(find.text('Home')), findsNothing);
            final opacity = t.widget<Opacity>(
              find.descendant(of: _disabledAround(find.text('Mum')), matching: find.byType(Opacity)).first,
            );
            expect(opacity.opacity, SheenOpacity.disabled);
            // the reason shows, the detail doesn't
            expect(find.text('Not covered yet'), findsOneWidget);
            expect(find.text('Garden Street 9'), findsNothing);
            final reason = t.widget<Text>(find.text('Not covered yet')).style!;
            expect(reason.color, SheenColors.light().textSecondary);
            // no check, not even a hidden one keeping its room, and no chevron
            expect(_checkIn(_row('Mum')), findsNothing);
            expect(
              find.descendant(
                of: _row('Mum'),
                matching: find.byWidgetPredicate((w) => w is SheenIcon && w.name == SheenIcons.chevron),
              ),
              findsNothing,
            );
            // its glyph tile and bold title stay where a choice's are
            final title = t.widget<Text>(find.text('Mum')).style!;
            expect(title.fontWeight, SheenWeight.bold);
            final row = t.getRect(_row('Mum')), home = t.getRect(_row('Home'));
            expect(row.width, home.width);
            final tile = t.getRect(
              find.descendant(
                of: _row('Mum'),
                matching: find.byWidgetPredicate((w) => w is SheenIcon && w.name == SheenIcons.heart),
              ),
            );
            final mum = t.getRect(find.text('Mum'));
            if (scale == 1) {
              if (dir == TextDirection.ltr) {
                expect(tile.left, lessThan(mum.left));
              } else {
                expect(tile.right, greaterThan(mum.right));
              }
            } else {
              // at the largest text the reason's "covered" (seven squares of the test font) won't fit beside the
              // tile: the tile goes above the title, at the row's start
              expect(tile.bottom, lessThanOrEqualTo(mum.top));
              final ltr = dir == TextDirection.ltr;
              // the glyph, inside its tile's inset, from the words' start
              final inset = ltr ? tile.left - mum.left : mum.right - tile.right;
              expect(inset, inInclusiveRange(0, 12));
            }
          },
        );

        testWidgets('a tap does nothing, and it never shows the check, not even as the current value ($name)', (
          t,
        ) async {
          final picked = <String>[];
          await t.pumpWidget(_group(current: 'mum', onPick: picked.add, direction: dir, textScale: scale));
          await t.tap(find.text('Mum'), warnIfMissed: false);
          await t.tap(find.text('Not covered yet'), warnIfMissed: false);
          expect(picked, isEmpty);
          expect(_checkIn(_row('Mum')), findsNothing);
          // the choices that can be picked still pick
          await t.tap(find.text('Work'));
          expect(picked, ['work']);
          expect(t.takeException(), isNull);
        });
      }
    }

    testWidgets('the hairline above it dims with it; the one under it stays', (t) async {
      await t.pumpWidget(_group(choices: [_places[0], _places[2], _places[1]]));
      final group = find.byType(SheenListGroup);
      // hairlines are the half-point lines between the rows
      final hairlines = find.descendant(
        of: group,
        matching: find.byWidgetPredicate((w) => w is SizedBox && w.height == .5),
      );
      expect(hairlines, findsNWidgets(2));
      bool dimmed(int i) => find
          .ancestor(
            of: hairlines.at(i),
            matching: find.byWidgetPredicate((w) => w is Opacity && w.opacity == SheenOpacity.disabled),
          )
          .evaluate()
          .isNotEmpty;
      expect(dimmed(0), isTrue);
      expect(dimmed(1), isFalse);
    });

    testWidgets('with no reason its detail stays under the title', (t) async {
      await t.pumpWidget(
        _group(
          choices: const [
            SheenChoice(value: 'a', title: 'Morning', detail: 'Hub one · full', enabled: false),
            SheenChoice(value: 'b', title: 'Evening', detail: 'Hub two · 4 seats'),
          ],
          current: 'b',
        ),
      );
      expect(find.text('Hub one · full'), findsOneWidget);
      expect(_disabledAround(find.text('Morning')), findsOneWidget);
    });

    testWidgets('a reason on a choice that can be picked doesn\'t show', (t) async {
      await t.pumpWidget(
        _group(
          choices: const [SheenChoice(value: 'a', title: 'Morning', detail: 'Hub one', reason: 'Full')],
          current: null,
        ),
      );
      expect(find.text('Hub one'), findsOneWidget);
      expect(find.text('Full'), findsNothing);
      expect(_disabledAround(find.text('Morning')), findsNothing);
    });

    testWidgets('a screen reader hears a disabled radio button, its reason after its title, with no tap', (t) async {
      final h = t.ensureSemantics();
      await t.pumpWidget(_group(current: 'mum'));
      expect(
        t.getSemantics(find.text('Mum')),
        isSemantics(
          label: 'Mum, Not covered yet',
          isInMutuallyExclusiveGroup: true,
          hasCheckedState: true,
          isChecked: false,
          hasEnabledState: true,
          isEnabled: false,
          hasTapAction: false,
        ),
      );
      // the others keep their radio state; the current value names the choice that can't be picked, so none is checked
      expect(
        t.getSemantics(find.text('Home')),
        isSemantics(
          label: 'Home, Lake View, tower 2',
          isInMutuallyExclusiveGroup: true,
          hasCheckedState: true,
          isChecked: false,
          hasTapAction: true,
        ),
      );
      h.dispose();
    });

    testWidgets('inside a SheenSkeletonScope it is drawn as the other rows are', (t) async {
      await t.pumpWidget(_group(scoped: true));
      expect(find.byType(SheenDisabled), findsNothing);
      expect(find.byType(SheenListRow), findsNWidgets(3));
      expect(t.takeException(), isNull);
    });
  });

  group('SheenChoice.enabled false in a SheenChoiceLook.tiles group', () {
    Finder tile(int i) => find.byKey(ValueKey('sheen-choice-tile-$i'));
    ShapeDecoration decoration(WidgetTester t, Finder f) => t.widget<DecoratedBox>(f).decoration as ShapeDecoration;

    for (final dir in TextDirection.values) {
      for (final scale in [1.0, _largest]) {
        testWidgets(
          'dimmed, its mark empty and its ring at rest even as the current value, its reason under the title, '
          'no tap (${dir.name}, text scale $scale)',
          (t) async {
            final picked = <String>[];
            await t.pumpWidget(
              _group(look: SheenChoiceLook.tiles, current: 'mum', onPick: picked.add, direction: dir, textScale: scale),
            );
            expect(t.takeException(), isNull);
            final c = SheenColors.light();
            expect(_disabledAround(tile(2)), findsOneWidget);
            expect(_disabledAround(tile(0)), findsNothing);
            final shape = decoration(t, tile(2)).shape as RoundedRectangleBorder;
            expect(shape.side, BorderSide(color: c.separator));
            expect(decoration(t, tile(2)).color, c.surface);
            final mark = find.descendant(
              of: find.byKey(const ValueKey('sheen-choice-tile-mark')).at(2),
              matching: find.byType(DecoratedBox),
            );
            expect((decoration(t, mark).shape as CircleBorder).side, BorderSide(color: c.textTertiary, width: 2));
            expect(find.text('Not covered yet'), findsOneWidget);
            expect(find.text('Garden Street 9'), findsNothing);
            await t.tap(tile(2), warnIfMissed: false);
            expect(picked, isEmpty);
            await t.tap(tile(1));
            expect(picked, ['work']);
          },
        );
      }
    }

    testWidgets('a screen reader hears the card as a disabled radio button with its reason', (t) async {
      final h = t.ensureSemantics();
      await t.pumpWidget(_group(look: SheenChoiceLook.tiles));
      expect(
        t.getSemantics(tile(2)),
        isSemantics(
          label: 'Mum, Not covered yet',
          isInMutuallyExclusiveGroup: true,
          hasCheckedState: true,
          isChecked: false,
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
          hasTapAction: false,
        ),
      );
      h.dispose();
    });

    for (final dir in TextDirection.values) {
      testWidgets('in a box taller than its cards, the group is as tall as its cards (${dir.name})', (t) async {
        await t.pumpWidget(
          host(
            SizedBox(
              width: 360,
              height: 600,
              child: Align(
                alignment: AlignmentDirectional.topStart,
                child: SheenChoiceGroup<String>(
                  look: SheenChoiceLook.tiles,
                  choices: _places,
                  current: 'home',
                  onPick: (_) {},
                ),
              ),
            ),
            direction: dir,
          ),
        );
        expect(t.takeException(), isNull);
        final group = t.getRect(find.byType(SheenChoiceGroup<String>));
        final last = t.getRect(tile(2));
        expect(group.height, lessThan(600));
        expect(group.bottom, moreOrLessEquals(last.bottom, epsilon: .01));
      });
    }
  });

  group('SheenChoice.enabled false in a SheenChoiceList', () {
    Widget list({String? current = 'mum', ValueChanged<String>? onPick, TextDirection dir = TextDirection.ltr}) => host(
      SizedBox(
        width: 360,
        height: 600,
        child: SheenChoiceList<String>(choices: _places, current: current, onPick: onPick ?? (_) {}),
      ),
      direction: dir,
      textScale: _largest,
    );

    for (final dir in TextDirection.values) {
      testWidgets('dimmed, its reason under its title, never ticked, no tap (${dir.name})', (t) async {
        final picked = <String>[];
        await t.pumpWidget(list(onPick: picked.add, dir: dir));
        expect(t.takeException(), isNull);
        expect(_disabledAround(find.text('Mum')), findsOneWidget);
        expect(find.text('Not covered yet'), findsOneWidget);
        expect(find.text('Garden Street 9'), findsNothing);
        expect(find.byWidgetPredicate((w) => w is SheenIcon && w.name == SheenIcons.check), findsNothing);
        await t.tap(find.text('Mum'), warnIfMissed: false);
        expect(picked, isEmpty);
        await t.tap(find.text('Home'));
        expect(picked, ['home']);
      });
    }

    testWidgets('a screen reader hears it as disabled, its reason after its title', (t) async {
      final h = t.ensureSemantics();
      await t.pumpWidget(list());
      expect(
        t.getSemantics(find.text('Mum')),
        isSemantics(
          label: 'Mum, Not covered yet',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
          hasTapAction: false,
          hasSelectedState: true,
          isSelected: false,
        ),
      );
      // every row says its label once, not again in its texts
      expect(
        t.getSemantics(find.text('Home')),
        isSemantics(label: 'Home, Lake View, tower 2', isButton: true, isEnabled: true, hasTapAction: true),
      );
      h.dispose();
    });
  });
}
