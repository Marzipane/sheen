import 'package:flutter/material.dart' show TextField;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

Finder get _box => find.byWidgetPredicate((w) => w is Container && w.decoration is ShapeDecoration);

Widget _field({TextEditingController? controller, int? minLines, int? maxLines = 1}) => host(
  SizedBox(
    width: 360,
    child: SheenTextField(label: 'Note', controller: controller, minLines: minLines, maxLines: maxLines),
  ),
);

/// The height of one line of the field's text.
Future<double> _line(WidgetTester t) async {
  await t.pumpWidget(_field());
  return t.getSize(find.byType(EditableText)).height;
}

void main() {
  testWidgets('one line by default, in the 50-point box', (t) async {
    await t.pumpWidget(host(const SizedBox(width: 360, child: SheenTextField(label: 'Note'))));
    final field = t.widget<TextField>(find.byType(TextField));
    expect(field.maxLines, 1);
    expect(field.minLines, isNull);
    expect(t.getSize(_box).height, 50);
    expect(t.widget<EditableText>(find.byType(EditableText)).keyboardType, TextInputType.text);
  });

  testWidgets('minLines 3 holds three lines, 14 above and below them', (t) async {
    final line = await _line(t);
    await t.pumpWidget(_field(minLines: 3, maxLines: null));
    final field = t.widget<TextField>(find.byType(TextField));
    expect(field.minLines, 3);
    expect(field.maxLines, isNull);
    final text = t.getRect(find.byType(EditableText));
    expect(text.height, moreOrLessEquals(3 * line, epsilon: .01));
    final box = t.getRect(_box);
    expect(text.top - box.top, moreOrLessEquals(14, epsilon: .01));
    expect(box.bottom - text.bottom, moreOrLessEquals(14, epsilon: .01));
    // a field of several lines takes a return key that starts a new line
    expect(t.widget<EditableText>(find.byType(EditableText)).keyboardType, TextInputType.multiline);
  });

  testWidgets('with no maxLines the text wraps and the field grows with it', (t) async {
    final line = await _line(t);
    final c = TextEditingController(text: 'One\nTwo\nThree\nFour\nFive');
    addTearDown(c.dispose);
    await t.pumpWidget(_field(controller: c, minLines: 3, maxLines: null));
    expect(t.getSize(find.byType(EditableText)).height, moreOrLessEquals(5 * line, epsilon: .01));
    c.text = 'Short';
    await t.pump();
    expect(t.getSize(find.byType(EditableText)).height, moreOrLessEquals(3 * line, epsilon: .01));
    // one long line with no breaks wraps by itself
    c.text = List.filled(8, 'A long note that runs on past the width of the field').join(' ');
    await t.pump();
    expect(t.getSize(find.byType(EditableText)).height, greaterThan(3 * line + 1));
  });

  testWidgets('maxLines caps the height: longer text scrolls inside it', (t) async {
    final line = await _line(t);
    final c = TextEditingController(text: 'One\nTwo\nThree\nFour\nFive\nSix');
    addTearDown(c.dispose);
    await t.pumpWidget(_field(controller: c, minLines: 2, maxLines: 4));
    expect(t.getSize(find.byType(EditableText)).height, moreOrLessEquals(4 * line, epsilon: .01));
    expect(t.widget<TextField>(find.byType(TextField)).maxLines, 4);
  });
}
