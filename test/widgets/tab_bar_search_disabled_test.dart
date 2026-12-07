import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _tabs = [
  SheenTabItem(icon: SheenIcons.home, label: 'Home'),
  SheenTabItem(icon: SheenIcons.calendar, label: 'Today'),
  SheenTabItem(icon: SheenIcons.user, label: 'Profile'),
];

Widget _bar({
  VoidCallback? onSearch,
  ValueChanged<int>? onSelect,
  SheenGlassVariant variant = SheenGlassVariant.regular,
  bool minimized = false,
}) => host(
  Padding(
    padding: const EdgeInsets.only(top: 200),
    child: SizedBox(
      width: 390,
      child: SheenTabBar(
        items: _tabs,
        index: 0,
        onSelect: onSelect ?? (_) {},
        onSearch: onSearch,
        searchLabel: 'Chat',
        searchIcon: SheenIcons.plus,
        searchVariant: variant,
        minimized: minimized,
      ),
    ),
  ),
);

/// The circle's glyph.
final _glyph = find.byWidgetPredicate((w) => w is SheenIcon && w.name == SheenIcons.plus).first;

/// The opacities of the [Opacity] widgets above [finder].
List<double> _opacitiesAbove(WidgetTester t, Finder finder) => [
  for (final o in t.widgetList<Opacity>(find.ancestor(of: finder, matching: find.byType(Opacity)))) o.opacity,
];

/// The glass under the circle's glyph, on prominent glass or the minimized bar.
Finder _circleGlass(Finder glyph) => find.ancestor(of: glyph, matching: find.byType(SheenGlass)).first;

void main() {
  for (final variant in SheenGlassVariant.values) {
    testWidgets('onSearch null: the circle dims to 40 % on ${variant.name} glass and takes no tap; the tabs still '
        'work', (t) async {
      final picked = <int>[];
      await t.pumpWidget(_bar(variant: variant, onSelect: picked.add));
      final glyph = find.byWidgetPredicate((w) => w is SheenIcon && w.name == SheenIcons.plus).first;
      expect(_opacitiesAbove(t, glyph), contains(SheenOpacity.disabled));
      if (variant != SheenGlassVariant.regular) {
        // its own glass dims with it; on regular glass the circle is the bar's own glass and its glyph dims
        expect(_opacitiesAbove(t, _circleGlass(glyph)), contains(SheenOpacity.disabled));
      }
      await t.tap(find.bySemanticsLabel('Chat'));
      await t.tap(find.text('Today'));
      expect(picked, [1]);
    });
  }

  testWidgets('onSearch null on the minimized bar: the circle and its glass dim to 40 %', (t) async {
    await t.pumpWidget(_bar(minimized: true));
    expect(_opacitiesAbove(t, _circleGlass(_glyph)), contains(SheenOpacity.disabled));
    await t.tap(_glyph);
  });

  testWidgets('a screen reader hears the circle as a disabled button it cannot tap', (t) async {
    final semantics = t.ensureSemantics();
    await t.pumpWidget(_bar());
    expect(
      t.getSemantics(find.bySemanticsLabel('Chat')),
      isSemantics(label: 'Chat', isButton: true, hasEnabledState: true, isEnabled: false, hasTapAction: false),
    );
    await t.pumpWidget(_bar(onSearch: () {}));
    expect(
      t.getSemantics(find.bySemanticsLabel('Chat')),
      isSemantics(label: 'Chat', isButton: true, hasEnabledState: true, isEnabled: true, hasTapAction: true),
    );
    semantics.dispose();
  });

  testWidgets('the lens does not slide on to a disabled circle: it stops on the last tab, which letting go opens', (
    t,
  ) async {
    final picked = <int>[];
    await t.pumpWidget(_bar(onSelect: picked.add));
    final from = t.getCenter(find.text('Home'));
    final to = t.getCenter(find.bySemanticsLabel('Chat'));
    final gesture = await t.startGesture(from);
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    for (var i = 1; i <= 8; i++) {
      await gesture.moveTo(Offset.lerp(from, to, i / 8)!);
      await t.pump(const Duration(milliseconds: 16));
    }
    final lens = find.byKey(const ValueKey('tab-lens-lifted'));
    // the lens stays a tab wide over the last tab
    expect(t.getSize(lens).width, greaterThan(t.getSize(lens).height));
    // the lifted bar grows about its centre: the last tab is where it is now, the bar's own and not the lens' copy
    expect(t.getCenter(lens).dx, closeTo(t.getCenter(find.text('Profile').first).dx, 2));
    await gesture.up();
    await t.pumpAndSettle();
    expect(picked, [2]);
  });

  testWidgets('a callback keeps the circle at full strength', (t) async {
    var searched = 0;
    await t.pumpWidget(_bar(onSearch: () => searched++, variant: SheenGlassVariant.prominent));
    final glyph = find.byWidgetPredicate((w) => w is SheenIcon && w.name == SheenIcons.plus).first;
    expect(_opacitiesAbove(t, glyph), isNot(contains(SheenOpacity.disabled)));
    await t.tap(find.bySemanticsLabel('Chat'));
    expect(searched, 1);
  });
}
