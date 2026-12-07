import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _block = ValueKey('sheen-skeleton-block');

/// The 7-point corners of a block that keeps no shape of its own.
final _corners = RoundedRectangleBorder(borderRadius: BorderRadius.circular(7));

/// The skeleton block standing for the widget [of] finds: the nearest block above it.
Finder _blockOf(Finder of) => find.ancestor(of: of, matching: find.byKey(_block)).first;

ShapeDecoration _decorationOf(WidgetTester t, Finder f) =>
    t.widget<DecoratedBox>(find.descendant(of: f, matching: find.byType(DecoratedBox)).first).decoration
        as ShapeDecoration;

/// The inset box: the first decorated box of the field.
Finder _box() => find.descendant(of: find.byType(SheenTextField), matching: find.byType(DecoratedBox)).first;

void main() {
  late TextEditingController text;
  late FocusNode focus;
  setUp(() {
    text = TextEditingController(text: '212.27');
    focus = FocusNode();
  });
  tearDown(() {
    text.dispose();
    focus.dispose();
  });

  Widget field({
    bool scoped = true,
    String? hint,
    Widget? leading,
    TextDirection direction = TextDirection.ltr,
    double textScale = 1,
    VoidCallback? onTap,
  }) {
    final f = SizedBox(
      width: 320,
      child: SheenTextField(
        label: 'Amount received',
        controller: text,
        focusNode: focus,
        look: SheenFieldLook.inset,
        hint: hint,
        leading: leading,
        onTap: onTap,
      ),
    );
    return host(
      scoped ? SheenSkeletonScope(label: 'Loading', child: f) : f,
      direction: direction,
      textScale: textScale,
    );
  }

  for (final dir in TextDirection.values) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('the box keeps its fill and ring; the label and the value are lines inside it ($dir, x$scale)', (
        t,
      ) async {
        await t.pumpWidget(field(scoped: false, direction: dir, textScale: scale));
        expect(find.byKey(_block), findsNothing, reason: 'outside a scope nothing changes');
        final whole = t.getRect(find.byType(SheenTextField));
        final box = t.getRect(_box());
        final label = t.getRect(find.text('Amount received'));
        final value = t.getRect(find.byType(EditableText));
        await t.pumpWidget(field(direction: dir, textScale: scale));
        expect(t.getRect(find.byType(SheenTextField)), whole, reason: 'the field keeps its size');
        expect(t.getRect(_box()), box);
        expect(
          find.ancestor(of: _box(), matching: find.byKey(_block)),
          findsNothing,
          reason: 'the box is no block',
        );
        final d = t.widget<DecoratedBox>(_box()).decoration as ShapeDecoration;
        final c = SheenColors.light();
        expect(d.color, c.surface);
        final shape = d.shape as RoundedRectangleBorder;
        expect(shape.borderRadius, BorderRadius.circular(16));
        expect(shape.side, BorderSide(color: c.separator));
        expect(d.shadows, isNull, reason: 'no focus halo');
        // the text column: 16 in from each side of the box
        final labelBlock = _blockOf(find.text('Amount received')), valueBlock = _blockOf(find.byType(EditableText));
        expect(t.getRect(labelBlock), Rect.fromLTRB(box.left + 16, label.top, box.right - 16, label.bottom));
        expect(t.getRect(valueBlock), Rect.fromLTRB(box.left + 16, value.top, box.right - 16, value.bottom));
        expect(t.getRect(labelBlock).top, box.top + 10);
        expect(t.getRect(valueBlock).top, t.getRect(labelBlock).bottom + 2);
        expect(t.getRect(valueBlock).bottom, moreOrLessEquals(box.bottom - 10, epsilon: .01));
        for (final b in [labelBlock, valueBlock]) {
          expect(_decorationOf(t, b).shape, _corners);
          expect(_decorationOf(t, b).color, c.track);
        }
      });
    }
  }

  testWidgets('a hint is a line under the value, a leading piece a block of its own size', (t) async {
    await t.pumpWidget(field(scoped: false, hint: 'For your receipt.', leading: const Text('AED')));
    final hint = t.getRect(find.text('For your receipt.'));
    final leading = t.getRect(find.text('AED'));
    final box = t.getRect(_box());
    await t.pumpWidget(field(hint: 'For your receipt.', leading: const Text('AED')));
    expect(
      t.getRect(_blockOf(find.text('For your receipt.'))),
      Rect.fromLTRB(box.left + 16, hint.top, box.right - 16, hint.bottom),
    );
    expect(t.getRect(_blockOf(find.text('AED'))), leading);
    // the value's line starts after the leading piece
    expect(t.getRect(_blockOf(find.byType(EditableText))).left, greaterThan(leading.right));
  });

  testWidgets('an inset password field: the value a line of the text\'s height, the eye hidden in its room', (t) async {
    await t.pumpWidget(
      host(
        SheenSkeletonScope(
          label: 'Loading',
          child: SizedBox(
            width: 320,
            child: SheenPasswordField(label: 'Password', controller: text, look: SheenFieldLook.inset),
          ),
        ),
      ),
    );
    final eye = find.byWidgetPredicate((w) => w is SheenIcon && w.name == SheenIcons.eye);
    expect(t.widget<Visibility>(find.ancestor(of: eye, matching: find.byType(Visibility)).first).visible, isFalse);
    final value = _blockOf(find.byType(EditableText));
    expect(t.getSize(value).height, t.getSize(find.byType(EditableText)).height);
    expect(t.getRect(value).right, lessThan(t.getRect(eye).left));
    await t.tap(eye, warnIfMissed: false);
    await t.pump();
    expect(t.widget<EditableText>(find.byType(EditableText)).obscureText, isTrue);
  });

  testWidgets('a skeleton inset field takes no focus, no taps and says nothing', (t) async {
    final h = t.ensureSemantics();
    var taps = 0;
    await t.pumpWidget(field(onTap: () => taps++));
    await t.tap(_box(), warnIfMissed: false);
    await t.tap(find.byType(EditableText), warnIfMissed: false);
    focus.requestFocus();
    await t.pump();
    expect(focus.hasFocus, isFalse);
    expect(taps, 0);
    for (final s in ['Amount received', '212.27']) {
      expect(find.semantics.byPredicate((n) => n.label.contains(s) || n.value.contains(s)), findsNothing, reason: s);
    }
    expect(find.semantics.byLabel('Loading'), findsOneWidget);
    h.dispose();
  });
}
