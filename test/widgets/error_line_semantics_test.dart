import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _error = 'This code has expired.';

/// The semantics nodes that say [text], in their label or their hint.
Iterable<SemanticsNode> _saying(WidgetTester t, String text) => find.semantics.byPredicate((n) {
  final data = n.getSemanticsData();
  return data.label.contains(text) || data.hint.contains(text);
}).evaluate();

Widget _field({
  required SheenFieldLook look,
  required SheenErrorLine line,
  String? error = _error,
  FocusNode? focusNode,
  TextEditingController? controller,
}) => SizedBox(
  width: 340,
  child: SheenTextField(
    label: 'Promo code',
    look: look,
    error: error,
    errorLine: line,
    focusNode: focusNode,
    controller: controller,
  ),
);

void main() {
  for (final look in SheenFieldLook.values) {
    for (final dir in TextDirection.values) {
      testWidgets('a screen reader hears the error with or without the message under the field ($look, $dir)', (
        t,
      ) async {
        final h = t.ensureSemantics();
        for (final line in SheenErrorLine.values) {
          await t.pumpWidget(
            host(
              _field(look: look, line: line),
              direction: dir,
            ),
          );
          final nodes = _saying(t, _error);
          expect(nodes, hasLength(1), reason: '$line');
          final data = nodes.single.getSemanticsData();
          expect(data.flagsCollection.isLiveRegion, isTrue, reason: '$line: said as it appears');
          if (line == SheenErrorLine.none) {
            // the field's own node: its label, the error as its hint, and an invalid value
            expect(data.label, contains('Promo code'));
            expect(data.hint, _error);
            expect(data.validationResult, SemanticsValidationResult.invalid);
          }
        }
        h.dispose();
      });
    }

    testWidgets('without an error, none adds nothing for a screen reader ($look)', (t) async {
      final h = t.ensureSemantics();
      await t.pumpWidget(host(_field(look: look, line: SheenErrorLine.none, error: null)));
      final label = _saying(t, 'Promo code').single.getSemanticsData();
      expect(label.hint, isEmpty);
      expect(label.validationResult, SemanticsValidationResult.none);
      expect(label.flagsCollection.isLiveRegion, isFalse);
      h.dispose();
    });

    testWidgets('an error that comes while typing keeps the field focused, its text and its caret ($look)', (t) async {
      final focus = FocusNode();
      final controller = TextEditingController(text: 'SPRING');
      addTearDown(focus.dispose);
      addTearDown(controller.dispose);
      await t.pumpWidget(
        host(_field(look: look, line: SheenErrorLine.none, error: null, focusNode: focus, controller: controller)),
      );
      focus.requestFocus();
      await t.pump();
      final before = t.state<EditableTextState>(find.byType(EditableText));
      await t.pumpWidget(host(_field(look: look, line: SheenErrorLine.none, focusNode: focus, controller: controller)));
      expect(focus.hasFocus, isTrue);
      expect(t.state<EditableTextState>(find.byType(EditableText)), same(before));
      expect(controller.text, 'SPRING');
    });
  }

  testWidgets('a password field with none says its error too', (t) async {
    final h = t.ensureSemantics();
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    for (final dir in TextDirection.values) {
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
          direction: dir,
        ),
      );
      final data = _saying(t, 'Too short').single.getSemanticsData();
      expect(data.hint, 'Too short', reason: '$dir');
      expect(data.validationResult, SemanticsValidationResult.invalid, reason: '$dir');
    }
    h.dispose();
  });

  testWidgets('a field in a skeleton says nothing of its error', (t) async {
    final h = t.ensureSemantics();
    await t.pumpWidget(
      host(
        SheenSkeletonScope(
          label: 'Loading',
          child: _field(look: SheenFieldLook.inset, line: SheenErrorLine.none),
        ),
      ),
    );
    expect(_saying(t, _error), isEmpty);
    h.dispose();
  });
}
