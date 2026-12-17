import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _content = SizedBox(key: ValueKey('content'), width: 200, height: 60);

/// The decoration the card paints over its content, or null.
BoxDecoration? _over(WidgetTester t) =>
    t
            .widget<Container>(find.descendant(of: find.byType(SheenCard), matching: find.byType(Container)).first)
            .foregroundDecoration
        as BoxDecoration?;

void main() {
  test('a message card and a toast across the page share the 18-point corners', () {
    expect(SheenRadius.message, 18);
  });

  testWidgets('with no ring, the default, the card paints nothing over its content', (t) async {
    await t.pumpWidget(host(const SheenCard(child: _content)));
    expect(_over(t), isNull);
  });

  testWidgets('a danger ring is 2 points of the danger colour inside the edge, round the card\'s corners', (t) async {
    for (final brightness in Brightness.values) {
      for (final direction in TextDirection.values) {
        await t.pumpWidget(
          host(
            const SheenCard(ring: SheenTone.danger, radius: SheenRadius.message, child: _content),
            brightness: brightness,
            direction: direction,
          ),
        );
        final colors = t.element(find.byType(SheenCard)).sheen.colors;
        final why = '$brightness $direction';
        final over = _over(t)!;
        expect(over.borderRadius, BorderRadius.circular(18), reason: why);
        final side = (over.border! as Border).top;
        expect(side.color, colors.danger, reason: why);
        expect(side.width, 2, reason: why);
        expect(side.strokeAlign, BorderSide.strokeAlignInside, reason: why);
        expect(over.border!.isUniform, isTrue, reason: why);
      }
    }
  });

  testWidgets('the ring takes no room: the content and the card keep their places and sizes', (t) async {
    const padding = EdgeInsets.symmetric(vertical: SheenSpace.xxxl, horizontal: SheenSpace.l);
    await t.pumpWidget(host(const SheenCard(padding: padding, child: _content)));
    final card = t.getRect(find.byType(SheenCard));
    final content = t.getRect(find.byKey(const ValueKey('content')));
    await t.pumpWidget(host(const SheenCard(padding: padding, ring: SheenTone.danger, child: _content)));
    expect(t.getRect(find.byType(SheenCard)), card);
    expect(t.getRect(find.byKey(const ValueKey('content'))), content);
  });

  testWidgets('the ring takes the tone\'s colour, and shows in a sheet too', (t) async {
    await t.pumpWidget(
      host(
        const SheenNested(
          child: SheenCard(ring: SheenTone.warning, child: _content),
        ),
      ),
    );
    final colors = t.element(find.byType(SheenCard)).sheen.colors;
    expect((_over(t)!.border! as Border).top.color, colors.warning);
  });

  testWidgets('at the largest text size a ringed card around text lays out cleanly', (t) async {
    await t.pumpWidget(
      host(
        const SizedBox(
          width: 320,
          child: SheenCard(
            ring: SheenTone.danger,
            padding: SheenCardInset.regular,
            child: Text("Couldn't load your history. Your filters are kept."),
          ),
        ),
        textScale: largestTextScale,
      ),
    );
    expect(t.takeException(), isNull);
    expect(_over(t), isNotNull);
  });
}
