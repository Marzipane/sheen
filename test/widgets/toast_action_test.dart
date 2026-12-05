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

Future<void> phone(WidgetTester t) async {
  t.view.physicalSize = const Size(360, 800);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

void main() {
  tearDown(SheenToast.hide);
  warningGlyphTests();

  for (final dir in TextDirection.values) {
    testWidgets('on a 360 wide phone at 100 % the action stays in the row (${dir.name})', (t) async {
      await phone(t);
      await t.pumpWidget(
        host(
          Builder(
            builder: (c) => GestureDetector(
              onTap: () => SheenToast.show(c, 'No connection', actionLabel: 'Retry', onAction: () {}),
              child: const Text('show'),
            ),
          ),
          direction: dir,
        ),
      );
      await t.tap(find.text('show'));
      await t.pump(const Duration(milliseconds: 300));
      final action = t.getRect(find.byKey(const ValueKey('sheen-toast-action')));
      final message = t.getRect(find.text('No connection'));
      expect(action.top, lessThan(message.bottom));
      expect(dir == TextDirection.ltr ? action.left > message.right : action.right < message.left, isTrue);
      SheenToast.hide();
    });

    for (final scale in [2.0, 3.0]) {
      testWidgets(
        'on a 360 wide phone at ${(scale * 100).round()} % the action moves under the message (${dir.name})',
        (t) async {
          await phone(t);
          await t.pumpWidget(
            host(
              Builder(
                builder: (c) => GestureDetector(
                  onTap: () => SheenToast.show(
                    c,
                    'No connection. Saved; it will send when online.',
                    actionLabel: 'Retry',
                    onAction: () {},
                  ),
                  child: const Text('show'),
                ),
              ),
              direction: dir,
              textScale: scale,
            ),
          );
          await t.tap(find.text('show'));
          await t.pump(const Duration(milliseconds: 300));
          expect(t.takeException(), isNull);
          final toast = t.getRect(find.byKey(const ValueKey('sheen-toast')));
          final action = t.getRect(find.byKey(const ValueKey('sheen-toast-action')));
          final message = t.getRect(find.text('No connection. Saved; it will send when online.'));
          expect(action.top, greaterThanOrEqualTo(message.bottom));
          // the message has the toast's width, the action sits at its end, and both stay inside the toast
          expect(message.width, greaterThan(toast.width / 2));
          expect(toast.contains(action.topLeft) && toast.contains(action.bottomRight - const Offset(1, 1)), isTrue);
          final endGap = dir == TextDirection.ltr ? toast.right - action.right : action.left - toast.left;
          expect(endGap, closeTo(10, 1));
          SheenToast.hide();
        },
      );
    }
  }

  testWidgets('actionLabel and onAction come together: either alone fails in debug', (t) async {
    await open(t, (c) => SheenToast.show(c, 'No connection', actionLabel: 'Retry'));
    expect(t.takeException(), isAssertionError);
    await open(t, (c) => SheenToast.show(c, 'No connection', onAction: () {}));
    expect(t.takeException(), isAssertionError);
  });

  testWidgets('a screen reader hears the message and the action', (t) async {
    await open(t, (c) => SheenToast.show(c, 'No connection', actionLabel: 'Retry', onAction: () {}));
    expect(t.takeAnnouncements().map((a) => a.message), contains('No connection\nRetry'));
    SheenToast.hide();
  });

  testWidgets('with a screen reader on, it also hears that the toast stays, in the scope strings', (t) async {
    t.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(accessibleNavigation: true);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await open(t, (c) => SheenToast.show(c, 'No connection', actionLabel: 'Retry', onAction: () {}));
    expect(t.takeAnnouncements().map((a) => a.message), contains('No connection\nRetry\nStays until you tap it'));
    SheenToast.hide();
    await t.pumpWidget(
      host(
        Builder(
          builder: (c) => GestureDetector(
            onTap: () => SheenToast.show(c, 'Pas de connexion', actionLabel: 'Réessayer', onAction: () {}),
            child: const Text('show'),
          ),
        ),
        strings: const SheenStrings(staysUntilTapped: 'Reste affiché'),
      ),
    );
    await t.tap(find.text('show'));
    await t.pump();
    expect(t.takeAnnouncements().map((a) => a.message), contains('Pas de connexion\nRéessayer\nReste affiché'));
    SheenToast.hide();
  });

  testWidgets('the action takes taps in at least SheenSpace.hit around its 40 high capsule', (t) async {
    var acted = 0;
    await open(t, (c) => SheenToast.show(c, 'No connection', actionLabel: 'Retry', onAction: () => acted++));
    final target = find.byKey(const ValueKey('sheen-toast-action'));
    expect(t.getSize(target).height, greaterThanOrEqualTo(SheenSpace.hit));
    final capsule = t.getRect(find.descendant(of: target, matching: find.byType(DecoratedBox)).first);
    expect(capsule.height, 40);
    // a tap just above the capsule, still inside the tap area, runs the action
    await t.tapAt(Offset(capsule.center.dx, capsule.top - 1));
    await t.pump();
    expect(acted, 1);
  });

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

void warningGlyphTests() {
  testWidgets('a danger toast takes the warning triangle as its glyph; the X stays its default', (t) async {
    await open(t, (c) => SheenToast.show(c, 'No connection', tone: SheenTone.danger, icon: SheenIcons.warning));
    expect(t.widget<SheenIcon>(find.byType(SheenIcon)).name, SheenIcons.warning);
    expect(t.widget<SheenIcon>(find.byType(SheenIcon)).color, SheenColors.light().danger);
    SheenToast.hide();
    await open(t, (c) => SheenToast.show(c, 'No connection', tone: SheenTone.danger));
    expect(t.widget<SheenIcon>(find.byType(SheenIcon)).name, SheenIcons.xCircle);
    SheenToast.hide();
  });
}
