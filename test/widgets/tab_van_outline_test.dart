import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

Iterable<SheenIcon> _glyphs(WidgetTester t, String name) =>
    t.widgetList<SheenIcon>(find.byWidgetPredicate((w) => w is SheenIcon && w.name == name));

Widget _bar(List<SheenTabItem> items, {int index = 0, bool top = false}) => SizedBox(
  width: top ? 700 : 390,
  child: top
      ? SheenTopTabBar(items: items, index: index, onSelect: (_) {})
      : SheenTabBar(items: items, index: index, onSelect: (_) {}, onSearch: () {}, searchLabel: 'Search'),
);

void main() {
  for (final top in [false, true]) {
    final name = top ? 'SheenTopTabBar' : 'SheenTabBar';
    for (final dir in TextDirection.values) {
      testWidgets('$name: a van tab keeps its outline, idle and selected, though the van has a filled glyph ($dir)', (
        t,
      ) async {
        const items = [
          SheenTabItem(icon: SheenIcons.van, label: 'Route'),
          SheenTabItem(icon: SheenIcons.heart, label: 'Saved'),
        ];
        for (final index in [0, 1]) {
          await t.pumpWidget(
            host(
              _bar(items, index: index, top: top),
              direction: dir,
            ),
          );
          expect(t.takeException(), isNull);
          expect(_glyphs(t, SheenIcons.van), isNotEmpty, reason: 'index $index');
          expect(_glyphs(t, SheenIcons.van).every((i) => !i.filled), isTrue, reason: 'index $index');
          // a glyph whose filled form is a tab's still fills, as before
          expect(_glyphs(t, SheenIcons.heart).every((i) => i.filled), isTrue, reason: 'index $index');
        }
      });
    }

    testWidgets('$name: a tab that names the filled van draws it filled', (t) async {
      const items = [
        SheenTabItem(icon: SheenIcons.vanFill, label: 'Route'),
        SheenTabItem(icon: SheenIcons.heart, label: 'Saved'),
      ];
      await t.pumpWidget(host(_bar(items, top: top)));
      expect(_glyphs(t, SheenIcons.vanFill), isNotEmpty);
      expect(_glyphs(t, SheenIcons.vanFill).every((i) => i.filled || i.name.endsWith('.fill')), isTrue);
      expect(
        t.widget<SheenIcon>(find.byWidgetPredicate((w) => w is SheenIcon && w.name == SheenIcons.vanFill).first).svg(),
        contains('fill="#000"'),
      );
    });
  }
}
