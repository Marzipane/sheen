import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _choices = [
  SheenChoice(value: 'card', title: 'Card', icon: SheenIcons.card),
  SheenChoice(value: 'wallet', title: 'Wallet', detail: 'Balance 120', icon: SheenIcons.wallet),
  SheenChoice(value: 'new', title: 'Add a card'),
];

Widget _group({
  String? current = 'wallet',
  ValueChanged<String>? onPick,
  List<SheenChoice<String>> choices = _choices,
  TextDirection direction = TextDirection.ltr,
  Brightness brightness = Brightness.light,
}) => host(
  SizedBox(
    width: 360,
    height: 700,
    // in a page's own scroll, with other content around it
    child: SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Pay with'),
          SheenChoiceGroup<String>(choices: choices, current: current, onPick: onPick ?? (_) {}),
          const Text('After the group'),
        ],
      ),
    ),
  ),
  direction: direction,
  brightness: brightness,
);

Finder _row(String title) => find.ancestor(of: find.text(title), matching: find.byType(SheenListRow));

/// The check of the row titled [title], and whether it shows.
Visibility _check(WidgetTester t, String title) =>
    t.widget<Visibility>(find.descendant(of: _row(title), matching: find.byType(Visibility)));

Finder _checkIcon(String title) => find.descendant(
  of: _row(title),
  matching: find.byWidgetPredicate((w) => w is SheenIcon && w.name == SheenIcons.check),
);

SheenColors _colors(Brightness b) => b == Brightness.light ? SheenColors.light() : SheenColors.dark();

