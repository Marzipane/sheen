import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _sorts = [
  SheenChoice(value: 'new', title: 'Newest first'),
  SheenChoice(value: 'old', title: 'Oldest first'),
  SheenChoice(value: 'price', title: 'Price'),
];

Widget _group({Color? color, bool sheet = false}) {
  final group = SizedBox(
    width: 360,
    child: SheenChoiceGroup<String>(choices: _sorts, current: 'old', onPick: (_) {}, color: color),
  );
  return host(sheet ? SheenNested(child: group) : group);
}

/// The fill of the group's card.
BoxDecoration _card(WidgetTester t) =>
    t.widget<Container>(find.descendant(of: find.byType(SheenCard), matching: find.byType(Container)).first).decoration!
        as BoxDecoration;

/// The hairlines between the rows: half-point boxes in the separator colour.
Finder get _hairlines => find.descendant(
  of: find.byType(SheenListGroup),
  matching: find.byWidgetPredicate((w) => w is ColoredBox && w.color == SheenColors.light().separator),
);

void main() {
  group('SheenChoiceGroup.color', () {
    testWidgets('is handed to its SheenListGroup, which fills its card with it', (t) async {
      const ground = Color(0xFFFFFFFF);
      for (final sheet in [false, true]) {
        await t.pumpWidget(_group(color: ground, sheet: sheet));
        expect(t.widget<SheenListGroup>(find.byType(SheenListGroup)).color, ground, reason: 'sheet $sheet');
        expect(_card(t).color, ground, reason: 'sheet $sheet');
      }
    });

    testWidgets('a sort list on the sheet\'s own ground: the sheet colour, no shadow, hairlines between rows', (
      t,
    ) async {
      final c = SheenColors.light();
      await t.pumpWidget(_group(color: c.sheet, sheet: true));
      expect(_card(t).color, c.sheet);
      expect(_card(t).boxShadow, isNull);
      expect(_hairlines, findsNWidgets(2));
      // the rows and the check keep their look: the check in the accent text colour on the current row only
      final check = find.byWidgetPredicate((w) => w is SheenIcon && w.name == SheenIcons.check);
      expect(t.widgetList<SheenIcon>(check).map((i) => i.color).toSet(), {c.accentText});
      final shown = t.widgetList<Visibility>(find.byType(Visibility)).map((v) => v.visible).toList();
      expect(shown, [false, true, false]);
    });

    testWidgets('null, the default, keeps the group as it was: surface on a page, muted surface in a sheet', (t) async {
      expect(SheenChoiceGroup<String>(choices: _sorts, onPick: (_) {}).color, isNull);
      final c = SheenColors.light();
      await t.pumpWidget(_group());
      expect(t.widget<SheenListGroup>(find.byType(SheenListGroup)).color, isNull);
      expect(_card(t).color, c.surface);
      await t.pumpWidget(_group(sheet: true));
      expect(_card(t).color, c.surfaceMuted);
    });
  });
}
