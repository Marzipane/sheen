import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

TextStyle _styleOf(WidgetTester t, String text) => t.widget<Text>(find.text(text)).style!;

/// The ring of the field's box: the inset look's shape side, or the above look's container side.
BorderSide _ringOf(WidgetTester t) {
  final decorated = t
      .widgetList(find.descendant(of: find.byType(SheenTextField), matching: find.byType(DecoratedBox)))
      .cast<DecoratedBox>()
      .map((d) => d.decoration)
      .whereType<ShapeDecoration>()
      .firstWhere((d) => d.shape is RoundedRectangleBorder);
  return (decorated.shape as RoundedRectangleBorder).side;
}

void main() {
  group('SheenBarTitleSize', () {
    for (final dir in TextDirection.values) {
      for (final scale in [1.0, 3.1]) {
        testWidgets(
          'a bar title on one line: 17 by default, 15 semibold on a line of 1.2 with subhead ($dir, $scale)',
          (t) async {
            await t.pumpWidget(
              host(
                const SheenPage(title: 'Help with this visit', barTitle: 'Help', children: [SizedBox(height: 20)]),
                direction: dir,
                textScale: scale,
              ),
            );
            expect(_styleOf(t, 'Help').fontSize, 17);
            await t.pumpWidget(
              host(
                const SheenPage(
                  title: 'Help with this visit',
                  barTitle: 'Help',
                  barTitleSize: SheenBarTitleSize.subhead,
                  children: [SizedBox(height: 20)],
                ),
                direction: dir,
                textScale: scale,
              ),
            );
            final style = _styleOf(t, 'Help');
            expect(style.fontSize, 15);
            expect(style.fontWeight, FontWeight.w600);
            expect(style.height, 1.2);
            // a bar's text stays at the system size, as UIKit bars do under Dynamic Type
            expect(t.getSize(find.text('Help')).height, 15 * 1.2);
            expect(find.ancestor(of: find.text('Help'), matching: find.byType(SheenGlass)), findsOneWidget);
          },
        );
      }
    }

    testWidgets('subhead is the size of a title over a detail, so a bar keeps one size with or without one', (t) async {
      await t.pumpWidget(
        host(const SheenToolbarTitle('Help', detail: 'Step 2 of 3', size: SheenBarTitleSize.headline)),
      );
      final overDetail = _styleOf(t, 'Help');
      await t.pumpWidget(host(const SheenToolbarTitle('Help', size: SheenBarTitleSize.subhead)));
      final alone = _styleOf(t, 'Help');
      expect(alone.fontSize, overDetail.fontSize);
      expect(alone.fontWeight, overDetail.fontWeight);
      expect(alone.height, overDetail.height);
    });

    testWidgets('it fills the bar the same way, the title still a header', (t) async {
      final h = t.ensureSemantics();
      await t.pumpWidget(
        host(
          SheenPage(
            title: 'Help with this visit',
            barTitle: 'Help',
            barTitleSize: SheenBarTitleSize.subhead,
            barTitleFit: SheenBarTitleFit.fill,
            onBack: () {},
            children: const [SizedBox(height: 20)],
          ),
        ),
      );
      expect(_styleOf(t, 'Help').fontSize, 15);
      expect(t.getSemantics(find.bySemanticsLabel('Help')).flagsCollection.isHeader, isTrue);
      h.dispose();
    });

    testWidgets('an empty title in a skeleton is a block at the 15-point line\'s height', (t) async {
      await t.pumpWidget(
        host(
          const SheenSkeletonScope(
            label: 'Loading',
            child: SheenToolbarTitle('', size: SheenBarTitleSize.subhead),
          ),
        ),
      );
      final block = find.byKey(const ValueKey('sheen-skeleton-block'));
      expect(block, findsOneWidget);
      expect(t.getSize(block).height, 15 * 1.2);
    });
  });

  group('SheenErrorLine', () {
    for (final look in SheenFieldLook.values) {
      for (final dir in TextDirection.values) {
        testWidgets('none: an error turns the ring red with no message under the field ($look, $dir)', (t) async {
          await t.pumpWidget(
            host(
              SizedBox(
                width: 340,
                child: SheenTextField(label: 'Promo code', look: look, error: 'Invalid code'),
              ),
              direction: dir,
            ),
          );
          final withLine = t.getSize(find.byType(SheenTextField));
          final ringWithLine = _ringOf(t);
          expect(find.text('Invalid code'), findsOneWidget);
          await t.pumpWidget(
            host(
              SizedBox(
                width: 340,
                child: SheenTextField(
                  label: 'Promo code',
                  look: look,
                  error: 'Invalid code',
                  errorLine: SheenErrorLine.none,
                ),
              ),
              direction: dir,
            ),
          );
          expect(find.text('Invalid code'), findsNothing);
          expect(_ringOf(t), ringWithLine, reason: 'the same red ring');
          expect(_ringOf(t).width, greaterThan(1));
          await t.pumpWidget(
            host(
              SizedBox(
                width: 340,
                child: SheenTextField(label: 'Promo code', look: look, errorLine: SheenErrorLine.none),
              ),
              direction: dir,
            ),
          );
          final plain = t.getSize(find.byType(SheenTextField));
          expect(_ringOf(t), isNot(ringWithLine), reason: 'no error, no red ring');
          // the field keeps the size it has without an error; the message took room under it
          await t.pumpWidget(
            host(
              SizedBox(
                width: 340,
                child: SheenTextField(
                  label: 'Promo code',
                  look: look,
                  error: 'Invalid code',
                  errorLine: SheenErrorLine.none,
                ),
              ),
              direction: dir,
            ),
          );
          expect(t.getSize(find.byType(SheenTextField)), plain);
          expect(withLine.height, greaterThan(plain.height));
        });
      }
    }

    testWidgets('none at the largest text size: the ring, no message, nothing overflows', (t) async {
      await t.pumpWidget(
        host(
          const SizedBox(
            width: 340,
            child: SheenTextField(
              label: 'Promo code',
              look: SheenFieldLook.inset,
              error: 'Invalid code',
              errorLine: SheenErrorLine.none,
            ),
          ),
          textScale: 3.1,
        ),
      );
      expect(t.takeException(), isNull);
      expect(find.text('Invalid code'), findsNothing);
      expect(_ringOf(t).color, SheenColors.light().danger);
    });

    testWidgets('the default keeps the message under the field', (t) async {
      await t.pumpWidget(
        host(
          const SizedBox(
            width: 340,
            child: SheenTextField(label: 'Promo code', error: 'Invalid code'),
          ),
        ),
      );
      expect(t.widget<SheenTextField>(find.byType(SheenTextField)).errorLine, SheenErrorLine.under);
      expect(find.text('Invalid code'), findsOneWidget);
    });

    testWidgets('a password field hands it on', (t) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await t.pumpWidget(
        host(
          SizedBox(
            width: 340,
            child: SheenPasswordField(
              label: 'Password',
              controller: controller,
              error: 'Too short',
              errorLine: SheenErrorLine.none,
            ),
          ),
        ),
      );
      expect(find.text('Too short'), findsNothing);
      expect(t.widget<SheenTextField>(find.byType(SheenTextField)).errorLine, SheenErrorLine.none);
    });
  });
}
