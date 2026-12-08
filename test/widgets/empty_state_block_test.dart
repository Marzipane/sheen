import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

// The test font sets every glyph as a square of its size, so a figure zero of the 15-point message is 15 wide.

const _title = 'No visits yet';
const _short = 'Book a clean.';
const _long =
    'Book a clean and it shows here, with its time, its address and the people who come, until the day after it.';

Widget _state({double width = 600, String message = _long, bool compact = false, SheenTone? tone}) => SizedBox(
  width: width,
  child: SheenEmptyState(icon: SheenIcons.calendar, title: _title, message: message, compact: compact, tone: tone),
);

TextStyle _style(WidgetTester t, String text) => t.widget<Text>(find.text(text)).style!;

void main() {
  group('SheenEmptyState, full form: the 72-point circle over a centred title and message', () {
    testWidgets('a 25-point glyph in the 72-point circle, glass or toned', (t) async {
      for (final tone in [null, SheenTone.danger]) {
        await t.pumpWidget(host(_state(tone: tone)));
        expect(t.widget<SheenIcon>(find.byType(SheenIcon)).size, 25, reason: '$tone');
        final circle = tone == null ? find.byType(SheenGlass) : find.byKey(const ValueKey('sheen-empty-disc'));
        expect(t.getSize(circle), const Size.square(72), reason: '$tone');
      }
    });

    testWidgets('the title in SheenType.title (22, 1.2, bold), 16 under the circle', (t) async {
      await t.pumpWidget(host(_state()));
      final style = _style(t, _title);
      final title = SheenType.standard.title;
      expect(style.fontSize, title.fontSize);
      expect(style.height, title.height);
      expect(style.fontWeight, title.fontWeight);
      expect(t.getRect(find.text(_title)).height, moreOrLessEquals(22 * 1.2, epsilon: .5));
      expect(t.getRect(find.text(_title)).top - t.getRect(find.byType(SheenGlass)).bottom, 16);
    });

    testWidgets('the message in SheenType.subhead (15, 1.3), 10 under the title', (t) async {
      await t.pumpWidget(host(_state(message: _short)));
      final style = _style(t, _short);
      expect(style.fontSize, 15);
      expect(style.height, 1.3);
      expect(t.getRect(find.text(_short)).height, moreOrLessEquals(15 * 1.3, epsilon: .5));
      expect(t.getRect(find.text(_short)).top - t.getRect(find.text(_title)).bottom, moreOrLessEquals(10));
    });

    testWidgets('the message sets at most 34 figure zeros wide, centred; a short one keeps its own width', (t) async {
      await t.pumpWidget(host(_state()));
      final state = t.getRect(find.byType(SheenEmptyState));
      final message = t.getRect(find.text(_long));
      expect(state.width, 600);
      expect(message.width, moreOrLessEquals(34 * 15));
      expect(message.center.dx, moreOrLessEquals(state.center.dx));

      await t.pumpWidget(host(_state(message: _short)));
      expect(t.getRect(find.text(_short)).width, lessThan(34 * 15));

      await t.pumpWidget(host(_state(width: 300)));
      expect(t.getRect(find.text(_long)).width, 300, reason: 'a narrower room caps it first');
    });

    testWidgets('the cap follows the text size, as the ch unit does', (t) async {
      await t.pumpWidget(host(_state(width: 780), textScale: 1.3));
      expect(t.getRect(find.text(_long)).width, moreOrLessEquals(34 * 15 * 1.3));
    });

    for (final dir in TextDirection.values) {
      testWidgets('the block centres in its room ($dir)', (t) async {
        await t.pumpWidget(host(_state(), direction: dir));
        final state = t.getRect(find.byType(SheenEmptyState));
        for (final f in [find.byType(SheenGlass), find.text(_title), find.text(_long)]) {
          expect(t.getRect(f).center.dx, moreOrLessEquals(state.center.dx));
        }
      });
    }
  });

  group('SheenEmptyState, compact form', () {
    testWidgets('keeps its look: 24 in a 52 circle, a 15-point bold title 6 under it, the message 6 under that, '
        'with no cap', (t) async {
      await t.pumpWidget(host(_state(compact: true)));
      expect(t.widget<SheenIcon>(find.byType(SheenIcon)).size, 24);
      expect(t.getSize(find.byType(SheenGlass)), const Size.square(52));
      final title = _style(t, _title);
      expect(title.fontSize, 15);
      expect(title.fontWeight, FontWeight.w700);
      expect(t.getRect(find.text(_title)).top - t.getRect(find.byType(SheenGlass)).bottom, 6);
      expect(_style(t, _long).fontSize, 13);
      expect(t.getRect(find.text(_long)).top - t.getRect(find.text(_title)).bottom, moreOrLessEquals(6));
      expect(t.getRect(find.text(_long)).width, 600, reason: 'no cap');
    });
  });
}
