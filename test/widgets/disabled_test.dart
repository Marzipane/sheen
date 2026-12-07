import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// The opacities of the [Opacity] widgets above [finder].
List<double> _opacitiesAbove(WidgetTester t, Finder finder) => [
  for (final o in t.widgetList<Opacity>(find.ancestor(of: finder, matching: find.byType(Opacity)))) o.opacity,
];

/// The hairlines between a [SheenListGroup]'s rows, from the top.
final _hairlines = find.descendant(
  of: find.byType(SheenListGroup),
  matching: find.byWidgetPredicate((w) => w is SizedBox && w.height == .5),
);

void main() {
  group('SheenDisabled around a list row in a group', () {
    late List<String> taps;
    Widget group() => SizedBox(
      width: 361,
      child: SheenListGroup(
        children: [
          SheenListRow(title: 'Notifications', onTap: () => taps.add('Notifications')),
          SheenDisabled(
            child: SheenListRow(title: 'Sync now', tone: SheenTone.danger, onTap: () => taps.add('Sync now')),
          ),
          SheenListRow(title: 'Language', value: 'English', onTap: () => taps.add('Language')),
        ],
      ),
    );

    setUp(() => taps = []);

    testWidgets('dims the row to 40 % and the hairline above it with it; the hairline under it and the other rows '
        'stay', (t) async {
      await t.pumpWidget(host(group()));
      expect(_opacitiesAbove(t, find.text('Sync now')), contains(SheenOpacity.disabled));
      expect(_opacitiesAbove(t, find.text('Notifications')), isNot(contains(SheenOpacity.disabled)));
      expect(_opacitiesAbove(t, find.text('Language')), isNot(contains(SheenOpacity.disabled)));
      expect(_hairlines, findsNWidgets(2));
      // on sheen's web pages each row draws the hairline above it as its top border, which dims with the row
      expect(_opacitiesAbove(t, _hairlines.at(0)), contains(SheenOpacity.disabled));
      expect(_opacitiesAbove(t, _hairlines.at(1)), isNot(contains(SheenOpacity.disabled)));
      // the group's ground stays at full strength
      expect(_opacitiesAbove(t, find.byType(SheenCard)), isNot(contains(SheenOpacity.disabled)));
    });

    testWidgets('takes no taps; the other rows do', (t) async {
      await t.pumpWidget(host(group()));
      await t.tap(find.text('Sync now'), warnIfMissed: false);
      await t.tap(find.text('Notifications'));
      await t.tap(find.text('Language'));
      expect(taps, ['Notifications', 'Language']);
    });

    testWidgets('a screen reader hears the row as a disabled button it cannot tap', (t) async {
      final semantics = t.ensureSemantics();
      await t.pumpWidget(host(group()));
      expect(
        t.getSemantics(find.bySemanticsLabel('Sync now')),
        isSemantics(isButton: true, hasEnabledState: true, isEnabled: false, hasTapAction: false),
      );
      expect(
        t.getSemantics(find.bySemanticsLabel('Notifications')),
        isSemantics(isButton: true, hasEnabledState: true, isEnabled: true, hasTapAction: true),
      );
      semantics.dispose();
    });
  });

  group('SheenDisabled around a card', () {
    late int taps;
    Widget card() => SizedBox(
      width: 361,
      child: SheenDisabled(
        child: SheenCard(
          padding: const EdgeInsets.all(SheenSpace.l),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Due on the day'),
              SheenSecondaryButton(label: 'Pay by card', expand: true, onPressed: () => taps++),
            ],
          ),
        ),
      ),
    );

    setUp(() => taps = 0);

    testWidgets('dims the whole card once, its button included', (t) async {
      await t.pumpWidget(host(card()));
      expect(_opacitiesAbove(t, find.byType(SheenCard)), contains(SheenOpacity.disabled));
      // the button keeps its own full strength under the card's 40 %, so it is not dimmed twice
      expect(_opacitiesAbove(t, find.text('Pay by card')).where((o) => o == SheenOpacity.disabled), hasLength(1));
    });

    testWidgets('its button takes no tap and reads as disabled, and the card\'s text reads as disabled', (t) async {
      final semantics = t.ensureSemantics();
      await t.pumpWidget(host(card()));
      await t.tap(find.text('Pay by card'), warnIfMissed: false);
      expect(taps, 0);
      expect(
        t.getSemantics(find.bySemanticsLabel('Pay by card')),
        isSemantics(isButton: true, hasEnabledState: true, isEnabled: false, hasTapAction: false),
      );
      expect(
        t.getSemantics(find.bySemanticsLabel('Due on the day')),
        isSemantics(hasEnabledState: true, isEnabled: false),
      );
      semantics.dispose();
    });
  });

  testWidgets('takes no focus and no hover', (t) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    var entered = 0;
    Widget target() => MouseRegion(
      onEnter: (_) => entered++,
      child: Focus(
        focusNode: node,
        child: const SizedBox(key: ValueKey('target'), width: 120, height: 44),
      ),
    );
    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(300, 300));
    addTearDown(mouse.removePointer);

    // the same target without SheenDisabled takes both
    await t.pumpWidget(host(target()));
    node.requestFocus();
    await t.pump();
    expect(node.hasFocus, isTrue);
    await mouse.moveTo(t.getCenter(find.byKey(const ValueKey('target'))));
    await t.pump();
    expect(entered, 1);
    await mouse.moveTo(const Offset(300, 300));
    node.unfocus();
    await t.pump();

    await t.pumpWidget(host(SheenDisabled(child: target())));
    node.requestFocus();
    await t.pump();
    expect(node.hasFocus, isFalse);
    await mouse.moveTo(t.getCenter(find.byKey(const ValueKey('target'))));
    await t.pump();
    expect(entered, 1);
  });
}
