import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

Widget shower(void Function(BuildContext c) show) => host(
  Builder(
    builder: (c) => GestureDetector(onTap: () => show(c), child: const Text('show')),
  ),
);

Future<void> open(WidgetTester t, void Function(BuildContext c) show) async {
  await t.pumpWidget(shower(show));
  await t.tap(find.text('show'));
  await t.pump();
  // the toast fades in; screen readers reach it once it shows
  await t.pump(const Duration(milliseconds: 300));
}

void main() {
  tearDown(SheenToast.hide);

  testWidgets('an action shows its label at the end of the toast', (t) async {
    await open(
      t,
      (c) => SheenToast.show(c, 'No connection', tone: SheenTone.danger, actionLabel: 'Retry', onAction: () {}),
    );
    expect(find.text('Retry'), findsOneWidget);
    final toast = find.byKey(const ValueKey('sheen-toast'));
    expect(find.descendant(of: toast, matching: find.text('Retry')), findsOneWidget);
    expect(t.getRect(find.text('Retry')).left, greaterThan(t.getRect(find.text('No connection')).right));
    SheenToast.hide();
  });

  testWidgets('the action is a tonal capsule at least 40 high', (t) async {
    await open(t, (c) => SheenToast.show(c, 'No connection', actionLabel: 'Retry', onAction: () {}));
    final button = find.byKey(const ValueKey('sheen-toast-action'));
    expect(t.getSize(button).height, greaterThanOrEqualTo(40));
    final box = t.widget<DecoratedBox>(find.descendant(of: button, matching: find.byType(DecoratedBox)).first);
    expect((box.decoration as ShapeDecoration).color, SheenColors.light().fillTonal);
    SheenToast.hide();
  });

  testWidgets('a tap on the action closes the toast and calls it once', (t) async {
    var acted = 0;
    await open(t, (c) => SheenToast.show(c, 'No connection', actionLabel: 'Retry', onAction: () => acted++));
    await t.tap(find.text('Retry'));
    await t.pump();
    expect(acted, 1);
    expect(find.text('No connection'), findsNothing);
  });

  testWidgets('the action may show a new toast, and that toast stays', (t) async {
    late BuildContext ctx;
    await open(t, (c) {
      ctx = c;
      SheenToast.show(c, 'No connection', actionLabel: 'Retry', onAction: () => SheenToast.show(ctx, 'Sending'));
    });
    await t.tap(find.text('Retry'));
    await t.pump();
    expect(find.text('No connection'), findsNothing);
    expect(find.text('Sending'), findsOneWidget);
    SheenToast.hide();
  });

  testWidgets('a tap on the message still closes the toast without the action', (t) async {
    var acted = 0;
    await open(t, (c) => SheenToast.show(c, 'No connection', actionLabel: 'Retry', onAction: () => acted++));
    await t.tap(find.text('No connection'));
    await t.pump();
    expect(acted, 0);
    expect(find.text('No connection'), findsNothing);
  });

  testWidgets('a screen reader hears the message and the action as its own button', (t) async {
    final handle = t.ensureSemantics();
    await open(t, (c) => SheenToast.show(c, 'No connection', actionLabel: 'Retry', onAction: () {}));
    expect(find.bySemanticsLabel('No connection'), findsOneWidget);
    expect(
      t.getSemantics(find.byKey(const ValueKey('sheen-toast-action'))),
      matchesSemantics(label: 'Retry', isButton: true, hasEnabledState: true, isEnabled: true, hasTapAction: true),
    );
    SheenToast.hide();
    handle.dispose();
  });

  testWidgets('a toast without an action reads as one button, as before', (t) async {
    final handle = t.ensureSemantics();
    await open(t, (c) => SheenToast.show(c, 'Saved'));
    expect(t.getSemantics(find.byKey(const ValueKey('sheen-toast'))), isSemantics(label: 'Saved', isButton: true));
    SheenToast.hide();
    handle.dispose();
  });

  testWidgets('it leaves after its reading time; with a screen reader on, a toast with an action stays', (t) async {
    await open(t, (c) => SheenToast.show(c, 'No connection', actionLabel: 'Retry', onAction: () {}));
    await t.pump(const Duration(seconds: 3, milliseconds: 100));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('No connection'), findsNothing);

    t.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(accessibleNavigation: true);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await open(t, (c) => SheenToast.show(c, 'No connection', actionLabel: 'Retry', onAction: () {}));
    await t.pump(const Duration(seconds: 10));
    expect(find.text('No connection'), findsOneWidget);
    // without an action it still leaves
    await open(t, (c) => SheenToast.show(c, 'Saved'));
    await t.pump(const Duration(seconds: 3, milliseconds: 100));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('Saved'), findsNothing);
  });
}
