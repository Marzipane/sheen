import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

void main() {
  /// The border width of each box: 2 for the box that is ringed, 1.5 for the rest.
  List<double> rings(WidgetTester t, int n) => [
    for (var i = 0; i < n; i++)
      ((t.widget<Container>(find.byKey(ValueKey('sheen-code-box-$i'))).decoration! as BoxDecoration).border! as Border)
          .top
          .width,
  ];

  Widget field(TextEditingController c, FocusNode? node) => SizedBox(
    width: 360,
    child: SheenCodeField(controller: c, length: 4, semanticLabel: 'Code', autofocus: false, focusNode: node),
  );

  testWidgets('focusNode: requesting focus rings the first empty box and opens the keyboard', (t) async {
    final c = TextEditingController(text: '12');
    final node = FocusNode();
    addTearDown(node.dispose);
    addTearDown(c.dispose);
    await t.pumpWidget(host(field(c, node)));
    expect(rings(t, 4), [1.5, 1.5, 1.5, 1.5]);
    node.requestFocus();
    await t.pumpAndSettle();
    expect(node.hasFocus, isTrue);
    expect(rings(t, 4), [1.5, 1.5, 2, 1.5]);
    expect(t.testTextInput.isVisible, isTrue);
    node.unfocus();
    await t.pumpAndSettle();
    expect(rings(t, 4), [1.5, 1.5, 1.5, 1.5]);
  });

  testWidgets('the field leaves a given node undisposed, and takes a new one in its place', (t) async {
    final c = TextEditingController();
    final a = FocusNode();
    final b = FocusNode();
    addTearDown(a.dispose);
    addTearDown(b.dispose);
    addTearDown(c.dispose);
    await t.pumpWidget(host(field(c, a)));
    await t.pumpWidget(host(field(c, b)));
    b.requestFocus();
    await t.pumpAndSettle();
    expect(rings(t, 4), [2, 1.5, 1.5, 1.5]);
    expect(a.hasFocus, isFalse);
    b.unfocus();
    await t.pumpAndSettle();
    expect(rings(t, 4), [1.5, 1.5, 1.5, 1.5]);
    await t.pumpWidget(host(const SizedBox()));
    // still usable: a disposed node would throw here
    expect(() => b.addListener(() {}), returnsNormally);
  });

  testWidgets('without a focusNode the field keeps its own, as before', (t) async {
    final c = TextEditingController();
    addTearDown(c.dispose);
    await t.pumpWidget(
      host(
        SizedBox(
          width: 360,
          child: SheenCodeField(controller: c, length: 4, semanticLabel: 'Code'),
        ),
      ),
    );
    await t.pump();
    expect(rings(t, 4), [2, 1.5, 1.5, 1.5]);
  });
}
