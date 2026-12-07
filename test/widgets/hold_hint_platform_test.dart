import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _hold = Duration(seconds: 2);

const _label = 'Hold to delete';

final _button = find.byType(SheenPrimaryButton);

/// The platforms whose screen reader offers no long-press action.
const _noLongPressAction = TargetPlatformVariant(<TargetPlatform>{
  TargetPlatform.iOS,
  TargetPlatform.macOS,
  TargetPlatform.linux,
  TargetPlatform.windows,
  TargetPlatform.fuchsia,
});

/// The node the button's pressable makes, around its press target.
SemanticsNode _node(WidgetTester t) =>
    t.getSemantics(find.descendant(of: _button, matching: find.byType(SheenPressable)));

void main() {
  group('SheenPrimaryButton.hold, the screen-reader hint per platform', () {
    testWidgets(
      'TalkBack: the long-press action carries the few words, and no hint is read after the label',
      (t) async {
        final handle = t.ensureSemantics();
        await t.pumpWidget(host(SheenPrimaryButton.hold(label: _label, holdDuration: _hold, onHeld: () {})));
        final node = _node(t);
        expect(node.getSemanticsData().hasAction(SemanticsAction.longPress), isTrue);
        expect(node.hintOverrides?.onLongPressHint, 'confirm');
        expect(node.hint, isEmpty);
        handle.dispose();
      },
      variant: TargetPlatformVariant.only(TargetPlatform.android),
    );

    testWidgets(
      'with no long-press action, the hint after the label is a whole sentence that says how to act',
      (t) async {
        final handle = t.ensureSemantics();
        await t.pumpWidget(host(SheenPrimaryButton.hold(label: _label, holdDuration: _hold, onHeld: () {})));
        expect(_node(t).hint, 'Double-tap and hold to confirm');
        handle.dispose();
      },
      variant: _noLongPressAction,
    );

    testWidgets(
      'an app gives its own sentence through SheenStrings.holdInstruction',
      (t) async {
        final handle = t.ensureSemantics();
        const arabic = 'انقر مرتين مع الاستمرار للتأكيد';
        await t.pumpWidget(
          host(
            SheenPrimaryButton.hold(label: _label, holdDuration: _hold, onHeld: () {}),
            strings: const SheenStrings(holdInstruction: arabic),
            direction: TextDirection.rtl,
          ),
        );
        expect(_node(t).hint, arabic);
        handle.dispose();
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );

    testWidgets('the default constructor reads no hint on any platform', (t) async {
      final handle = t.ensureSemantics();
      await t.pumpWidget(host(SheenPrimaryButton(label: 'Continue', onPressed: () {})));
      expect(_node(t).hint, isEmpty);
      expect(_node(t).hintOverrides, isNull);
      handle.dispose();
    }, variant: TargetPlatformVariant.all());
  });

  group('SheenStrings.holdInstruction', () {
    test('defaults to English and takes part in copyWith and ==', () {
      expect(const SheenStrings().holdInstruction, 'Double-tap and hold to confirm');
      expect(const SheenStrings().copyWith(holdInstruction: 'Press and hold').holdInstruction, 'Press and hold');
      expect(const SheenStrings().copyWith(done: 'OK').holdInstruction, 'Double-tap and hold to confirm');
      expect(const SheenStrings(holdInstruction: 'Press and hold'), isNot(const SheenStrings()));
      expect(const SheenStrings(holdInstruction: 'Press and hold').hashCode, isNot(const SheenStrings().hashCode));
      expect(
        const SheenStrings(holdInstruction: 'Press and hold'),
        const SheenStrings().copyWith(holdInstruction: 'Press and hold'),
      );
    });
  });

  group('SheenPressable.longPressInstruction', () {
    Widget pressable({String? instruction}) => host(
      SheenPressable(
        onTap: null,
        onLongPress: () {},
        holdDuration: _hold,
        longPressHint: 'delete',
        longPressInstruction: instruction,
        semanticLabel: 'Item',
        child: const SizedBox(width: 100, height: 50),
      ),
    );

    testWidgets('with no long-press action, the sentence is the hint; null keeps longPressHint there', (t) async {
      final handle = t.ensureSemantics();
      await t.pumpWidget(pressable(instruction: 'Double-tap and hold to delete'));
      expect(t.getSemantics(find.byType(SheenPressable)).hint, 'Double-tap and hold to delete');
      await t.pumpWidget(pressable());
      expect(t.getSemantics(find.byType(SheenPressable)).hint, 'delete');
      handle.dispose();
    }, variant: _noLongPressAction);

    testWidgets(
      'TalkBack reads longPressHint with its action and not the sentence',
      (t) async {
        final handle = t.ensureSemantics();
        await t.pumpWidget(pressable(instruction: 'Double-tap and hold to delete'));
        final node = t.getSemantics(find.byType(SheenPressable));
        expect(node.hint, isEmpty);
        expect(node.hintOverrides?.onLongPressHint, 'delete');
        handle.dispose();
      },
      variant: TargetPlatformVariant.only(TargetPlatform.android),
    );
  });
}
