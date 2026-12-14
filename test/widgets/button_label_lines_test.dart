import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

// the test font sets every glyph as a square of its size, so these labels need more than one line of a 300 button;
// it also sets each line in whole points, so a two-line label sits within a point of 2 × size × 1.2
const _long = 'Remind me about this tomorrow';
const _longer = 'Remind me about this booking again tomorrow morning';

Widget secondary(String label, {SheenLabelLines? lines}) =>
    SheenSecondaryButton(label: label, expand: true, labelLines: lines, onPressed: () {});

Widget primary(String label, {SheenLabelLines? lines}) => SheenPrimaryButton(
  label: label,
  expand: true,
  height: SheenControlSize.button,
  labelLines: lines,
  onPressed: () {},
);

Widget sized(Widget child, {double width = 300}) => SizedBox(width: width, child: child);

RenderParagraph paragraph(WidgetTester t, String label) => t.renderObject<RenderParagraph>(find.text(label));

void main() {
  testWidgets('by default a label keeps one line and ends in an ellipsis; the button keeps its height', (t) async {
    await t.pumpWidget(host(sized(Column(children: [secondary(_long), primary(_long)]))));
    for (final type in [SheenSecondaryButton, SheenPrimaryButton]) {
      final label = find.descendant(of: find.byType(type), matching: find.text(_long));
      final text = t.widget<Text>(label);
      expect((text.maxLines, text.overflow), (1, TextOverflow.ellipsis), reason: '$type');
      expect(t.renderObject<RenderParagraph>(label).didExceedMaxLines, isTrue, reason: '$type');
      expect(t.getSize(find.byType(type)).height, SheenControlSize.button, reason: '$type');
    }
  });

  testWidgets('two lines: the secondary label wraps, centred at a 1.2 line height, and the button grows with it', (
    t,
  ) async {
    await t.pumpWidget(host(sized(secondary(_long, lines: SheenLabelLines.two))));
    final text = t.widget<Text>(find.text(_long));
    expect((text.maxLines, text.textAlign, text.style!.height), (2, TextAlign.center, 1.2));
    expect(paragraph(t, _long).didExceedMaxLines, isFalse);
    final label = t.getRect(find.text(_long));
    final button = t.getRect(find.byType(SheenSecondaryButton));
    // two 16-point lines at 1.2, and 10 above and below them
    expect(label.height, closeTo(2 * 16 * 1.2, 1));
    expect(button.height, closeTo(2 * 16 * 1.2 + 2 * 10, 1));
    expect(button.height, label.height + 2 * 10);
    expect(label.top - button.top, moreOrLessEquals(10));
    expect(label.center.dx, moreOrLessEquals(button.center.dx));
  });

  testWidgets('two lines: the primary label wraps the same way at its own size', (t) async {
    await t.pumpWidget(host(sized(primary(_long, lines: SheenLabelLines.two))));
    final text = t.widget<Text>(find.text(_long));
    expect((text.maxLines, text.textAlign, text.style!.height), (2, TextAlign.center, 1.2));
    expect(paragraph(t, _long).didExceedMaxLines, isFalse);
    // the glass primary's 17-point label
    expect(t.getSize(find.byType(SheenPrimaryButton)).height, closeTo(2 * 17 * 1.2 + 2 * 10, 1));
  });

  testWidgets('two lines: a short label keeps the 48-point button', (t) async {
    await t.pumpWidget(
      host(
        sized(
          Column(
            children: [
              secondary('Later', lines: SheenLabelLines.two),
              primary('Book', lines: SheenLabelLines.two),
            ],
          ),
        ),
      ),
    );
    expect(t.getSize(find.byType(SheenSecondaryButton)).height, SheenControlSize.button);
    expect(t.getSize(find.byType(SheenPrimaryButton)).height, SheenControlSize.button);
  });

  testWidgets('two lines: a label past two lines ends in an ellipsis on the second', (t) async {
    await t.pumpWidget(host(sized(secondary(_longer, lines: SheenLabelLines.two))));
    expect(paragraph(t, _longer).didExceedMaxLines, isTrue);
    expect(t.widget<Text>(find.text(_longer)).overflow, TextOverflow.ellipsis);
    expect(t.getSize(find.byType(SheenSecondaryButton)).height, closeTo(2 * 16 * 1.2 + 2 * 10, 1));
  });

  testWidgets('two lines: the corners keep the one-line capsule\'s radius as the button grows', (t) async {
    await t.pumpWidget(
      host(
        sized(
          Column(
            children: [
              secondary(_long, lines: SheenLabelLines.two),
              primary(_long, lines: SheenLabelLines.two),
            ],
          ),
        ),
      ),
    );
    const corners = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(SheenControlSize.button / 2)),
    );
    final box = t.widget<Container>(
      find.descendant(of: find.byType(SheenSecondaryButton), matching: find.byType(Container)).first,
    );
    expect((box.decoration! as ShapeDecoration).shape, corners);
    final glass = t.widget<SheenGlass>(
      find.descendant(of: find.byType(SheenPrimaryButton), matching: find.byType(SheenGlass)),
    );
    expect(glass.shape, corners);
  });

  testWidgets('two lines in Arabic: the lines centre in the button', (t) async {
    const arabic = 'ذكّرني بهذا الحجز غدًا';
    await t.pumpWidget(host(sized(secondary(arabic, lines: SheenLabelLines.two)), direction: TextDirection.rtl));
    expect(paragraph(t, arabic).didExceedMaxLines, isFalse);
    expect(
      t.getRect(find.text(arabic)).center.dx,
      moreOrLessEquals(t.getRect(find.byType(SheenSecondaryButton)).center.dx),
    );
    expect(t.getSize(find.byType(SheenSecondaryButton)).height, greaterThan(SheenControlSize.button));
  });

  testWidgets('SheenButtonRow passes two lines to its buttons; the line grows with the wrapped one', (t) async {
    await t.pumpWidget(
      host(sized(SheenButtonRow(labelLines: SheenLabelLines.two, children: [secondary(_long), secondary('Later')]))),
    );
    expect(t.widget<Text>(find.text(_long)).maxLines, 2);
    expect(paragraph(t, _long).didExceedMaxLines, isFalse);
    final first = t.getRect(find.byType(SheenSecondaryButton).first);
    final second = t.getRect(find.byType(SheenSecondaryButton).last);
    expect(first.height, closeTo(2 * 16 * 1.2 + 2 * 10, 1));
    expect(second.top - first.bottom, SheenSpace.s);
    expect(t.getSize(find.byType(SheenButtonRow)).height, moreOrLessEquals(first.height + SheenSpace.s + 48));
  });

  testWidgets('a button\'s own labelLines wins over its row\'s; by default the row keeps one line', (t) async {
    await t.pumpWidget(
      host(
        sized(
          SheenButtonRow(
            labelLines: SheenLabelLines.two,
            children: [secondary(_long, lines: SheenLabelLines.one)],
          ),
        ),
      ),
    );
    expect(t.widget<Text>(find.text(_long)).maxLines, 1);
    await t.pumpWidget(host(sized(SheenButtonRow(children: [secondary(_long)]))));
    expect(t.widget<Text>(find.text(_long)).maxLines, 1);
    expect(t.getSize(find.byType(SheenButtonRow)).height, SheenControlSize.button);
  });

  testWidgets('two lines at 200 % text: the label takes every line it needs, and the button grows around them', (
    t,
  ) async {
    await t.pumpWidget(host(sized(secondary(_long, lines: SheenLabelLines.two)), textScale: 2));
    expect(t.takeException(), isNull);
    // enlarged text is never cut: 29 squares of 32 points need four lines of the 300 button
    expect(paragraph(t, _long).didExceedMaxLines, isFalse);
    final label = t.getRect(find.text(_long));
    expect(label.height, closeTo(4 * 32 * 1.2, 2));
    expect(t.getSize(find.byType(SheenSecondaryButton)).height, label.height + 2 * 10);
  });

  testWidgets('a screen reader hears a two-line label once, as the button', (t) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(host(sized(secondary(_long, lines: SheenLabelLines.two))));
    expect(find.bySemanticsLabel(_long), findsOneWidget);
    handle.dispose();
  });
}
