import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

Finder get _glyph => find.descendant(
  of: find.byType(SheenPrimaryButton),
  matching: find.byWidgetPredicate((w) => w is SheenIcon && w.name == SheenIcons.mic),
);

void main() {
  for (final direction in TextDirection.values) {
    final rtl = direction == TextDirection.rtl;
    for (final value in [null, '€ 1,240']) {
      for (final scale in [1.0, 3.1]) {
        final form = value == null ? 'alone' : 'beside a figure';
        testWidgets('SheenActionBar.actionIcon: the glyph sits before the label, $form (${direction.name}, '
            'text ×$scale)', (t) async {
          var taps = 0;
          await t.pumpWidget(
            host(
              SizedBox(
                width: 360,
                child: SheenActionBar(
                  value: value,
                  actionIcon: SheenIcons.mic,
                  actionLabel: 'Message',
                  onAction: () => taps++,
                  variant: SheenPrimaryVariant.glass,
                ),
              ),
              direction: direction,
              textScale: scale,
            ),
          );
          expect(_glyph, findsOneWidget);
          final glyph = t.getRect(_glyph), label = t.getRect(find.text('Message'));
          // before the label, 8 apart, on its line
          expect(rtl ? glyph.left - label.right : label.left - glyph.right, SheenSpace.s);
          expect(glyph.center.dy, closeTo(label.center.dy, 1));
          // the bar keeps its text at the system size, and the glyph with it
          expect(glyph.width, t.widget<SheenIcon>(_glyph).size);
          await t.tap(find.text('Message'));
          expect(taps, 1);
          expect(t.takeException(), isNull);
        });
      }
    }
  }

  testWidgets('SheenActionBar.actionIcon: the satin action takes it too', (t) async {
    await t.pumpWidget(
      host(
        SizedBox(
          width: 360,
          child: SheenActionBar(
            actionIcon: SheenIcons.mic,
            actionLabel: 'Message',
            onAction: () {},
            variant: SheenPrimaryVariant.satin,
          ),
        ),
      ),
    );
    expect(_glyph, findsOneWidget);
  });

  testWidgets('SheenActionBar: without actionIcon the button draws no glyph, as before', (t) async {
    await t.pumpWidget(
      host(
        SizedBox(
          width: 360,
          child: SheenActionBar(actionLabel: 'Message', onAction: () {}),
        ),
      ),
    );
    expect(find.descendant(of: find.byType(SheenPrimaryButton), matching: find.byType(SheenIcon)), findsNothing);
  });

  testWidgets('SheenActionBar.actionIcon: while loading the spinner takes the glyph place', (t) async {
    await t.pumpWidget(
      host(
        SizedBox(
          width: 360,
          child: SheenActionBar(actionIcon: SheenIcons.mic, actionLabel: 'Message', onAction: () {}, loading: true),
        ),
      ),
    );
    expect(_glyph, findsNothing);
    expect(find.descendant(of: find.byType(SheenPrimaryButton), matching: find.byType(SheenSpinner)), findsOneWidget);
  });
}
