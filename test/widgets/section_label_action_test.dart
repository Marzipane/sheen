import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

Widget label({String? actionLabel, VoidCallback? onAction, double top = 20}) => SizedBox(
  width: 339,
  child: SheenSectionLabel('Later', top: top, actionLabel: actionLabel, onAction: onAction),
);

void main() {
  testWidgets('the link ends the line in footnote size, regular weight and the accent text colour', (t) async {
    for (final b in Brightness.values) {
      await t.pumpWidget(
        host(
          label(actionLabel: 'See all 18', onAction: () {}),
          brightness: b,
        ),
      );
      final style = t.widget<Text>(find.text('See all 18')).style!;
      final colors = b == Brightness.light ? SheenColors.light() : SheenColors.dark();
      expect(style.fontSize, 13, reason: '$b');
      expect(style.fontWeight, SheenWeight.regular, reason: '$b');
      expect(style.color, colors.accentText, reason: '$b');
      expect(find.text('LATER'), findsOneWidget);
    }
  });

  testWidgets('label and link share a baseline; the link sits at the end, mirrored right to left', (t) async {
    for (final dir in TextDirection.values) {
      await t.pumpWidget(
        host(
          label(actionLabel: 'See all 18', onAction: () {}),
          direction: dir,
        ),
      );
      final row = t.getRect(find.byType(SheenSectionLabel));
      final text = t.getRect(find.text('LATER'));
      final link = t.getRect(find.text('See all 18'));
      expect(link.bottom, moreOrLessEquals(text.bottom, epsilon: 1), reason: '$dir');
      if (dir == TextDirection.ltr) {
        expect((text.left - row.left, row.right - link.right), (4, 0));
      } else {
        expect((row.right - text.right, link.left - row.left), (4, 0));
      }
    }
  });

  testWidgets('with the default top the link keeps a 44-point tap area and the line does not move', (t) async {
    await t.pumpWidget(host(label()));
    final plain = (t.getRect(find.byType(SheenSectionLabel)), t.getRect(find.text('LATER')));
    await t.pumpWidget(host(label(actionLabel: 'See all 18', onAction: () {})));
    expect(t.getRect(find.byType(SheenSectionLabel)).height, plain.$1.height);
    expect(t.getRect(find.text('LATER')).top, plain.$2.top);
    final area = t.getRect(find.byType(SheenPressable));
    expect(area.height, greaterThanOrEqualTo(SheenSpace.hit));
    expect(area.width, greaterThanOrEqualTo(SheenSpace.hit));
  });

  testWidgets('a tap on the link calls onAction; the label stays a header and the link a button', (t) async {
    final handle = t.ensureSemantics();
    var taps = 0;
    await t.pumpWidget(host(label(actionLabel: 'See all 18', onAction: () => taps++)));
    await t.tap(find.text('See all 18'));
    expect(taps, 1);
    expect(t.getSemantics(find.text('LATER')).flagsCollection.isHeader, isTrue);
    expect(t.getSemantics(find.byType(SheenPressable)).label, 'See all 18');
    expect(t.getSemantics(find.byType(SheenPressable)).flagsCollection.isButton, isTrue);
    handle.dispose();
  });

  testWidgets('with a small top the label stays whole and the tap area still reaches 44', (t) async {
    await t.pumpWidget(host(label(actionLabel: 'See all 18', onAction: () {}, top: 0)));
    expect(t.takeException(), isNull);
    expect(t.getRect(find.byType(SheenPressable)).height, greaterThanOrEqualTo(SheenSpace.hit));
  });

  testWidgets('without onAction the link is disabled and dimmed', (t) async {
    await t.pumpWidget(host(label(actionLabel: 'See all 18')));
    final dim = t.widget<Opacity>(find.ancestor(of: find.byType(SheenPressable), matching: find.byType(Opacity)).first);
    expect(dim.opacity, SheenOpacity.disabled);
  });
}
