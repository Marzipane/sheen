import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// A 390 × 844 phone in [brightness] and [direction]; [show] runs on a tap.
Future<void> _open(
  WidgetTester t,
  void Function(BuildContext c) show, {
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
}) async {
  t.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1
    ..padding = const FakeViewPadding(top: 47);
  addTearDown(t.view.reset);
  await t.pumpWidget(
    host(
      Builder(
        builder: (c) => GestureDetector(onTap: () => show(c), child: const Text('show')),
      ),
      brightness: brightness,
      direction: direction,
    ),
  );
  await t.tap(find.text('show'));
  await t.pump();
  await t.pump(const Duration(milliseconds: 300));
}

Finder _toast() => find.byKey(const ValueKey('sheen-toast'));

SheenGlass _glass(WidgetTester t) =>
    t.widget<SheenGlass>(find.descendant(of: _toast(), matching: find.byType(SheenGlass)));

void _failed(BuildContext c, {SheenToastGround? ground}) => ground == null
    ? SheenToast.show(c, 'Couldn\'t skip Tue 3 Nov', tone: SheenTone.danger, edge: SheenToastEdge.ring)
    : SheenToast.show(
        c,
        'Couldn\'t skip Tue 3 Nov',
        tone: SheenTone.danger,
        edge: SheenToastEdge.ring,
        width: SheenToastWidth.fill,
        ground: ground,
      );

void main() {
  tearDown(SheenToast.hide);

  testWidgets('glass, the default, draws the theme\'s regular glass', (t) async {
    await _open(t, _failed, brightness: Brightness.dark);
    expect(_glass(t).style, isNull);
    expect(_glass(t).variant, SheenGlassVariant.regular);
    SheenToast.hide();
  });

  testWidgets('sheet lies on the opaque sheet colour with no blur: near black in dark, white in light', (t) async {
    for (final brightness in Brightness.values) {
      for (final direction in TextDirection.values) {
        await _open(
          t,
          (c) => _failed(c, ground: SheenToastGround.sheet),
          brightness: brightness,
          direction: direction,
        );
        final colors = t.element(_toast()).sheen.colors;
        final style = _glass(t).style!;
        final why = '$brightness $direction';
        expect(colors.sheet, brightness == Brightness.dark ? const Color(0xFF10141B) : const Color(0xFFFFFFFF));
        expect(style.tint, colors.sheet, reason: why);
        expect(style.blur, 0, reason: why);
        expect(style.body.every((c) => c.a == 0), isTrue, reason: why);
        expect(style.innerTop.a, 0, reason: why);
        expect(style.rim.every((c) => c.a == 0), isTrue, reason: why);
        SheenToast.hide();
        await t.pump();
      }
    }
  });

  testWidgets('sheet casts the web toast\'s shadow: 10 down, 30 blur, black at 18 %', (t) async {
    await _open(t, (c) => _failed(c, ground: SheenToastGround.sheet), brightness: Brightness.dark);
    expect(_glass(t).style!.shadows, [SheenGlassStyle.cssShadow(0, 10, 30, const Color.fromRGBO(0, 0, 0, .18))]);
    SheenToast.hide();
  });

  testWidgets('sheet keeps the danger ring, the shape and the size of a glass toast', (t) async {
    await _open(t, (c) => _failed(c, ground: SheenToastGround.glass), brightness: Brightness.dark);
    final glassRect = t.getRect(_toast());
    final glassShape = _glass(t).shape;
    final ring = find.descendant(
      of: _toast(),
      matching: find.byWidgetPredicate(
        (w) => w is DecoratedBox && w.position == DecorationPosition.foreground && w.decoration is ShapeDecoration,
      ),
    );
    final glassRing = (t.widget<DecoratedBox>(ring).decoration as ShapeDecoration).shape;
    SheenToast.hide();
    await t.pump();
    await _open(t, (c) => _failed(c, ground: SheenToastGround.sheet), brightness: Brightness.dark);
    expect(t.getRect(_toast()), glassRect);
    expect(_glass(t).shape, glassShape);
    expect((t.widget<DecoratedBox>(ring).decoration as ShapeDecoration).shape, glassRing);
    SheenToast.hide();
  });
}
