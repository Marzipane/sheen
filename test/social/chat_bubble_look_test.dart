import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';
import 'package:sheen/social.dart';

import '../helpers.dart';

const _block = ValueKey('sheen-skeleton-block');

const _long = 'A message that is long enough to wrap onto a second line in any bubble';

/// The nearest box with a decoration around [text]: the bubble's ground.
Finder _ground(String text) => find.ancestor(of: find.text(text), matching: find.byType(DecoratedBox)).first;

BoxDecoration _decoration(WidgetTester t, String text) =>
    t.widget<DecoratedBox>(_ground(text)).decoration as BoxDecoration;

const _box = ValueKey('chat');

Widget _chat(
  List<Widget> bubbles, {
  double width = 400,
  TextDirection direction = TextDirection.ltr,
  double textScale = 1,
  Brightness brightness = Brightness.light,
}) => host(
  SizedBox(
    key: _box,
    width: width,
    child: Column(children: bubbles),
  ),
  direction: direction,
  textScale: textScale,
  brightness: brightness,
);

/// A screen tall enough for three lines of the largest text.
void _tall(WidgetTester t) {
  t.view.physicalSize = const Size(800, 1600);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

void main() {
  for (final direction in TextDirection.values) {
    final rtl = direction == TextDirection.rtl;
    group('SheenChatBubbleLook.round (${direction.name})', () {
      testWidgets('corners 18 all round, 15-point text, theirs on the surface and mine on the accent', (t) async {
        await t.pumpWidget(
          _chat([
            const SheenChatBubble(look: SheenChatBubbleLook.round, text: 'theirs'),
            const SheenChatBubble(look: SheenChatBubbleLook.round, text: 'mine', mine: true),
          ], direction: direction),
        );
        final colors = t.element(find.text('theirs')).sheen.colors;
        for (final text in ['theirs', 'mine']) {
          expect(_decoration(t, text).borderRadius!.resolve(direction), BorderRadius.circular(18), reason: text);
          final style = t.widget<Text>(find.text(text)).style!;
          expect(style.fontSize, 15, reason: text);
          expect(style.height, 1.3, reason: text);
        }
        expect(_decoration(t, 'theirs').color, colors.surface);
        expect(t.widget<Text>(find.text('theirs')).style!.color, colors.text);
        expect(_decoration(t, 'mine').color, colors.accent);
        expect(t.widget<Text>(find.text('mine')).style!.color, colors.onAccent);
        // 13 at the sides and 9 above and below the text
        final ground = t.getRect(_ground('theirs')), text = t.getRect(find.text('theirs'));
        expect(text.top - ground.top, 9);
        expect(ground.bottom - text.bottom, 9);
        expect(rtl ? ground.right - text.right : text.left - ground.left, 13);
      });

      testWidgets('a bubble takes at most 80 % of the width it is given, theirs at the start and mine at the end', (
        t,
      ) async {
        for (final width in [400.0, 300.0]) {
          await t.pumpWidget(
            _chat(
              [
                const SheenChatBubble(look: SheenChatBubbleLook.round, text: _long),
                const SheenChatBubble(look: SheenChatBubbleLook.round, text: 'short', mine: true),
              ],
              width: width,
              direction: direction,
            ),
          );
          final box = t.getRect(find.byKey(_box));
          final theirs = t.getRect(_ground(_long)), mine = t.getRect(_ground('short'));
          expect(theirs.width, lessThanOrEqualTo(width * .8), reason: '$width');
          // the long text wraps close to the limit, so the limit is the 80 %, not the screen's 82 %
          expect(theirs.width, greaterThan(width * .8 - 40), reason: '$width');
          expect(rtl ? theirs.right : theirs.left, rtl ? box.right : box.left, reason: '$width');
          expect(rtl ? mine.left : mine.right, rtl ? box.left : box.right, reason: '$width');
        }
      });

      testWidgets('at the largest text the bubble keeps its 80 % and holds its time', (t) async {
        _tall(t);
        await t.pumpWidget(
          _chat(
            [const SheenChatBubble(look: SheenChatBubbleLook.round, text: _long, time: '9:02 AM')],
            direction: direction,
            textScale: 3.1,
          ),
        );
        final ground = t.getRect(_ground(_long));
        expect(ground.width, lessThanOrEqualTo(320));
        final time = t.getRect(find.text('9:02 AM'));
        expect(ground.contains(time.topLeft) && ground.contains(time.bottomRight - const Offset(.01, .01)), isTrue);
        expect(t.takeException(), isNull);
      });
    });

    group('SheenChatBubble.time (${direction.name})', () {
      for (final look in SheenChatBubbleLook.values) {
        testWidgets('sits inside the ${look.name} bubble, 2 under the text at its start, in 11 points', (t) async {
          await t.pumpWidget(
            _chat([
              SheenChatBubble(look: look, text: 'theirs here', time: '9:02 AM'),
              SheenChatBubble(look: look, text: 'mine here', mine: true, time: '9:04 AM'),
            ], direction: direction),
          );
          final colors = t.element(find.text('theirs here')).sheen.colors;
          for (final (text, time) in [('theirs here', '9:02 AM'), ('mine here', '9:04 AM')]) {
            final ground = t.getRect(_ground(text));
            final words = t.getRect(find.text(text)), stamp = t.getRect(find.text(time));
            expect(ground.contains(stamp.center), isTrue, reason: time);
            expect(stamp.top - words.bottom, 2, reason: time);
            expect(ground.bottom - stamp.bottom, 9, reason: time);
            expect(rtl ? ground.right - stamp.right : stamp.left - ground.left, 13, reason: time);
            final style = t.widget<Text>(find.text(time)).style!;
            expect(style.fontSize, 11, reason: time);
            expect(style.height, 1.3, reason: time);
          }
          // theirs at 70 % of the text colour; mine in the full colour on the accent, which reads at AA
          expect(t.widget<Text>(find.text('9:02 AM')).style!.color, colors.text.withValues(alpha: .7));
          expect(t.widget<Text>(find.text('9:04 AM')).style!.color, colors.onAccent);
        });
      }

      testWidgets('a screen reader hears the time after the message', (t) async {
        final semantics = t.ensureSemantics();
        await t.pumpWidget(
          _chat([
            const SheenChatBubble(look: SheenChatBubbleLook.round, text: 'theirs here', time: '9:02 AM'),
          ], direction: direction),
        );
        expect(find.bySemanticsLabel(RegExp('theirs here.*9:02 AM', dotAll: true)), findsOneWidget);
        semantics.dispose();
      });
    });
  }

  testWidgets('the default look is still the tail: corners 20 with a 6 tail, 17-point text, theirs muted', (t) async {
    await t.pumpWidget(_chat([const SheenChatBubble(text: 'theirs'), const SheenChatBubble(text: 'mine', mine: true)]));
    final colors = t.element(find.text('theirs')).sheen.colors;
    expect(
      _decoration(t, 'theirs').borderRadius!.resolve(TextDirection.ltr),
      const BorderRadius.only(
        topLeft: Radius.circular(20),
        topRight: Radius.circular(20),
        bottomLeft: Radius.circular(6),
        bottomRight: Radius.circular(20),
      ),
    );
    expect(_decoration(t, 'theirs').color, colors.surfaceMuted);
    expect(t.widget<Text>(find.text('theirs')).style!.fontSize, 17);
  });

  for (final look in SheenChatBubbleLook.values) {
    testWidgets('inside a SheenSkeletonScope the ${look.name} bubble keeps its ground; its text and time are blocks', (
      t,
    ) async {
      await t.pumpWidget(
        host(
          SheenSkeletonScope(
            label: 'Loading',
            child: SizedBox(
              width: 400,
              child: SheenChatBubble(look: look, text: 'theirs here', time: '9:02 AM'),
            ),
          ),
        ),
      );
      final colors = t.element(find.byType(SheenChatBubble)).sheen.colors;
      final blocks = find.descendant(of: find.byType(SheenChatBubble), matching: find.byKey(_block));
      expect(blocks, findsNWidgets(2));
      final ground = find.descendant(
        of: find.byType(SheenChatBubble),
        matching: find.byWidgetPredicate(
          (w) =>
              w is DecoratedBox &&
              w.decoration is BoxDecoration &&
              (w.decoration as BoxDecoration).color ==
                  (look == SheenChatBubbleLook.round ? colors.surface : colors.surfaceMuted),
        ),
      );
      expect(ground, findsOneWidget);
    });
  }
}
