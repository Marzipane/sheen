import 'package:flutter/material.dart' show TextField;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// The field's box: a [DecoratedBox] with a [ShapeDecoration] (a [Container] builds one).
Finder get _box => find.byWidgetPredicate((w) => w is DecoratedBox && w.decoration is ShapeDecoration);

ShapeDecoration _decoration(WidgetTester t) => t.widget<DecoratedBox>(_box).decoration as ShapeDecoration;

BorderSide _ring(WidgetTester t) => (_decoration(t).shape as RoundedRectangleBorder).side;

/// The largest text scale the tests take, as the other largest-text tests do.
const double _largest = 3.1;

Widget _field(
  FocusNode node, {
  required SheenFieldLook look,
  Color? fill,
  String? error,
  TextDirection direction = TextDirection.ltr,
  Brightness brightness = Brightness.light,
  double textScale = 1,
}) => host(
  Padding(
    padding: const EdgeInsets.all(20),
    child: SizedBox(
      width: 360,
      child: SheenTextField(label: 'Note', look: look, focusNode: node, fill: fill, error: error),
    ),
  ),
  direction: direction,
  brightness: brightness,
  textScale: textScale,
);

SheenColors _colors(Brightness b) => b == Brightness.light ? SheenColors.light() : SheenColors.dark();

void main() {
  for (final look in SheenFieldLook.values) {
    for (final dir in TextDirection.values) {
      for (final scale in [1.0, _largest]) {
        for (final b in Brightness.values) {
          final name = '${look.name}, ${dir.name}, text scale $scale, ${b.name}';

          testWidgets('focused, the box draws no ring and no halo: it stays as it was at rest ($name)', (t) async {
            final node = FocusNode();
            addTearDown(node.dispose);
            await t.pumpWidget(_field(node, look: look, direction: dir, brightness: b, textScale: scale));
            final rest = _decoration(t);
            final restSize = t.getSize(_box);
            // a tap on the value focuses the field, as a finger does
            await t.tap(find.byType(TextField));
            await t.pump();
            expect(node.hasFocus, isTrue);
            final focused = _decoration(t);
            expect(focused.shape, rest.shape, reason: 'the same ring as at rest');
            expect(focused.shadows, rest.shadows, reason: 'no halo');
            expect(focused.color, rest.color);
            expect(_ring(t).color, isNot(_colors(b).accentText));
            expect(t.getSize(_box), restSize);
            expect(t.takeException(), isNull);
          });
        }
      }

      testWidgets('focused with a fill: the 1-point separator ring stays (${look.name}, ${dir.name})', (t) async {
        final node = FocusNode();
        addTearDown(node.dispose);
        final c = SheenColors.light();
        await t.pumpWidget(_field(node, look: look, fill: c.surfaceMuted, direction: dir));
        node.requestFocus();
        await t.pump();
        expect(_ring(t).color, c.separator);
        expect(_ring(t).width, 1);
        expect(_decoration(t).shadows, anyOf(isNull, isEmpty));
      });

      testWidgets('focused with an error: the error ring alone, no halo (${look.name}, ${dir.name})', (t) async {
        final node = FocusNode();
        addTearDown(node.dispose);
        await t.pumpWidget(_field(node, look: look, error: 'Too long', direction: dir, textScale: _largest));
        final rest = _ring(t);
        node.requestFocus();
        await t.pump();
        expect(_ring(t), rest);
        expect(_ring(t).color, isNot(SheenColors.light().accentText));
        expect(_decoration(t).shadows, isNot(contains(isA<BoxShadow>().having((s) => s.spreadRadius, 'spread', 4))));
      });
    }
  }
}