void main() {
  group('SheenChoiceGroup', () {
    testWidgets('one grouped card in the page\'s flow: as tall as its rows, no filter field however many', (t) async {
      await t.pumpWidget(_group());
      expect(find.byType(SheenListGroup), findsOneWidget);
      expect(find.byType(SheenListRow), findsNWidgets(3));
      expect(t.getRect(find.text('After the group')).top, t.getRect(find.byType(SheenChoiceGroup<String>)).bottom);
      await t.pumpWidget(
        _group(
          choices: [for (var i = 0; i < 20; i++) SheenChoice(value: '$i', title: 'Option $i')],
          current: '3',
        ),
      );
      expect(find.byType(EditableText), findsNothing);
      expect(find.byType(SheenListRow), findsNWidgets(20));
      expect(t.takeException(), isNull);
    });

    for (final b in Brightness.values) {
      testWidgets('a check in the accent text colour on the current choice; the others keep its room ($b)', (t) async {
        await t.pumpWidget(_group(brightness: b));
        final c = _colors(b);
        expect(_check(t, 'Wallet').visible, isTrue);
        expect(_check(t, 'Card').visible, isFalse);
        expect(_check(t, 'Add a card').visible, isFalse);
        final check = t.widget<SheenIcon>(_checkIcon('Wallet'));
        expect(check.size, 18);
        expect(check.color, c.accentText);
        // the hidden check keeps its room, and a row never shows a chevron
        expect(t.getSize(_checkIcon('Card')), t.getSize(_checkIcon('Wallet')));
        expect(find.byWidgetPredicate((w) => w is SheenIcon && w.name == SheenIcons.chevron), findsNothing);
      });

      testWidgets('titles 17 bold in the text colour, the detail 13 in the secondary text colour ($b)', (t) async {
        await t.pumpWidget(_group(brightness: b));
        final c = _colors(b);
        final title = t.widget<Text>(find.text('Wallet')).style!;
        expect(title.fontSize, 17);
        expect(title.fontWeight, SheenWeight.bold);
        expect(title.color, c.text);
        final detail = t.widget<Text>(find.text('Balance 120')).style!;
        expect(detail.fontSize, 13);
        expect(detail.color, c.textSecondary);
      });
    }

    testWidgets('a choice with an icon has a 30-point glyph tile at the start; one without has none', (t) async {
      await t.pumpWidget(_group());
      final glyph = find.descendant(
        of: _row('Card'),
        matching: find.byWidgetPredicate((w) => w is SheenIcon && w.name == SheenIcons.card),
      );
      expect(glyph, findsOneWidget);
      final tile = t.getRect(find.ancestor(of: glyph, matching: find.byType(Container)).first);
      expect(tile.size, const Size(30, 30));
      expect(t.getRect(find.text('Card')).left, greaterThan(tile.right));
      // the row without an icon draws only its check, and its title starts 16 from the row's edge
      expect(find.descendant(of: _row('Add a card'), matching: find.byType(SheenIcon)), findsOneWidget);
      expect(t.getRect(find.text('Add a card')).left - t.getRect(_row('Add a card')).left, 16);
    });

    testWidgets('a one-line row is 54 high with a glyph tile, 12 above and below it, and 52 without', (t) async {
      for (final dir in TextDirection.values) {
        await t.pumpWidget(_group(direction: dir));
        final row = t.getRect(_row('Card'));
        final tile = t.getRect(
          find
              .ancestor(
                of: find.descendant(
                  of: _row('Card'),
                  matching: find.byWidgetPredicate((w) => w is SheenIcon && w.name == SheenIcons.card),
                ),
                matching: find.byType(Container),
              )
              .first,
        );
        expect(row.height, 54, reason: '$dir');
        expect(tile.top - row.top, 12, reason: '$dir');
        expect(row.bottom - tile.bottom, 12, reason: '$dir');
        // 12 between the tile and the title
        final title = t.getRect(find.text('Card'));
        expect(dir == TextDirection.ltr ? title.left - tile.right : tile.left - title.right, 12, reason: '$dir');
        expect(t.getSize(_row('Add a card')).height, 52, reason: '$dir');
      }
    });

    testWidgets('rows are at least 52 high, 16 at the sides, the check at the end', (t) async {
      await t.pumpWidget(_group());
      final group = t.getRect(find.byType(SheenListGroup));
      expect(t.getSize(_row('Add a card')).height, 52);
      expect(t.getRect(_row('Add a card')).left - group.left, 2);
      expect(t.getRect(find.text('Add a card')).left - t.getRect(_row('Add a card')).left, 16);
      expect(t.getRect(_row('Wallet')).right - t.getRect(_checkIcon('Wallet')).right, 16);
    });

    testWidgets('right to left the tile sits at the right and the check at the left', (t) async {
      await t.pumpWidget(_group(direction: TextDirection.rtl));
      final row = t.getRect(_row('Wallet'));
      expect(t.getRect(_checkIcon('Wallet')).left - row.left, 16);
      expect(t.getRect(find.text('Wallet')).right, lessThan(row.right - 30));
    });

    testWidgets('a tap picks the choice\'s value', (t) async {
      final picked = <String>[];
      await t.pumpWidget(_group(onPick: picked.add));
      await t.tap(find.text('Card'));
      await t.tap(find.text('Wallet'));
      expect(picked, ['card', 'wallet']);
    });

    testWidgets('a screen reader hears a radio group: each row checked or not, one of a group', (t) async {
      final h = t.ensureSemantics();
      await t.pumpWidget(_group());
      expect(
        t.getSemantics(find.text('Wallet')),
        isSemantics(
          label: 'Wallet, Balance 120',
          isInMutuallyExclusiveGroup: true,
          hasCheckedState: true,
          isChecked: true,
          hasTapAction: true,
        ),
      );
      for (final title in ['Card', 'Add a card']) {
        expect(
          t.getSemantics(find.text(title)),
          isSemantics(
            label: title,
            isInMutuallyExclusiveGroup: true,
            hasCheckedState: true,
            isChecked: false,
            hasTapAction: true,
          ),
        );
      }
      // the rows sit in one node whose role is a radio group
      final group = t.getSemantics(find.byType(SheenListGroup));
      expect(group.getSemanticsData().role, SemanticsRole.radioGroup);
      expect(t.getSemantics(find.text('Card')).parent, group);
      h.dispose();
    });

    testWidgets('no current value checks nothing', (t) async {
      await t.pumpWidget(_group(current: null));
      for (final title in ['Card', 'Wallet', 'Add a card']) {
        expect(_check(t, title).visible, isFalse);
      }
    });
  });
}
