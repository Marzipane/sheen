import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// The largest text scale the tests take, as the other largest-text tests do.
const double _largest = 3.1;

const _places = [
  SheenChoice(value: 'home', title: 'Home', detail: 'Lake View, tower 2', icon: SheenIcons.home),
  SheenChoice(value: 'work', title: 'Work', detail: 'Harbour Road 5', icon: SheenIcons.suitcase),
];

Widget _group({
  required List<SheenChoiceAction> actions,
  ValueChanged<String>? onPick,
  TextDirection direction = TextDirection.ltr,
  double textScale = 1,
  Brightness brightness = Brightness.light,
  bool scoped = false,
}) {
  Widget group = SizedBox(
    width: 360,
    child: SheenChoiceGroup<String>(choices: _places, current: 'home', actions: actions, onPick: onPick ?? (_) {}),
  );
  if (scoped) group = SheenSkeletonScope(label: 'Loading', child: group);
  return host(
    SingleChildScrollView(child: group),
    direction: direction,
    textScale: textScale,
    brightness: brightness,
  );
}

Finder _row(String title) => find.ancestor(of: find.text(title), matching: find.byType(SheenListRow));

Finder _icon(Finder row, String name) =>
    find.descendant(of: row, matching: find.byWidgetPredicate((w) => w is SheenIcon && w.name == name));

SheenColors _colors(Brightness b) => b == Brightness.light ? SheenColors.light() : SheenColors.dark();

