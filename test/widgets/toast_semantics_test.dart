import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

// as a screen reader's double tap reaches the node
void tapNode(WidgetTester t, SemanticsNode node) => t.binding.performSemanticsAction(
  SemanticsActionEvent(type: SemanticsAction.tap, viewId: t.view.viewId, nodeId: node.id),
);

Future<void> open(WidgetTester t, void Function(BuildContext c) show) async {
  await t.pumpWidget(
    host(
      Builder(
        builder: (c) => GestureDetector(onTap: () => show(c), child: const Text('show')),
      ),
    ),
  );
  await t.tap(find.text('show'));
  await t.pump();
  // the toast fades in; screen readers reach it once it shows
  await t.pump(const Duration(milliseconds: 300));
}

void main() {
  tearDown(SheenToast.hide);

  testWidgets('without an action a screen reader can tap the toast, and the tap hides it as a finger does', (t) async {
    final handle = t.ensureSemantics();
    await open(t, (c) => SheenToast.show(c, 'Saved'));
    final node = t.getSemantics(find.bySemanticsLabel('Saved'));
    expect(
      node,
      matchesSemantics(label: 'Saved', isButton: true, hasTapAction: true, textDirection: TextDirection.ltr),
    );

    tapNode(t, node);
    await t.pump();
    expect(find.text('Saved'), findsNothing);
    handle.dispose();
  });

  testWidgets('with an action the nodes stay: the message, the tap area under it and the action as its own button', (
    t,
  ) async {
    final handle = t.ensureSemantics();
    var acted = 0;
    await open(t, (c) => SheenToast.show(c, 'No connection', actionLabel: 'Retry', onAction: () => acted++));
    expect(
      t.getSemantics(find.bySemanticsLabel('No connection')),
      matchesSemantics(
        label: 'No connection',
        isButton: true,
        textDirection: TextDirection.ltr,
        children: [
          matchesSemantics(
            hasTapAction: true,
            children: [
              matchesSemantics(
                label: 'Retry',
                isButton: true,
                hasEnabledState: true,
                isEnabled: true,
                hasTapAction: true,
                textDirection: TextDirection.ltr,
              ),
            ],
          ),
        ],
      ),
    );

    tapNode(t, t.getSemantics(find.byKey(const ValueKey('sheen-toast-action'))));
    await t.pump();
    expect(acted, 1);
    expect(find.text('No connection'), findsNothing);
    handle.dispose();
  });
}
