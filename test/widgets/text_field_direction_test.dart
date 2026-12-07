import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

Widget _field({TextDirection? textDirection}) => SizedBox(
  width: 340,
  child: SheenTextField(
    label: 'رقم الجوال',
    controller: TextEditingController(text: '50 000 0100'),
    leading: const Text('+971'),
    textDirection: textDirection,
  ),
);

void main() {
  testWidgets('textDirection keeps a number left to right in a right-to-left page, prefix first', (t) async {
    await t.pumpWidget(host(_field(textDirection: TextDirection.ltr), direction: TextDirection.rtl));

    expect(t.getRect(find.text('+971')).right, lessThan(t.getRect(find.byType(EditableText)).left));
    expect(t.widget<EditableText>(find.byType(EditableText)).textDirection, TextDirection.ltr);
    // the prefix itself reads left to right too: "+971", not "971+"
    final prefix = t.renderObject<RenderParagraph>(
      find.descendant(of: find.text('+971'), matching: find.byType(RichText)),
    );
    expect(prefix.textDirection, TextDirection.ltr);
    // the label keeps the page's direction, at the right
    final label = t.getRect(find.text('رقم الجوال'));
    final field = t.getRect(find.byType(SheenTextField));
    expect(label.right, closeTo(field.right, 1));
  });

  testWidgets('without textDirection the field follows the page, prefix at the right in right to left', (t) async {
    await t.pumpWidget(host(_field(), direction: TextDirection.rtl));

    expect(t.getRect(find.text('+971')).left, greaterThan(t.getRect(find.byType(EditableText)).right));
  });

  // the field's text sits under Material's English localizations in an app without them (a WidgetsApp, as here); it
  // still reads in the page's direction
  for (final look in SheenFieldLook.values) {
    testWidgets('without textDirection an Arabic value starts at the right of a right-to-left page ($look)', (t) async {
      const value = 'سام لي';
      await t.pumpWidget(
        host(
          SizedBox(
            width: 340,
            child: SheenTextField(
              label: 'الاسم الكامل',
              controller: TextEditingController(text: value),
              look: look,
            ),
          ),
          direction: TextDirection.rtl,
        ),
      );

      final editable = _editable(t);
      expect(editable.textDirection, TextDirection.rtl);
      final boxes = editable.getBoxesForSelection(const TextSelection(baseOffset: 0, extentOffset: value.length));
      final left = boxes.map((b) => b.left).reduce(math.min);
      final right = boxes.map((b) => b.right).reduce(math.max);
      // nearer the right edge than the left
      expect(editable.size.width - right, lessThan(left));
    });
  }

  testWidgets('textDirection ltr keeps the value left to right in a right-to-left page', (t) async {
    await t.pumpWidget(host(_field(textDirection: TextDirection.ltr), direction: TextDirection.rtl));

    expect(_editable(t).textDirection, TextDirection.ltr);
  });
}

/// The editable text inside the field.
RenderEditable _editable(WidgetTester t) {
  RenderEditable? found;
  void visit(RenderObject o) => o is RenderEditable ? found = o : o.visitChildren(visit);
  visit(t.renderObject(find.byType(EditableText)));
  return found!;
}
