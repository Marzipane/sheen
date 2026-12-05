import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _top = 47.0;

/// A phone with a 47-point safe area at the top; [show] runs on a tap.
Future<void> open(
  WidgetTester t,
  void Function(BuildContext c) show, {
  Brightness brightness = Brightness.light,
}) async {
  t.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1
    ..padding = const FakeViewPadding(top: _top);
  addTearDown(t.view.reset);
  await t.pumpWidget(
    host(
      Builder(
        builder: (c) => GestureDetector(onTap: () => show(c), child: const Text('show')),
      ),
      brightness: brightness,
    ),
  );
  await t.tap(find.text('show'));
  await t.pump();
  await t.pump(const Duration(milliseconds: 300));
}

Rect toast(WidgetTester t) => t.getRect(find.byKey(const ValueKey('sheen-toast')));

/// The ring drawn over the toast's glass, if any.
Finder ring() => find.descendant(
  of: find.byKey(const ValueKey('sheen-toast')),
  matching: find.byWidgetPredicate((w) => w is DecoratedBox && w.position == DecorationPosition.foreground),
);

void main() {
  tearDown(SheenToast.hide);

  testWidgets('by default the toast shows 8 below the safe area, over the page bar, with no ring', (t) async {
    await open(t, (c) => SheenToast.show(c, 'Saved'));
    expect(toast(t).top, _top + 8);
    expect(ring(), findsNothing);
    SheenToast.hide();
  });

  testWidgets('belowBar shows it 6 under the page bar', (t) async {
    await open(t, (c) => SheenToast.show(c, 'Saved', placement: SheenToastPlacement.belowBar));
    expect(SheenPage.barBottom, SheenPage.barTop + SheenSpace.hit);
    expect(toast(t).top, _top + SheenPage.barBottom + 6);
    SheenToast.hide();
  });

  testWidgets('belowBar clears a real page bar and its buttons', (t) async {
    t.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1
      ..padding = const FakeViewPadding(top: _top);
    addTearDown(t.view.reset);
    await t.pumpWidget(
      host(
        Builder(
          builder: (c) => SheenPage(
            barTitle: 'Start code',
            onBack: () {},
            trailing: SheenIconButton(
              icon: SheenIcons.chat,
              semanticLabel: 'Chat',
              onTap: () => SheenToast.show(c, 'Wrong code', placement: SheenToastPlacement.belowBar),
            ),
            children: const [Text('content')],
          ),
        ),
      ),
    );
    final button = t.getRect(find.byType(SheenIconButton).last);
    await t.tap(find.byType(SheenIconButton).last);
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    expect(toast(t).top - button.bottom, 6);
    SheenToast.hide();
  });

  testWidgets('ring: a 1.5-point ring of the tone at 60 % inside the edge, in light and dark', (t) async {
    for (final b in Brightness.values) {
      await open(
        t,
        (c) => SheenToast.show(c, 'Not sent', tone: SheenTone.danger, edge: SheenToastEdge.ring),
        brightness: b,
      );
      final colors = b == Brightness.light ? SheenColors.light() : SheenColors.dark();
      final shape = (t.widget<DecoratedBox>(ring()).decoration as ShapeDecoration).shape as OutlinedBorder;
      expect(shape, isA<StadiumBorder>(), reason: '$b');
      expect(shape.side.color, colors.danger.withValues(alpha: .6), reason: '$b');
      expect(shape.side.width, 1.5, reason: '$b');
      expect(shape.side.strokeAlign, BorderSide.strokeAlignInside, reason: '$b');
      SheenToast.hide();
    }
  });

  testWidgets('a ringed toast with its action under the message rings the card shape', (t) async {
    t.view
      ..physicalSize = const Size(320, 800)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      host(
        Builder(
          builder: (c) => GestureDetector(
            onTap: () => SheenToast.show(
              c,
              'The code you sent does not match the booking. Ask the client for the code again.',
              tone: SheenTone.danger,
              edge: SheenToastEdge.ring,
              actionLabel: 'Try a new code',
              onAction: () {},
            ),
            child: const Text('show'),
          ),
        ),
      ),
    );
    await t.tap(find.text('show'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    final shape = (t.widget<DecoratedBox>(ring()).decoration as ShapeDecoration).shape;
    expect(shape, isA<RoundedRectangleBorder>());
    SheenToast.hide();
  });
}
