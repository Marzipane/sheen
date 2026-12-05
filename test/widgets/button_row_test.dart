import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

Widget primary(String label, [VoidCallback? onPressed]) => SheenPrimaryButton(
  label: label,
  expand: true,
  height: SheenControlSize.button,
  variant: SheenPrimaryVariant.satin,
  onPressed: onPressed ?? () {},
);

Widget secondary(String label) => SheenSecondaryButton(label: label, expand: true, onPressed: () {});

Widget buttonRow(double width, List<Widget> children) => SizedBox(
  width: width,
  child: SheenButtonRow(children: children),
);

/// The width [w]'s button asks for: its label and padding.
double natural(WidgetTester t, Type w) =>
    t.renderObject<RenderBox>(find.byType(w)).getMaxIntrinsicWidth(double.infinity);

void main() {
  testWidgets('one button spans the row, at the height of the others', (t) async {
    await t.pumpWidget(host(buttonRow(307, [primary('Track')])));
    final button = t.getRect(find.byType(SheenPrimaryButton));
    expect(button.width, 307);
    expect(button.height, SheenControlSize.button);
    expect(t.getSize(find.byType(SheenButtonRow)), const Size(307, SheenControlSize.button));
  });

  testWidgets('two buttons share the row by their labels: each its own width plus half of what is left', (t) async {
    await t.pumpWidget(host(buttonRow(400, [primary('Track'), secondary('Your team (6)')])));
    final a = t.getRect(find.byType(SheenPrimaryButton));
    final b = t.getRect(find.byType(SheenSecondaryButton));
    final na = natural(t, SheenPrimaryButton), nb = natural(t, SheenSecondaryButton);
    expect(na + nb + SheenSpace.s, lessThan(400), reason: 'the labels fit side by side');
    expect(a.width - na, moreOrLessEquals(b.width - nb));
    expect(a.width + SheenSpace.s + b.width, moreOrLessEquals(400));
    expect(b.left - a.right, moreOrLessEquals(SheenSpace.s));
    expect((a.top, b.top, a.height, b.height), (0, 0, SheenControlSize.button, SheenControlSize.button));
  });

  testWidgets('right to left the first button sits on the right', (t) async {
    await t.pumpWidget(
      host(buttonRow(400, [primary('Track'), secondary('Your team (6)')]), direction: TextDirection.rtl),
    );
    final a = t.getRect(find.byType(SheenPrimaryButton));
    final b = t.getRect(find.byType(SheenSecondaryButton));
    final row = t.getRect(find.byType(SheenButtonRow));
    expect(a.right, row.right);
    expect(b.left, row.left);
    expect(a.left - b.right, moreOrLessEquals(SheenSpace.s));
  });

  testWidgets('a button that does not fit moves to a line of its own, 8 below, and spans it', (t) async {
    await t.pumpWidget(host(buttonRow(200, [primary('Track'), secondary('Your team (6)')])));
    final a = t.getRect(find.byType(SheenPrimaryButton));
    final b = t.getRect(find.byType(SheenSecondaryButton));
    expect((a.width, b.width), (200, 200));
    expect(b.top - a.bottom, SheenSpace.s);
    expect(t.getSize(find.byType(SheenButtonRow)).height, a.height + SheenSpace.s + b.height);
  });

  testWidgets('a line takes the height of its tallest button, and every button of it stretches to it', (t) async {
    await t.pumpWidget(
      host(
        buttonRow(400, [
          const SheenPrimaryButton(label: 'Track', expand: true, height: 60, onPressed: null),
          secondary('Team'),
        ]),
      ),
    );
    expect(t.getSize(find.byType(SheenSecondaryButton)).height, 60);
  });

  testWidgets('taps reach each button', (t) async {
    var tracked = 0;
    await t.pumpWidget(host(buttonRow(400, [primary('Track', () => tracked++), secondary('Team')])));
    await t.tap(find.text('Track'));
    expect(tracked, 1);
  });

  testWidgets('intrinsic sizes and a dry layout agree with the layout', (t) async {
    await t.pumpWidget(host(buttonRow(200, [primary('Track'), secondary('Your team (6)')])));
    final box = t.renderObject<RenderBox>(find.byType(SheenButtonRow));
    final na = natural(t, SheenPrimaryButton), nb = natural(t, SheenSecondaryButton);
    expect(box.getMaxIntrinsicWidth(double.infinity), moreOrLessEquals(na + SheenSpace.s + nb));
    expect(box.getMinIntrinsicHeight(200), box.size.height);
    expect(box.getDryLayout(const BoxConstraints(maxWidth: 200)), box.size);
    expect(box.getDryLayout(const BoxConstraints(maxWidth: 400)).height, SheenControlSize.button);
  });

  testWidgets('in an unbounded width the buttons keep one line at their own widths', (t) async {
    await t.pumpWidget(
      host(
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SheenButtonRow(children: [primary('Track'), secondary('Team')]),
        ),
      ),
    );
    final na = natural(t, SheenPrimaryButton), nb = natural(t, SheenSecondaryButton);
    expect(t.getSize(find.byType(SheenButtonRow)).width, moreOrLessEquals(na + SheenSpace.s + nb));
    expect(t.takeException(), isNull);
  });
}
