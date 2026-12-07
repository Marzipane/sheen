import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

// A filter tag under a search field or in a field's trailing slot, inside one block that forms a node, as each child
// of a scrolling page does. Without a node of its own the tag's label joins the nearest node above it (the field's in
// a trailing slot, the block's under a field) and a screen reader never stops on the tag.

/// The words of the test in one direction.
typedef _Words = ({TextDirection direction, String label, String remove, String hint});

const _Words _ltr = (direction: TextDirection.ltr, label: 'Today', remove: 'Remove this filter', hint: 'Search');
const _Words _rtl = (direction: TextDirection.rtl, label: 'اليوم', remove: 'إزالة هذا الفلتر', hint: 'بحث');

// as a screen reader's double tap reaches the node
void _tapNode(WidgetTester t, SemanticsNode node) => t.binding.performSemanticsAction(
  SemanticsActionEvent(type: SemanticsAction.tap, viewId: t.view.viewId, nodeId: node.id),
);

/// [child] in one block that forms a single node, as a scrolling page makes of each of its children.
Widget _block(_Words w, Widget child) => host(
  direction: w.direction,
  SizedBox(width: 360, child: Semantics(container: true, child: child)),
);

/// The tag's node: its label alone, out of the field's node, with the remove button as its one child, read right
/// after it.
SemanticsNode _expectOwnNode(WidgetTester t, _Words w) {
  final field = t.getSemantics(find.byType(EditableText));
  for (final words in [field.label, field.hint, field.value]) {
    expect(words, isNot(contains(w.label)), reason: "the field's node does not read the tag's label");
  }
  final tags = find.semantics.byLabel(w.label).evaluate().toList();
  expect(tags, hasLength(1), reason: 'the tag is a node of its own, labelled with its label alone');
  final tag = tags.single;
  expect(tag.id, isNot(field.id));
  expect(tag, isSemantics(label: w.label, textDirection: w.direction, isButton: false, hasTapAction: false));
  final inside = <SemanticsNode>[];
  tag.visitChildren((node) {
    inside.add(node);
    return true;
  });
  expect(inside.map((node) => node.label), [w.remove], reason: 'the remove button is the one node inside the tag');
  final order = t.semantics.simulatedAccessibilityTraversal().map((node) => node.label).toList();
  final at = order.indexOf(w.label);
  expect(order.sublist(at, at + 2), [w.label, w.remove], reason: 'a screen reader hears the label, then the button');
  return inside.single;
}

void main() {
  for (final w in [_ltr, _rtl]) {
    group('SheenFilterTag semantics, ${w.direction.name}', () {
      testWidgets('under a search field, the tag and its tap stay out of the field', (t) async {
        final h = t.ensureSemantics();
        final search = TextEditingController();
        addTearDown(search.dispose);
        var removed = 0;
        await t.pumpWidget(
          _block(
            w,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SheenSearchField(controller: search, hint: w.hint),
                SheenFilterTag(label: w.label, removeLabel: w.remove, onRemove: () => removed++),
              ],
            ),
          ),
        );
        final remove = _expectOwnNode(t, w);
        expect(remove, isSemantics(isButton: true, isEnabled: true, hasTapAction: true));
        expect(
          t.getSemantics(find.byType(EditableText)).getSemanticsData().hasAction(SemanticsAction.tap),
          isTrue,
          reason: 'the field keeps its own tap',
        );
        _tapNode(t, remove);
        await t.pump();
        expect(removed, 1);
        h.dispose();
      });

      testWidgets("in a SheenTextField's trailing slot, the tag and its tap stay out of the field", (t) async {
        final h = t.ensureSemantics();
        var removed = 0;
        await t.pumpWidget(
          _block(
            w,
            SheenTextField(
              label: w.hint,
              trailing: SheenFilterTag(label: w.label, removeLabel: w.remove, onRemove: () => removed++),
            ),
          ),
        );
        final remove = _expectOwnNode(t, w);
        expect(remove, isSemantics(isButton: true, isEnabled: true, hasTapAction: true));
        _tapNode(t, remove);
        await t.pump();
        expect(removed, 1);
        h.dispose();
      });

      testWidgets('without onRemove the button stays disabled inside the tag', (t) async {
        final h = t.ensureSemantics();
        final search = TextEditingController();
        addTearDown(search.dispose);
        await t.pumpWidget(
          _block(
            w,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SheenSearchField(controller: search, hint: w.hint),
                SheenFilterTag(label: w.label, removeLabel: w.remove, onRemove: null),
              ],
            ),
          ),
        );
        final remove = _expectOwnNode(t, w);
        expect(remove, isSemantics(isButton: true, hasEnabledState: true, isEnabled: false, hasTapAction: false));
        h.dispose();
      });
    });
  }
}
