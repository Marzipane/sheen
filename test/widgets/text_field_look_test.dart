import 'package:flutter/material.dart' show TextField;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// The field's box: a [DecoratedBox] with a [ShapeDecoration] (a [Container] builds one).
Finder get _box => find.byWidgetPredicate((w) => w is DecoratedBox && w.decoration is ShapeDecoration);

ShapeDecoration _decoration(WidgetTester t) => t.widget<DecoratedBox>(_box).decoration as ShapeDecoration;

BorderSide _ring(WidgetTester t) => (_decoration(t).shape as RoundedRectangleBorder).side;

Widget _field({
  SheenFieldLook? look,
  String? error,
  String? placeholder,
  FocusNode? focusNode,
  int? minLines,
  int? maxLines = 1,
  TextDirection direction = TextDirection.ltr,
  Brightness brightness = Brightness.light,
}) => host(
  Padding(
    padding: const EdgeInsets.all(20),
    child: SizedBox(
      width: 360,
      child: look == null
          ? SheenTextField(label: 'From', error: error, placeholder: placeholder, focusNode: focusNode)
          : SheenTextField(
              label: 'From',
              look: look,
              error: error,
              placeholder: placeholder,
              focusNode: focusNode,
              minLines: minLines,
              maxLines: maxLines,
            ),
    ),
  ),
  direction: direction,
  brightness: brightness,
);

SheenColors _colors(Brightness b) => b == Brightness.light ? SheenColors.light() : SheenColors.dark();

void main() {
  testWidgets('above, the default, keeps the label over a 50-point box', (t) async {
    await t.pumpWidget(_field());
    expect(t.widget<SheenTextField>(find.byType(SheenTextField)).look, SheenFieldLook.above);
    expect(t.getRect(find.text('From')).bottom, lessThanOrEqualTo(t.getRect(_box).top));
    expect(t.getSize(_box).height, 50);
  });

  group('SheenFieldLook.inset', () {
    testWidgets('one box: 10 above and below, 16 at the sides, the label 2 over the value', (t) async {
      await t.pumpWidget(_field(look: SheenFieldLook.inset, placeholder: 'Pick a time'));
      final box = t.getRect(_box);
      final label = t.getRect(find.text('From'));
      final value = t.getRect(find.byType(TextField));
      expect(label.left - box.left, 16);
      expect(label.top - box.top, 10);
      expect(value.left - box.left, 16);
      expect(box.right - value.right, 16);
      expect(value.top - label.bottom, 2);
      expect(box.bottom - value.bottom, 10);
      // a label line and a value line at the 1.5 line height of sheen's web fields
      expect(label.height, moreOrLessEquals(12.5 * 1.5, epsilon: .5));
      expect(value.height, moreOrLessEquals(17 * 1.5, epsilon: .5));
    });

    for (final b in Brightness.values) {
      testWidgets('at rest: the surface, 16-point corners, a 1-point ring in the separator colour, no shadow ($b)', (
        t,
      ) async {
        await t.pumpWidget(_field(look: SheenFieldLook.inset, brightness: b));
        final c = _colors(b);
        final d = _decoration(t);
        expect(d.color, c.surface);
        expect(d.shadows, anyOf(isNull, isEmpty));
        final shape = d.shape as RoundedRectangleBorder;
        expect(shape.borderRadius, BorderRadius.circular(16));
        expect(shape.side.color, c.separator);
        expect(shape.side.width, 1);
        final label = t.widget<Text>(find.text('From')).style!;
        expect(label.fontSize, 12.5);
        expect(label.fontWeight, SheenWeight.semibold);
        expect(label.color, c.textSecondary);
        final value = t.widget<TextField>(find.byType(TextField)).style!;
        expect(value.fontSize, 17);
        expect(value.color, c.text);
      });

      testWidgets('focused: a 1.5 ring in the accent text colour, a 4-point halo of the accent at 24 %, the label in '
          'the accent text colour ($b)', (t) async {
        final node = FocusNode();
        addTearDown(node.dispose);
        await t.pumpWidget(_field(look: SheenFieldLook.inset, focusNode: node, brightness: b));
        node.requestFocus();
        await t.pump();
        final c = _colors(b);
        expect(_ring(t).color, c.accentText);
        expect(_ring(t).width, 1.5);
        expect(_decoration(t).shadows, [BoxShadow(color: c.accent.withValues(alpha: .24), spreadRadius: 4)]);
        expect(t.widget<Text>(find.text('From')).style!.color, c.accentText);
      });

      testWidgets('with an error: a 2-point ring in the danger colour, with no halo even while focused ($b)', (
        t,
      ) async {
        final node = FocusNode();
        addTearDown(node.dispose);
        await t.pumpWidget(
          _field(look: SheenFieldLook.inset, error: 'Pick a later time', focusNode: node, brightness: b),
        );
        final c = _colors(b);
        expect(_ring(t).color, c.danger);
        expect(_ring(t).width, 2);
        node.requestFocus();
        await t.pump();
        expect(_ring(t).color, c.danger);
        expect(_ring(t).width, 2);
        expect(_decoration(t).shadows, anyOf(isNull, isEmpty));
        expect(t.getRect(find.text('Pick a later time')).top, greaterThan(t.getRect(_box).bottom));
      });
    }

    testWidgets('right to left the label and the value start at the right', (t) async {
      await t.pumpWidget(_field(look: SheenFieldLook.inset, direction: TextDirection.rtl));
      final box = t.getRect(_box);
      expect(box.right - t.getRect(find.text('From')).right, 16);
      expect(box.right - t.getRect(find.byType(TextField)).right, 16);
    });

    testWidgets('a tap on the label focuses the field', (t) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await t.pumpWidget(_field(look: SheenFieldLook.inset, focusNode: node));
      await t.tap(find.text('From'));
      await t.pump();
      expect(node.hasFocus, isTrue);
    });

    testWidgets('with minLines the box holds the label and the lines, 10 above and below', (t) async {
      await t.pumpWidget(_field(look: SheenFieldLook.inset));
      final line = t.getSize(find.byType(EditableText)).height;
      await t.pumpWidget(_field(look: SheenFieldLook.inset, minLines: 3, maxLines: null));
      final box = t.getRect(_box);
      final value = t.getRect(find.byType(EditableText));
      expect(value.height, moreOrLessEquals(3 * line, epsilon: .01));
      expect(box.bottom - value.bottom, 10);
      expect(value.top - t.getRect(find.text('From')).bottom, 2);
    });

    testWidgets('a password field takes the look, its eye inside the box', (t) async {
      final c = TextEditingController();
      addTearDown(c.dispose);
      await t.pumpWidget(
        host(
          SizedBox(
            width: 360,
            child: SheenPasswordField(label: 'Password', controller: c, look: SheenFieldLook.inset),
          ),
        ),
      );
      expect(t.widget<SheenTextField>(find.byType(SheenTextField)).look, SheenFieldLook.inset);
      final box = t.getRect(_box);
      final eye = t.getRect(find.byType(SheenPressable));
      expect(box.contains(eye.center), isTrue);
      expect(t.getRect(find.text('Password')).top - box.top, 10);
    });
  });
}
