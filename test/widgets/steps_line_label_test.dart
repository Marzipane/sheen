import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _steps = ['Room', 'Guests', 'Payment'];

Widget _line({String? label, SheenStepsLook look = SheenStepsLook.bars, bool scoped = false}) {
  final line = SizedBox(
    width: 360,
    child: SheenStepsLine(steps: _steps, current: 1, look: look, semanticLabel: label),
  );
  return host(scoped ? SheenSkeletonScope(label: 'Loading', child: line) : line);
}

void main() {
  group('SheenStepsLine.semanticLabel', () {
    for (final look in SheenStepsLook.values) {
      testWidgets('groups the steps under the label, each step its own node (${look.name})', (t) async {
        final handle = t.ensureSemantics();
        await t.pumpWidget(_line(label: 'Checkout steps', look: look));
        final group = find.bySemanticsLabel('Checkout steps');
        expect(group, findsOneWidget);
        final node = t.getSemantics(group);
        // the label's node holds the steps as children: the current one selected
        final children = <SemanticsNode>[];
        node.visitChildren((c) {
          children.add(c);
          return true;
        });
        expect(children, hasLength(3));
        for (var i = 0; i < 3; i++) {
          expect(children[i], containsSemantics(label: _steps[i], isSelected: i == 1));
        }
        handle.dispose();
      });
    }

    testWidgets('null, the default, adds no node', (t) async {
      final handle = t.ensureSemantics();
      expect(const SheenStepsLine(steps: _steps, current: 0).semanticLabel, isNull);
      await t.pumpWidget(_line());
      expect(find.bySemanticsLabel('Checkout steps'), findsNothing);
      expect(find.bySemanticsLabel('Guests'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('a skeleton of the line says nothing, its label neither', (t) async {
      final handle = t.ensureSemantics();
      await t.pumpWidget(_line(label: 'Checkout steps', scoped: true));
      expect(find.bySemanticsLabel('Checkout steps'), findsNothing);
      expect(find.bySemanticsLabel('Guests'), findsNothing);
      handle.dispose();
    });
  });
}
