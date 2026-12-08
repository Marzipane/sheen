import 'package:flutter/gestures.dart' show kLongPressTimeout, kPressTimeout;
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// The hold of the tests: any length works, since the app passes its own.
const _hold = Duration(seconds: 2);

/// A step shorter than any hold, to stop just before one ends.
const _tick = Duration(milliseconds: 1);

/// The deal fill of sheen's web pages (`--sheen-deal-fill`) in light: the fill of a danger button.
const _dealLight = Color(0xFFC62828);

const _white = Color(0xFFFFFFFF);

const _label = 'Hold to delete';

final _button = find.byType(SheenPrimaryButton);

/// The shapes the primary button paints in [SheenColors.pressedOverlay] while pressed.
final _overlay = find.descendant(
  of: _button,
  matching: find.byWidgetPredicate(
    (w) =>
        w is DecoratedBox &&
        w.decoration is ShapeDecoration &&
        (w.decoration as ShapeDecoration).color == SheenColors.pressedOverlay,
  ),
);

/// The node the button's pressable makes, around its press target.
SemanticsNode _node(WidgetTester t) =>
    t.getSemantics(find.descendant(of: _button, matching: find.byType(SheenPressable)));

SheenGlass _glassOf(WidgetTester t) =>
    t.widget<SheenGlass>(find.descendant(of: _button, matching: find.byType(SheenGlass)));

/// The pressable's own dimming and scale, the outermost of each under it.
double _pressOpacity(WidgetTester t) =>
    t.widget<Opacity>(find.descendant(of: find.byType(SheenPressable), matching: find.byType(Opacity)).first).opacity;

double _pressScale(WidgetTester t) => t
    .widget<Transform>(find.descendant(of: find.byType(SheenPressable), matching: find.byType(Transform)).first)
    .transform
    .storage[0];

