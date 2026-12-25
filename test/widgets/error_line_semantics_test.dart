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

/// The live nodes: the ones a phone announces as they appear or change.
Iterable<SemanticsNode> _live(WidgetTester t) =>
    find.semantics.byPredicate((n) => n.getSemanticsData().flagsCollection.isLiveRegion).evaluate();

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
          // a phone announces a live node by its label alone, so the error is one, and one node says it
          final said = _live(t).single;
          expect(said.label, _error, reason: '$line: said as it appears');
          final rest = [
            for (final n in _saying(t, _error))
              if (n.getSemanticsData() case final d when !d.flagsCollection.isLiveRegion) d,
          ];
          if (line == SheenErrorLine.none) {
            // the node around the field: its label, the error as its hint, and an invalid value
            expect(rest.single.label, contains('Promo code'));
            expect(rest.single.hint, _error);
            expect(rest.single.validationResult, SemanticsValidationResult.invalid);
          } else {
            expect(rest, isEmpty);
          }
        }
        h.dispose();
      });
    }

    for (final dir in TextDirection.values) {
      testWidgets('with none, a reader comes to the error after its field and before the next one ($look, $dir)', (
        t,
      ) async {
        final h = t.ensureSemantics();
        await t.pumpWidget(
          host(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _field(look: look, line: SheenErrorLine.none),
                const SizedBox(height: 12),
                _field(look: look, line: SheenErrorLine.none, error: null),
              ],
            ),
            direction: dir,
          ),
        );
        final stops = [
          for (final n in t.semantics.simulatedAccessibilityTraversal())
            if (n.getSemanticsData().flagsCollection case final flags)
              if (flags.isTextField) 'field' else if (flags.isLiveRegion) 'error',
        ];
        expect(stops, ['field', 'error', 'field']);
        h.dispose();
      });
    }

    testWidgets('with none, an error that changes is said again, and one that goes is not ($look)', (t) async {
      final h = t.ensureSemantics();
      await t.pumpWidget(host(_field(look: look, line: SheenErrorLine.none)));
      final first = _live(t).single;
      await t.pumpWidget(host(_field(look: look, line: SheenErrorLine.none, error: 'This code was used.')));
      // the same node with another label: what Android's bridge announces
      expect(_live(t).single.label, 'This code was used.');
      expect(_live(t).single.id, first.id);
      await t.pumpWidget(host(_field(look: look, line: SheenErrorLine.none, error: null)));
      expect(_live(t), isEmpty);
      h.dispose();
    });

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
      expect(_live(t).single.label, 'Too short', reason: '$dir');
      final data = _saying(t, 'Password').single.getSemanticsData();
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
