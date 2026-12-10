import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';
import 'package:sheen/social.dart';

import '../helpers.dart';

/// The largest text scale the tests take, as the other largest-text tests do.
const double _largest = 3.1;

Widget _chat(Widget bubble, {TextDirection direction = TextDirection.ltr, double textScale = 1}) => host(
  SizedBox(width: 400, child: bubble),
  direction: direction,
  textScale: textScale,
);

/// A screen tall enough for the largest text.
void _tall(WidgetTester t) {
  t.view.physicalSize = const Size(800, 1600);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

void main() {
  for (final look in SheenChatBubbleLook.values) {
    for (final dir in TextDirection.values) {
      for (final scale in [1.0, _largest]) {
        final name = '${look.name}, ${dir.name}, text scale $scale';

        testWidgets('with a time, the message\'s one node carries the long press, and a screen reader\'s long press '
            'calls onHold ($name)', (t) async {
          _tall(t);
          final h = t.ensureSemantics();
          var held = 0;
          await t.pumpWidget(
            _chat(
              SheenChatBubble(look: look, text: 'see you soon', time: '9:02 AM', onHold: () => held++),
              direction: dir,
              textScale: scale,
            ),
          );
          final node = t.getSemantics(find.text('see you soon'));
          final data = node.getSemanticsData();
          expect(data.label, contains('see you soon'));
          expect(data.label, contains('9:02 AM'));
          expect(data.hasAction(SemanticsAction.longPress), isTrue);
          // the time's text sits in the same node
          expect(t.getSemantics(find.text('9:02 AM')), same(node));
          t.binding.pipelineOwner.semanticsOwner!.performAction(node.id, SemanticsAction.longPress);
          await t.pump();
          expect(held, 1);
          expect(t.takeException(), isNull);
          h.dispose();
        });
      }
    }

    testWidgets('with a time and onReact alone, the long press on the message opens the reactions (${look.name})', (
      t,
    ) async {
      final h = t.ensureSemantics();
      final reacted = <Rect>[];
      await t.pumpWidget(_chat(SheenChatBubble(look: look, text: 'hello', time: '9:02 AM', onReact: reacted.add)));
      final node = t.getSemantics(find.text('hello'));
      expect(node.getSemanticsData().hasAction(SemanticsAction.longPress), isTrue);
      t.binding.pipelineOwner.semanticsOwner!.performAction(node.id, SemanticsAction.longPress);
      await t.pump();
      expect(reacted, hasLength(1));
      h.dispose();
    });

    testWidgets('inside a SheenSkeletonScope the ${look.name} bubble takes no long press, double tap or react tap, and '
        'says nothing', (t) async {
      final h = t.ensureSemantics();
      var held = 0, liked = 0, reacted = 0;
      await t.pumpWidget(
        host(
          SheenSkeletonScope(
            label: 'Loading',
            child: SizedBox(
              width: 400,
              child: SheenChatBubble(
                look: look,
                text: 'see you soon',
                time: '9:02 AM',
                onHold: () => held++,
                onDoubleTap: () => liked++,
                onReact: (_) => reacted++,
              ),
            ),
          ),
        ),
      );
      final bubble = find.byType(SheenChatBubble);
      await t.longPress(bubble, warnIfMissed: false);
      await t.tap(bubble, warnIfMissed: false);
      await t.pump(const Duration(milliseconds: 50));
      await t.tap(bubble, warnIfMissed: false);
      await t.pump(const Duration(seconds: 1));
      // the react button's place, beside the bubble at its end
      final react = find.descendant(of: bubble, matching: find.byType(SheenPressable));
      expect(react, findsOneWidget);
      await t.tap(react, warnIfMissed: false);
      await t.pump();
      expect([held, liked, reacted], [0, 0, 0]);
      expect(find.bySemanticsLabel(RegExp('see you soon')), findsNothing);
      expect(find.bySemanticsLabel('Loading'), findsOneWidget);
      // the react button is a round block in its room
      expect(find.descendant(of: react, matching: find.byKey(const ValueKey('sheen-skeleton-block'))), findsOneWidget);
      h.dispose();
    });

    testWidgets('outside a scope the ${look.name} bubble still takes its double tap and react tap', (t) async {
      var liked = 0, reacted = 0;
      await t.pumpWidget(
        _chat(SheenChatBubble(look: look, text: 'hello', onDoubleTap: () => liked++, onReact: (_) => reacted++)),
      );
      await t.tap(find.text('hello'));
      await t.pump(const Duration(milliseconds: 50));
      await t.tap(find.text('hello'));
      await t.pump(const Duration(seconds: 1));
      await t.tap(find.byType(SheenPressable));
      await t.pump();
      expect([liked, reacted], [1, 1]);
    });
  }

  for (final dir in TextDirection.values) {
    for (final scale in [1.0, _largest]) {
      testWidgets('a round bubble in an IntrinsicWidth keeps its text on the lines it takes alone (${dir.name}, text '
          'scale $scale)', (t) async {
        _tall(t);
        const text = 'on my way';
        await t.pumpWidget(
          _chat(
            const SheenChatBubble(look: SheenChatBubbleLook.round, text: text, time: '9:02 AM'),
            direction: dir,
            textScale: scale,
          ),
        );
        final alone = t.getSize(find.text(text));
        await t.pumpWidget(
          _chat(
            // loose, so the IntrinsicWidth sizes the bubble to its intrinsic width
            const Align(
              alignment: AlignmentDirectional.topStart,
              child: IntrinsicWidth(
                child: SheenChatBubble(look: SheenChatBubbleLook.round, text: text, time: '9:02 AM'),
              ),
            ),
            direction: dir,
            textScale: scale,
          ),
        );
        expect(t.getSize(find.text(text)), alone);
        expect(t.takeException(), isNull);
      });
    }
  }
}
