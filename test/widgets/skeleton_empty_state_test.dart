import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _block = ValueKey('sheen-skeleton-block');

/// The 7-point corners of a block that keeps no shape of its own.
final _corners = RoundedRectangleBorder(borderRadius: BorderRadius.circular(7));

const _message = 'Try fewer filters, or clear them to see every order again.';

Widget _state({
  SheenStateGlyph glyph = SheenStateGlyph.disc,
  SheenTone? tone,
  bool compact = false,
  Widget? action,
  double textScale = 1,
  bool scoped = true,
}) {
  final state = SizedBox(
    width: 358,
    child: SheenEmptyState(
      icon: SheenIcons.search,
      title: 'No results',
      message: _message,
      glyph: glyph,
      tone: tone,
      compact: compact,
      action: action,
    ),
  );
  return host(
    scoped ? SheenSkeletonScope(label: 'Loading', child: state) : state,
    textScale: textScale,
  );
}

/// The blocks of the state that draw: those not hidden inside another block.
List<Element> _drawn(WidgetTester t) => [
  for (final e in find.descendant(of: find.byType(SheenEmptyState), matching: find.byKey(_block)).evaluate())
    if (find
        .ancestor(of: find.byElementPredicate((x) => x == e), matching: find.byType(Visibility))
        .evaluate()
        .every((v) => (v.widget as Visibility).visible))
      e,
];

ShapeDecoration _decorationOf(WidgetTester t, Element block) =>
    t
            .widget<DecoratedBox>(
              find
                  .descendant(of: find.byElementPredicate((x) => x == block), matching: find.byType(DecoratedBox))
                  .first,
            )
            .decoration
        as ShapeDecoration;

Rect _rectOf(WidgetTester t, Element block) => t.getRect(find.byElementPredicate((x) => x == block));

void main() {
  for (final (name, glyph, tone, compact, side) in [
    ('glass circle', SheenStateGlyph.disc, null, false, 72.0),
    ('toned circle', SheenStateGlyph.disc, SheenTone.danger, false, 72.0),
    ('compact circle', SheenStateGlyph.disc, null, true, 52.0),
    ('bare glyph', SheenStateGlyph.bare, null, false, 28.0),
  ]) {
    testWidgets('$name: a round block of its size, the title, message and action blocks of their own size', (t) async {
      Widget action() => SheenPrimaryButton(label: 'Clear filters', expand: true, onPressed: () {});
      await t.pumpWidget(_state(glyph: glyph, tone: tone, compact: compact, action: action(), scoped: false));
      expect(find.byKey(_block), findsNothing, reason: 'outside a scope nothing changes');
      final whole = t.getRect(find.byType(SheenEmptyState));
      final title = t.getRect(find.text('No results'));
      final message = t.getRect(find.text(_message));
      final button = t.getRect(find.byType(SheenPrimaryButton));
      await t.pumpWidget(_state(glyph: glyph, tone: tone, compact: compact, action: action()));
      expect(t.getRect(find.byType(SheenEmptyState)), whole, reason: 'the state keeps its size');
      final drawn = _drawn(t);
      expect(drawn, hasLength(4));
      final [circle, titleBlock, messageBlock, actionBlock] = drawn;
      expect(_rectOf(t, circle).size, Size.square(side));
      expect(_rectOf(t, circle).center.dx, moreOrLessEquals(whole.center.dx, epsilon: .01));
      expect(_decorationOf(t, circle).shape, const CircleBorder());
      expect(_rectOf(t, titleBlock), title);
      expect(_rectOf(t, messageBlock), message);
      expect(_rectOf(t, actionBlock), button);
      for (final b in [titleBlock, messageBlock, actionBlock]) {
        expect(_decorationOf(t, b).shape, _corners);
      }
      for (final b in drawn) {
        expect(_decorationOf(t, b).color, SheenColors.light().track);
      }
    });
  }

  testWidgets('an action of your own is a block of its slot, 280 wide at most', (t) async {
    await t.pumpWidget(
      _state(
        action: const SizedBox(height: SheenSpace.hit, child: Text('See all')),
      ),
    );
    final block = _drawn(t).last;
    expect(_rectOf(t, block).size, const Size(280, SheenSpace.hit));
    expect(
      t.widget<Visibility>(find.ancestor(of: find.text('See all'), matching: find.byType(Visibility)).first).visible,
      isFalse,
    );
  });

  testWidgets('at twice the text size the message wraps, and its block covers all its lines', (t) async {
    await t.pumpWidget(_state(textScale: 2, scoped: false));
    final message = t.getRect(find.text(_message));
    await t.pumpWidget(_state(textScale: 2));
    final block = _drawn(t)[2];
    expect(_rectOf(t, block), message);
    expect(message.height, greaterThan(3 * 15 * 2), reason: 'the message runs over several lines');
  });

  testWidgets('a skeleton state says nothing and its action takes no taps', (t) async {
    final h = t.ensureSemantics();
    var taps = 0;
    await t.pumpWidget(
      _state(
        action: SheenPrimaryButton(label: 'Clear filters', expand: true, onPressed: () => taps++),
      ),
    );
    await t.tap(find.byType(SheenPrimaryButton), warnIfMissed: false);
    expect(taps, 0);
    for (final s in ['No results', _message, 'Clear filters']) {
      expect(find.semantics.byPredicate((n) => n.label.contains(s)), findsNothing, reason: s);
    }
    expect(find.semantics.byLabel('Loading'), findsOneWidget);
    h.dispose();
  });
}
