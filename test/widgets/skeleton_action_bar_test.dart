import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _block = ValueKey('sheen-skeleton-block');

Widget _bar({
  bool scoped = true,
  String? value = '€ 1,240',
  String? caption = 'Total for 3 nights',
  SheenLabelLines labelLines = SheenLabelLines.one,
  VoidCallback? onAction,
  TextDirection direction = TextDirection.ltr,
}) {
  final bar = SizedBox(
    width: 360,
    child: SheenActionBar(
      value: value,
      caption: caption,
      actionLabel: 'Continue',
      onAction: onAction ?? () {},
      labelLines: labelLines,
    ),
  );
  return host(
    scoped ? SheenSkeletonScope(label: 'Loading', child: bar) : bar,
    direction: direction,
  );
}

Finder get _blocks => find.descendant(of: find.byType(SheenActionBar), matching: find.byKey(_block));

void main() {
  group('SheenActionBar inside a SheenSkeletonScope', () {
    for (final lines in SheenLabelLines.values) {
      for (final direction in TextDirection.values) {
        testWidgets('the figure and the caption are blocks of their size; the action stays (${lines.name}, '
            '${direction.name})', (t) async {
          var taps = 0;
          await t.pumpWidget(_bar(labelLines: lines, direction: direction, onAction: () => taps++));
          expect(_blocks, findsNWidgets(2));
          final figure = find.ancestor(of: find.byType(SheenRollingDigits), matching: find.byKey(_block));
          final caption = find.ancestor(of: find.text('Total for 3 nights'), matching: find.byKey(_block));
          expect(figure, findsOneWidget);
          expect(caption, findsOneWidget);
          expect(t.getRect(caption), t.getRect(find.text('Total for 3 nights')));
          final decoration =
              t.widget<DecoratedBox>(find.descendant(of: caption, matching: find.byType(DecoratedBox)).first).decoration
                  as ShapeDecoration;
          expect(decoration.shape, RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)));
          // the action is drawn and takes its tap
          final button = find.byType(SheenPrimaryButton);
          expect(find.ancestor(of: button, matching: find.byKey(_block)), findsNothing);
          expect(find.descendant(of: button, matching: find.byKey(_block)), findsNothing);
          await t.tap(button);
          expect(taps, 1);
          // the blocks sit at the bar's start, the action at its end
          final ltr = direction == TextDirection.ltr;
          expect(t.getRect(figure).center.dx < t.getRect(button).center.dx, ltr);
        });
      }
    }

    testWidgets('a bar with its action alone keeps the action', (t) async {
      await t.pumpWidget(_bar(value: null, caption: null));
      expect(_blocks, findsNothing);
      expect(find.text('Continue'), findsOneWidget);
    });

    testWidgets('outside a scope the bar draws as before, with no blocks', (t) async {
      await t.pumpWidget(_bar(scoped: false));
      expect(_blocks, findsNothing);
      expect(find.text('Total for 3 nights'), findsOneWidget);
    });
  });
}