void main() {
  group('SheenChoiceGroup.actions', () {
    test('none by default', () {
      expect(SheenChoiceGroup<String>(choices: _places, onPick: (_) {}).actions, isEmpty);
    });

    for (final dir in TextDirection.values) {
      for (final scale in [1.0, _largest]) {
        final name = '${dir.name}, text scale $scale';

        testWidgets(
          'a row after the choices, in the same card: its glyph tile, its title in bold and a chevron where a '
          'choice has its check ($name)',
          (t) async {
            await t.pumpWidget(
              _group(
                actions: [SheenChoiceAction(title: 'Add a new address', icon: SheenIcons.plus, onTap: () {})],
                direction: dir,
                textScale: scale,
              ),
            );
            expect(t.takeException(), isNull);
            expect(find.byType(SheenListGroup), findsOneWidget);
            final rows = find.descendant(of: find.byType(SheenListGroup), matching: find.byType(SheenListRow));
            expect(rows, findsNWidgets(3));
            // the action is the last row of the card, under the choices, with a hairline between
            final action = t.getRect(_row('Add a new address'));
            expect(action.top, greaterThan(t.getRect(_row('Work')).bottom));
            expect(t.getRect(find.byType(SheenListGroup)).bottom - action.bottom, lessThan(1));
            expect(_icon(_row('Add a new address'), SheenIcons.chevron), findsOneWidget);
            expect(_icon(_row('Add a new address'), SheenIcons.check), findsNothing);
            expect(_icon(_row('Add a new address'), SheenIcons.plus), findsOneWidget);
            expect(t.widget<Text>(find.text('Add a new address')).style!.fontWeight, SheenWeight.bold);
            // the tile at the start, the chevron at the end, mirrored in right-to-left text
            final tile = t.getRect(_icon(_row('Add a new address'), SheenIcons.plus));
            final chevron = t.getRect(_icon(_row('Add a new address'), SheenIcons.chevron));
            final title = t.getRect(find.text('Add a new address'));
            final ltr = dir == TextDirection.ltr;
            expect(ltr ? chevron.left : title.left, greaterThanOrEqualTo(ltr ? title.right : chevron.right));
            if (scale == 1) {
              expect(ltr ? title.left : tile.left, greaterThanOrEqualTo(ltr ? tile.right : title.right));
            } else {
              // at the largest text "address" (seven squares of the test font) won't fit beside the tile: the tile
              // goes above the title, at the row's start
              expect(tile.bottom, lessThanOrEqualTo(title.top));
              // the glyph, inside its tile's inset, from the words' start
              final inset = ltr ? tile.left - title.left : title.right - tile.right;
              expect(inset, inInclusiveRange(0, 12));
            }
            // the choices' tile and the action's line up
            final homeTile = t.getRect(_icon(_row('Home'), SheenIcons.home));
            expect(tile.center.dx, moreOrLessEquals(homeTile.center.dx, epsilon: .01));
          },
        );
      }
    }

    testWidgets('a one-line action row is 54 high with a glyph tile, 52 without, as a choice\'s row', (t) async {
      await t.pumpWidget(
        _group(
          actions: [
            // short titles: the test font sets each letter a full em wide
            SheenChoiceAction(title: 'Add one', icon: SheenIcons.plus, onTap: () {}),
            SheenChoiceAction(title: 'See all', onTap: () {}),
          ],
        ),
      );
      expect(t.getSize(_row('Add one')).height, 54);
      expect(t.getSize(_row('See all')).height, 52);
      expect(t.getRect(find.text('See all')).left - t.getRect(_row('See all')).left, 16);
    });

    for (final b in Brightness.values) {
      testWidgets('the chevron 16 points in the tertiary text colour, the title in the text colour ($b)', (t) async {
        await t.pumpWidget(
          _group(
            actions: [SheenChoiceAction(title: 'Add a new address', icon: SheenIcons.plus, onTap: () {})],
            brightness: b,
          ),
        );
        final chevron = t.widget<SheenIcon>(_icon(_row('Add a new address'), SheenIcons.chevron));
        expect(chevron.size, 16);
        expect(chevron.color, _colors(b).textTertiary);
        expect(t.widget<Text>(find.text('Add a new address')).style!.color, _colors(b).text);
      });
    }

    testWidgets('a tap calls the action, not onPick', (t) async {
      final picked = <String>[];
      var added = 0;
      await t.pumpWidget(
        _group(
          actions: [SheenChoiceAction(title: 'Add a new address', icon: SheenIcons.plus, onTap: () => added++)],
          onPick: picked.add,
        ),
      );
      await t.tap(find.text('Add a new address'));
      expect(added, 1);
      expect(picked, isEmpty);
      await t.tap(find.text('Work'));
      expect(picked, ['work']);
    });

    testWidgets('a screen reader hears a button of its own, outside the radio state of the choices', (t) async {
      final h = t.ensureSemantics();
      await t.pumpWidget(
        _group(
          actions: [SheenChoiceAction(title: 'Add a new address', detail: 'Pin it on the map', onTap: () {})],
        ),
      );
      expect(t.takeException(), isNull);
      final action = t.getSemantics(find.text('Add a new address'));
      expect(
        action,
        isSemantics(
          label: 'Add a new address, Pin it on the map',
          isButton: true,
          hasTapAction: true,
          isInMutuallyExclusiveGroup: false,
          hasCheckedState: false,
        ),
      );
      // it sits in the group's node with the choices
      final group = t.getSemantics(find.byType(SheenListGroup));
      expect(group.getSemanticsData().role, SemanticsRole.radioGroup);
      expect(action.parent, group);
      h.dispose();
    });

    testWidgets('inside a SheenSkeletonScope the action row is a skeleton too and takes no tap', (t) async {
      var added = 0;
      await t.pumpWidget(
        _group(
          actions: [SheenChoiceAction(title: 'Add a new address', icon: SheenIcons.plus, onTap: () => added++)],
          scoped: true,
        ),
      );
      await t.tap(find.text('Add a new address'), warnIfMissed: false);
      expect(added, 0);
      expect(t.takeException(), isNull);
    });

    testWidgets('the tiles look draws no actions', (t) async {
      await t.pumpWidget(
        host(
          SizedBox(
            width: 360,
            child: SheenChoiceGroup<String>(
              look: SheenChoiceLook.tiles,
              choices: _places,
              actions: [SheenChoiceAction(title: 'Add', onTap: () {})],
              onPick: (_) {},
            ),
          ),
        ),
      );
      expect(t.takeException(), isAssertionError);
    });
  });
}