void main() {
  group('SheenPrimaryButton.hold', () {
    testWidgets('a full hold fires onHeld once, even when the finger stays down three times the duration', (t) async {
      var held = 0;
      await t.pumpWidget(host(SheenPrimaryButton.hold(label: _label, holdDuration: _hold, onHeld: () => held++)));
      final finger = await t.startGesture(t.getCenter(_button));
      await t.pump(kPressTimeout);
      expect(_overlay, findsOneWidget, reason: 'the pressed shade shows while the finger is down');
      await t.pump(_hold - kPressTimeout - _tick);
      expect(held, 0);
      await t.pump(_tick);
      expect(held, 1);
      expect(_overlay, findsNothing, reason: 'the press ends when the hold fires');
      await t.pump(_hold * 2);
      expect(held, 1);
      await finger.up();
      await t.pumpAndSettle();
      expect(held, 1);
    });

    testWidgets('a release just under the duration fires nothing, and a plain tap fires nothing', (t) async {
      var held = 0;
      await t.pumpWidget(host(SheenPrimaryButton.hold(label: _label, holdDuration: _hold, onHeld: () => held++)));
      final finger = await t.startGesture(t.getCenter(_button));
      await t.pump(_hold - _tick);
      await finger.up();
      await t.pump(_hold * 2);
      expect(held, 0);
      expect(_overlay, findsNothing);
      await t.tap(_button);
      await t.pump(_hold * 2);
      await t.pumpAndSettle();
      expect(held, 0);
    });

    testWidgets('a drag off the button before the duration cancels the hold', (t) async {
      var held = 0;
      await t.pumpWidget(
        host(
          Center(
            child: SheenPrimaryButton.hold(label: _label, holdDuration: _hold, onHeld: () => held++),
          ),
        ),
      );
      final finger = await t.startGesture(t.getCenter(_button));
      await t.pump(kPressTimeout);
      expect(_overlay, findsOneWidget);
      await finger.moveBy(const Offset(0, 120));
      await t.pump();
      expect(t.getRect(_button).contains(t.getCenter(_button) + const Offset(0, 120)), isFalse);
      await t.pump(_hold * 2);
      expect(held, 0);
      expect(_overlay, findsNothing);
      await finger.up();
      await t.pumpAndSettle();
      expect(held, 0);
    });

    testWidgets('a scroll that takes the pointer cancels the hold', (t) async {
      var held = 0;
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await t.pumpWidget(
        host(
          SizedBox(
            width: 400,
            height: 400,
            child: ListView(
              controller: scroll,
              children: [
                const SizedBox(height: 100),
                Center(
                  child: SheenPrimaryButton.hold(label: _label, holdDuration: _hold, onHeld: () => held++),
                ),
                const SizedBox(height: 1000),
              ],
            ),
          ),
        ),
      );
      final finger = await t.startGesture(t.getCenter(_button));
      for (var i = 0; i < 6; i++) {
        await finger.moveBy(const Offset(0, -10));
        await t.pump(const Duration(milliseconds: 16));
      }
      expect(scroll.offset, greaterThan(0), reason: 'the list took the pointer');
      await t.pump(_hold * 2);
      expect(held, 0);
      expect(_overlay, findsNothing);
      await finger.up();
      await t.pumpAndSettle();
      expect(held, 0);
    });

    testWidgets('a screen reader gets a long-press action with the hint and no tap action; the action fires at once', (
      t,
    ) async {
      final handle = t.ensureSemantics();
      var held = 0;
      await t.pumpWidget(host(SheenPrimaryButton.hold(label: _label, holdDuration: _hold, onHeld: () => held++)));
      final node = _node(t);
      final data = node.getSemanticsData();
      expect(node.label, _label);
      expect(data.hasAction(SemanticsAction.longPress), isTrue);
      expect(data.hasAction(SemanticsAction.tap), isFalse);
      expect(data.flagsCollection.isButton, isTrue);
      // TalkBack reads the action as "Double-tap and hold to confirm"; the hint is not read a second time
      expect(node.hintOverrides?.onLongPressHint, 'confirm');
      expect(node.hint, isEmpty);
      t.semantics.performAction(find.semantics.byLabel(_label), SemanticsAction.longPress);
      await t.pump();
      expect(held, 1);
      handle.dispose();
    });

    testWidgets(
      'VoiceOver, with no long-press action, reads a whole sentence as the hint after the label',
      (t) async {
        final handle = t.ensureSemantics();
        await t.pumpWidget(host(SheenPrimaryButton.hold(label: _label, holdDuration: _hold, onHeld: () {})));
        expect(_node(t).hint, 'Double-tap and hold to confirm');
        handle.dispose();
      },
      variant: const TargetPlatformVariant(<TargetPlatform>{TargetPlatform.iOS, TargetPlatform.macOS}),
    );

    testWidgets('the hint comes from SheenStrings.holdHint, so an app gives its own words', (t) async {
      final handle = t.ensureSemantics();
      expect(const SheenStrings().holdHint, 'confirm');
      expect(const SheenStrings().copyWith(holdHint: 'delete').holdHint, 'delete');
      expect(const SheenStrings(holdHint: 'delete'), isNot(const SheenStrings()));
      await t.pumpWidget(
        host(
          SheenPrimaryButton.hold(label: _label, holdDuration: _hold, onHeld: () {}),
          strings: const SheenStrings(holdHint: 'حذف'),
        ),
      );
      expect(_node(t).hintOverrides?.onLongPressHint, 'حذف');
      handle.dispose();
    });

    testWidgets('RTL with an Arabic label: the hold fires and the layout mirrors as the plain button does', (t) async {
      const arabic = 'اضغط مطولًا للحذف';
      var held = 0;
      Future<(Rect, Rect, Size)> layout(Widget button) async {
        await t.pumpWidget(host(Center(child: button), direction: TextDirection.rtl));
        return (
          t.getRect(find.descendant(of: _button, matching: find.byType(SheenIcon))),
          t.getRect(find.text(arabic)),
          t.getSize(_button),
        );
      }

      final plain = await layout(SheenPrimaryButton(label: arabic, icon: SheenIcons.trash, onPressed: () {}));
      final hold = await layout(
        SheenPrimaryButton.hold(label: arabic, icon: SheenIcons.trash, holdDuration: _hold, onHeld: () => held++),
      );
      expect(hold.$1.center.dx, greaterThan(hold.$2.center.dx), reason: 'the icon sits at the start, on the right');
      expect(hold, plain);
      final finger = await t.startGesture(t.getCenter(_button));
      await t.pump(_hold);
      expect(held, 1);
      await finger.up();
      await t.pumpAndSettle();
    });

    testWidgets('Reduce Motion: the button dims while held instead of scaling, and the hold still fires', (t) async {
      var held = 0;
      await t.pumpWidget(
        host(SheenPrimaryButton.hold(label: _label, holdDuration: _hold, onHeld: () => held++), reduceMotion: true),
      );
      final finger = await t.startGesture(t.getCenter(_button));
      await t.pump(kPressTimeout * 2);
      expect(_pressScale(t), closeTo(1, 1e-3));
      expect(_pressOpacity(t), lessThan(1));
      expect(_overlay, findsOneWidget);
      await t.pump(_hold);
      expect(held, 1);
      expect(_pressOpacity(t), 1, reason: 'the dimming ends when the hold fires');
      await finger.up();
      await t.pumpAndSettle();
      expect(held, 1);
    });

    testWidgets('onHeld null: dimmed, no screen-reader action, no pressed shade', (t) async {
      final handle = t.ensureSemantics();
      await t.pumpWidget(host(const SheenPrimaryButton.hold(label: _label, holdDuration: _hold, onHeld: null)));
      final dim = t.widget<Opacity>(find.descendant(of: _button, matching: find.byType(Opacity)).first);
      expect(dim.opacity, SheenOpacity.disabled);
      final data = _node(t).getSemanticsData();
      expect(data.hasAction(SemanticsAction.longPress), isFalse);
      expect(data.hasAction(SemanticsAction.tap), isFalse);
      final finger = await t.startGesture(t.getCenter(_button));
      await t.pump(kPressTimeout);
      expect(_overlay, findsNothing);
      await finger.up();
      await t.pumpAndSettle();
      handle.dispose();
    });

    testWidgets('loading: the hold fires nothing and the button keeps its full colour', (t) async {
      final handle = t.ensureSemantics();
      var held = 0;
      await t.pumpWidget(
        host(SheenPrimaryButton.hold(label: _label, holdDuration: _hold, loading: true, onHeld: () => held++)),
      );
      expect(find.byType(SheenSpinner), findsOneWidget);
      final dim = t.widget<Opacity>(find.descendant(of: _button, matching: find.byType(Opacity)).first);
      expect(dim.opacity, 1);
      expect(_node(t).getSemanticsData().hasAction(SemanticsAction.longPress), isFalse);
      final finger = await t.startGesture(t.getCenter(_button));
      await t.pump(_hold * 2);
      expect(held, 0);
      expect(_overlay, findsNothing);
      await finger.up();
      // the loading spinner turns for ever, so no pumpAndSettle here
      await t.pump(kPressTimeout);
      handle.dispose();
    });

    testWidgets('danger tone: the deal red and a white label in both variants, both sizes, both label lines', (
      t,
    ) async {
      for (final variant in SheenPrimaryVariant.values) {
        for (final size in SheenButtonSize.values) {
          for (final lines in SheenLabelLines.values) {
            final reason = '$variant $size $lines';
            await t.pumpWidget(
              host(
                SheenPrimaryButton(
                  label: _label,
                  subLabel: '3 items',
                  icon: SheenIcons.trash,
                  tone: SheenTone.danger,
                  variant: variant,
                  size: size,
                  labelLines: lines,
                  onPressed: () {},
                ),
              ),
            );
            final plainStyle = _glassOf(t).style;
            final plainSize = t.getSize(_button);
            var held = 0;
            await t.pumpWidget(
              host(
                SheenPrimaryButton.hold(
                  label: _label,
                  subLabel: '3 items',
                  icon: SheenIcons.trash,
                  tone: SheenTone.danger,
                  variant: variant,
                  size: size,
                  labelLines: lines,
                  holdDuration: _hold,
                  onHeld: () => held++,
                ),
              ),
            );
            expect(_glassOf(t).style, plainStyle, reason: reason);
            expect(_glassOf(t).style!.tint, _dealLight, reason: reason);
            expect(t.widget<Text>(find.text(_label)).style!.color, _white, reason: reason);
            expect(t.getSize(_button), plainSize, reason: reason);
            final finger = await t.startGesture(t.getCenter(_button));
            await t.pump(kPressTimeout);
            expect(_overlay, findsOneWidget, reason: reason);
            await t.pump(_hold);
            expect(held, 1, reason: reason);
            await finger.up();
            await t.pumpAndSettle();
          }
        }
      }
    });

    testWidgets('a hold of zero asserts', (t) async {
      await t.pumpWidget(host(SheenPrimaryButton.hold(label: _label, holdDuration: Duration.zero, onHeld: () {})));
      expect(t.takeException(), isA<AssertionError>());
    });

    testWidgets('the default constructor is unchanged: a tap action, no long-press action, no hint', (t) async {
      final handle = t.ensureSemantics();
      var taps = 0;
      final button = SheenPrimaryButton(label: 'Continue', onPressed: () => taps++);
      expect(button.onHeld, isNull);
      expect(button.holdDuration, isNull);
      await t.pumpWidget(host(button));
      final node = _node(t);
      final data = node.getSemanticsData();
      expect(data.hasAction(SemanticsAction.tap), isTrue);
      expect(data.hasAction(SemanticsAction.longPress), isFalse);
      expect(node.hintOverrides, isNull);
      expect(node.hint, isEmpty);
      await t.tap(_button);
      await t.pump();
      expect(taps, 1);
      handle.dispose();
    });
  });

  group('SheenPressable.holdDuration', () {
    testWidgets('onLongPress waits for holdDuration; null keeps Flutter\'s long-press time', (t) async {
      var long = 0;
      Future<void> press(Duration down) async {
        final finger = await t.startGesture(t.getCenter(find.byType(SheenPressable)));
        await t.pump(down);
        await finger.up();
        await t.pumpAndSettle();
      }

      await t.pumpWidget(
        host(
          SheenPressable(
            onTap: null,
            onLongPress: () => long++,
            holdDuration: _hold,
            child: const SizedBox(width: 100, height: 50),
          ),
        ),
      );
      await press(kLongPressTimeout * 2);
      expect(long, 0);
      await press(_hold);
      expect(long, 1);
      await t.pumpWidget(
        host(SheenPressable(onTap: null, onLongPress: () => long++, child: const SizedBox(width: 100, height: 50))),
      );
      await press(kLongPressTimeout);
      expect(long, 2);
    });

    testWidgets('with onTap too, a tap still taps and the screen reader gets both actions', (t) async {
      final handle = t.ensureSemantics();
      var taps = 0, long = 0;
      await t.pumpWidget(
        host(
          SheenPressable(
            onTap: () => taps++,
            onLongPress: () => long++,
            holdDuration: _hold,
            longPressHint: 'delete',
            semanticLabel: 'Item',
            child: const SizedBox(width: 100, height: 50),
          ),
        ),
      );
      await t.tap(find.byType(SheenPressable));
      await t.pumpAndSettle();
      expect((taps, long), (1, 0));
      final node = t.getSemantics(find.byType(SheenPressable));
      expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
      expect(node.getSemanticsData().hasAction(SemanticsAction.longPress), isTrue);
      expect(node.hintOverrides?.onLongPressHint, 'delete');
      final finger = await t.startGesture(t.getCenter(find.byType(SheenPressable)));
      await t.pump(_hold);
      await finger.up();
      await t.pumpAndSettle();
      expect((taps, long), (1, 1));
      handle.dispose();
    });
  });
}
