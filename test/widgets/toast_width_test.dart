import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// A 390 × 844 phone; [show] runs on a tap.
Future<void> open(WidgetTester t, void Function(BuildContext c) show, {double width = 390}) async {
  t.view
    ..physicalSize = Size(width, 844)
    ..devicePixelRatio = 1
    ..padding = const FakeViewPadding(top: 47);
  addTearDown(t.view.reset);
  await t.pumpWidget(
    host(
      Builder(
        builder: (c) => GestureDetector(onTap: () => show(c), child: const Text('show')),
      ),
    ),
  );
  await t.tap(find.text('show'));
  await t.pump();
  await t.pump(const Duration(milliseconds: 300));
}

Finder _toast() => find.byKey(const ValueKey('sheen-toast'));

/// The shape the toast's glass draws.
ShapeBorder _shape(WidgetTester t) =>
    t.widget<SheenGlass>(find.descendant(of: _toast(), matching: find.byType(SheenGlass))).shape;

void main() {
  tearDown(SheenToast.hide);

  testWidgets('content, the default, keeps a capsule as wide as its text', (t) async {
    await open(t, (c) => SheenToast.show(c, 'Started', tone: SheenTone.success));
    expect(t.getRect(_toast()).width, lessThan(390 - 32));
    expect(_shape(t), isA<StadiumBorder>());
    SheenToast.hide();
  });

  testWidgets('fill spans the page 16 from each side, an 18-point card, 14 at the sides and 12 above', (t) async {
    await open(t, (c) => SheenToast.show(c, 'Started', tone: SheenTone.success, width: SheenToastWidth.fill));
    final toast = t.getRect(_toast());
    expect(toast.left, 16);
    expect(toast.right, 390 - 16);
    expect(_shape(t), const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(18))));
    final glyph = t.getRect(find.descendant(of: _toast(), matching: find.byType(SheenIcon)));
    expect(glyph.left - toast.left, 14);
    final message = t.getRect(find.text('Started'));
    expect(message.left - glyph.right, 10);
    expect(message.top - toast.top, 12);
    SheenToast.hide();
  });

  testWidgets('fill keeps its action at the end, after the message', (t) async {
    await open(
      t,
      (c) => SheenToast.show(
        c,
        'Wrong code. 2 tries left.',
        tone: SheenTone.danger,
        actionLabel: 'Retry',
        onAction: () {},
        edge: SheenToastEdge.ring,
        width: SheenToastWidth.fill,
      ),
    );
    final toast = t.getRect(_toast());
    final action = t.getRect(find.text('Retry'));
    final message = t.getRect(find.text('Wrong code. 2 tries left.'));
    expect(action.left, greaterThan(message.right));
    expect(action.right, lessThan(toast.right - 14));
    expect(toast.width, 390 - 32);
    SheenToast.hide();
  });

  testWidgets('fill draws the ring round its card shape', (t) async {
    await open(
      t,
      (c) => SheenToast.show(
        c,
        'Not sent',
        tone: SheenTone.danger,
        edge: SheenToastEdge.ring,
        width: SheenToastWidth.fill,
      ),
    );
    final ring = t.widget<DecoratedBox>(
      find.descendant(
        of: _toast(),
        matching: find.byWidgetPredicate((w) => w is DecoratedBox && w.position == DecorationPosition.foreground),
      ),
    );
    final shape = (ring.decoration as ShapeDecoration).shape as RoundedRectangleBorder;
    expect(shape.borderRadius, const BorderRadius.all(Radius.circular(18)));
    SheenToast.hide();
  });

  testWidgets('fill keeps to 520 on a wide window', (t) async {
    await open(t, (c) => SheenToast.show(c, 'Started', width: SheenToastWidth.fill), width: 1000);
    expect(t.getRect(_toast()).width, 520);
    SheenToast.hide();
  });

  testWidgets('every toast draws its message above the glass, so the highlight never greys it', (t) async {
    for (final width in SheenToastWidth.values) {
      await open(t, (c) => SheenToast.show(c, 'Not sent', actionLabel: 'Retry', onAction: () {}, width: width));
      final glass = find.descendant(of: _toast(), matching: find.byType(SheenGlass));
      expect(
        find.descendant(of: glass, matching: find.text('Not sent')),
        findsNothing,
        reason: '$width',
      );
      expect(
        find.descendant(of: glass, matching: find.text('Retry')),
        findsNothing,
        reason: '$width',
      );
      // the glass still covers the whole toast
      expect(t.getRect(glass), t.getRect(_toast()), reason: '$width');
      SheenToast.hide();
      await t.pump();
    }
  });
}
