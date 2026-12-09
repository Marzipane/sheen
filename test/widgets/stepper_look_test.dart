import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _block = ValueKey('sheen-skeleton-block');

Widget _stepper({
  int value = 3,
  int min = 2,
  int max = 8,
  ValueChanged<int>? onChanged,
  SheenStepperLook? look,
  TextDirection direction = TextDirection.ltr,
  double textScale = 1,
  bool scoped = false,
}) {
  final stepper = look == null
      ? SheenStepper(
          value: value,
          min: min,
          max: max,
          onChanged: onChanged ?? (_) {},
          decreaseLabel: 'Fewer',
          increaseLabel: 'More',
        )
      : SheenStepper(
          value: value,
          min: min,
          max: max,
          look: look,
          onChanged: onChanged ?? (_) {},
          decreaseLabel: 'Fewer',
          increaseLabel: 'More',
        );
  return host(
    scoped ? SheenSkeletonScope(label: 'Loading', child: stepper) : stepper,
    direction: direction,
    textScale: textScale,
  );
}

/// The minus and the plus circle, as drawn.
Finder _circle(String icon) => find
    .ancestor(
      of: find.byWidgetPredicate((w) => w is SheenIcon && w.name == icon),
      matching: find.byWidgetPredicate((w) => w is SizedBox && w.width == 36 && w.height == 36),
    )
    .first;

Finder get _value => find.text('3');

void main() {
  group('SheenStepper.look', () {
    testWidgets('glass, the default, keeps the glass circles 6 from a semibold value', (t) async {
      expect(
        SheenStepper(value: 1, onChanged: (_) {}, decreaseLabel: 'Fewer', increaseLabel: 'More').look,
        SheenStepperLook.glass,
      );
      await t.pumpWidget(_stepper());
      expect(find.byType(SheenGlass), findsNWidgets(2));
      // 6 from the circle's 44-point hit area, which reaches 4 past it
      expect(t.getRect(_value).left - t.getRect(_circle(SheenIcons.minus)).right, 4 + 6);
      expect(t.widget<Text>(_value).style!.fontWeight, FontWeight.w600);
    });

    testWidgets('tonal: flat 36-point circles on the tonal fill, 14 from a bold value two figures wide', (t) async {
      await t.pumpWidget(_stepper(look: SheenStepperLook.tonal));
      final c = SheenColors.light();
      expect(find.byType(SheenGlass), findsNothing);
      for (final icon in [SheenIcons.minus, SheenIcons.plus]) {
        expect(t.getSize(_circle(icon)), const Size(36, 36));
        final fill = t.widget<DecoratedBox>(
          find.ancestor(of: _circle(icon), matching: find.byType(DecoratedBox)).first,
        );
        final decoration = fill.decoration as ShapeDecoration;
        expect(decoration.shape, const CircleBorder());
        expect(decoration.color, c.fillTonalOnMuted);
      }
      final value = t.widget<Text>(_value).style!;
      expect(value.fontWeight, SheenWeight.bold);
      expect(value.fontFeatures, contains(const FontFeature.tabularFigures()));
      // the value's box is two figures wide (the test font sets a figure 17 wide), the circles 14 from it
      final minus = t.getRect(_circle(SheenIcons.minus)), plus = t.getRect(_circle(SheenIcons.plus));
      expect(plus.left - minus.right, 14 + 2 * 17 + 14);
      expect(t.getRect(_value).center.dx, moreOrLessEquals((minus.right + plus.left) / 2, epsilon: .01));
    });

    testWidgets('tonal: a value of three figures widens the box; the buttons keep 14 from it', (t) async {
      await t.pumpWidget(_stepper(look: SheenStepperLook.tonal, value: 120, max: 200));
      final minus = t.getRect(_circle(SheenIcons.minus)), plus = t.getRect(_circle(SheenIcons.plus));
      expect(plus.left - minus.right, 14 + 3 * 17 + 14);
    });

    testWidgets('tonal: a side that can\'t step shows at 35 % and takes no tap; the other steps', (t) async {
      final values = <int>[];
      await t.pumpWidget(_stepper(look: SheenStepperLook.tonal, value: 2, onChanged: values.add));
      double opacityOf(String icon) =>
          t.widget<Opacity>(find.ancestor(of: _circle(icon), matching: find.byType(Opacity)).last).opacity;
      expect(opacityOf(SheenIcons.minus), .35);
      expect(opacityOf(SheenIcons.plus), 1);
      await t.tap(_circle(SheenIcons.minus), warnIfMissed: false);
      await t.tap(_circle(SheenIcons.plus));
      expect(values, [3]);
    });

    for (final direction in TextDirection.values) {
      testWidgets('tonal at the largest text: one row, nothing overflows (${direction.name})', (t) async {
        await t.pumpWidget(_stepper(look: SheenStepperLook.tonal, direction: direction, textScale: 3.1));
        expect(t.takeException(), isNull);
        final minus = t.getRect(_circle(SheenIcons.minus)), plus = t.getRect(_circle(SheenIcons.plus));
        expect(minus.center.dy, plus.center.dy);
        expect(minus.left < plus.left, direction == TextDirection.ltr);
      });
    }
  });

  group('SheenStepper inside a SheenSkeletonScope', () {
    for (final look in SheenStepperLook.values) {
      testWidgets('${look.name}: each circle is a round block and the value a block of its size, with no taps', (
        t,
      ) async {
        final values = <int>[];
        await t.pumpWidget(_stepper(look: look, scoped: true, value: 2, onChanged: values.add));
        final blocks = find.descendant(of: find.byType(SheenStepper), matching: find.byKey(_block));
        expect(blocks, findsNWidgets(3));
        for (final icon in [SheenIcons.minus, SheenIcons.plus]) {
          final block = find.ancestor(of: _circle(icon), matching: find.byKey(_block));
          final decoration =
              t.widget<DecoratedBox>(find.descendant(of: block, matching: find.byType(DecoratedBox)).first).decoration
                  as ShapeDecoration;
          expect(decoration.shape, const CircleBorder());
          expect(decoration.color, SheenColors.light().track);
          expect(t.getSize(block), const Size(36, 36));
          // the side that can't step isn't dimmed while it loads
          expect(t.widget<Opacity>(find.ancestor(of: block, matching: find.byType(Opacity)).last).opacity, 1);
        }
        final value = find.ancestor(of: find.text('2'), matching: find.byKey(_block));
        expect(value, findsOneWidget);
        await t.tap(_circle(SheenIcons.plus), warnIfMissed: false);
        expect(values, isEmpty);
      });
    }

    testWidgets('outside a scope there are no blocks', (t) async {
      await t.pumpWidget(_stepper(look: SheenStepperLook.tonal));
      expect(find.byKey(_block), findsNothing);
    });
  });
}
