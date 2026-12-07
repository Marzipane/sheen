import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _block = ValueKey('sheen-skeleton-block');

Finder _box(int i) => find.byKey(ValueKey('sheen-code-box-$i'));

/// The skeleton block standing for the widget [of] finds: the nearest block above it.
Finder _blockOf(Finder of) => find.ancestor(of: of, matching: find.byKey(_block)).first;

ShapeDecoration _decorationOf(WidgetTester t, Finder block) =>
    t.widget<DecoratedBox>(find.descendant(of: block, matching: find.byType(DecoratedBox)).first).decoration
        as ShapeDecoration;

void main() {
  late TextEditingController code;
  late FocusNode focus;
  setUp(() {
    code = TextEditingController(text: '48');
    focus = FocusNode();
  });
  tearDown(() {
    code.dispose();
    focus.dispose();
  });

  Widget field({int length = 4, double width = 358, bool scoped = true, TextDirection direction = TextDirection.ltr}) {
    final f = SizedBox(
      width: width,
      child: SheenCodeField(controller: code, focusNode: focus, length: length, semanticLabel: 'Enter the code'),
    );
    return host(
      scoped ? SheenSkeletonScope(label: 'Loading', child: f) : f,
      direction: direction,
    );
  }

  for (final (length, width) in [(4, 358.0), (6, 240.0)]) {
    testWidgets('$length boxes in $width: a block per box at its size, place and 16-point corners', (t) async {
      await t.pumpWidget(field(length: length, width: width, scoped: false));
      expect(find.byKey(_block), findsNothing, reason: 'outside a scope nothing changes');
      final live = [for (var i = 0; i < length; i++) t.getRect(_box(i))];
      await t.pumpWidget(field(length: length, width: width));
      expect(find.byKey(_block), findsNWidgets(length));
      for (var i = 0; i < length; i++) {
        final block = _blockOf(_box(i));
        expect(t.getRect(block), live[i], reason: 'box $i');
        final d = _decorationOf(t, block);
        expect(d.color, SheenColors.light().track);
        expect(d.shape, RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)));
      }
      // the boxes keep their 12 between them
      expect(t.getRect(_blockOf(_box(1))).left - t.getRect(_blockOf(_box(0))).right, 12);
      // the digits typed so far are hidden with their boxes
      for (final digit in ['4', '8']) {
        final hidden = find.ancestor(of: find.text(digit), matching: find.byType(Visibility)).first;
        expect(t.widget<Visibility>(hidden).visible, isFalse, reason: digit);
      }
    });
  }

  testWidgets('right to left the blocks stay left to right, as the boxes do', (t) async {
    await t.pumpWidget(field(direction: TextDirection.rtl));
    expect(t.getRect(_blockOf(_box(0))).left, lessThan(t.getRect(_blockOf(_box(3))).left));
  });

  testWidgets('a skeleton field takes no focus, no taps and no keyboard, and says nothing', (t) async {
    final h = t.ensureSemantics();
    await t.pumpWidget(field());
    await t.pump();
    expect(focus.hasFocus, isFalse, reason: 'autofocus waits for the real field');
    await t.tap(find.byType(SheenCodeField), warnIfMissed: false);
    await t.pump();
    focus.requestFocus();
    await t.pump();
    expect(focus.hasFocus, isFalse);
    expect(t.testTextInput.isVisible, isFalse);
    expect(find.semantics.byPredicate((n) => n.label.contains('Enter the code')), findsNothing);
    expect(find.semantics.byLabel('Loading'), findsOneWidget);
    h.dispose();
  });

  testWidgets('once the scope goes, the field takes its focus as it would have', (t) async {
    await t.pumpWidget(field());
    await t.pumpWidget(field(scoped: false));
    await t.pump();
    expect(focus.hasFocus, isTrue);
    expect(find.byKey(_block), findsNothing);
  });
}
