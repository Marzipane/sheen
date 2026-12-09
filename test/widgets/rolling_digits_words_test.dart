import 'dart:ui' show BoxHeightStyle;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _style = TextStyle(fontSize: 18, height: 1);
const _en = 'Tue 27 Oct · 12:00 PM';
const _ar = 'الثلاثاء 27 أكتوبر · 12:00 م';

/// The paragraph of a text with words between its numbers.
Finder get _paragraph => find.descendant(of: find.byType(SheenRollingDigits), matching: find.byType(RichText)).first;

/// The paragraph's spans with their text, in order, and whether each draws clear (a run under its rolling slots).
List<(String, bool)> _spans(WidgetTester t) {
  final spans = <(String, bool)>[];
  t.widget<RichText>(_paragraph).text.visitChildren((span) {
    if (span is TextSpan && span.text != null) spans.add((span.text!, span.style?.color?.a == 0));
    return true;
  });
  return spans;
}

/// The words of the paragraph: the spans it draws.
List<String> _words(WidgetTester t) => [
  for (final (text, clear) in _spans(t))
    if (!clear) text,
];

/// The characters of the rolling slots, in the order of the text.
List<String> _slotChars(WidgetTester t) => [
  for (final e
      in find
          .descendant(of: find.byType(SheenRollingDigits), matching: find.byWidgetPredicate((w) => w is Text))
          .evaluate())
    if ((e.widget as Text).data case final s?) s,
];

/// Run [i] of the text, counted from its end.
Finder _run(int i) => find.byKey(ValueKey('run-$i'));

void main() {
  group('SheenRollingDigits.hasWords', () {
    test('a date and a time has words between its numbers; a price, a time or a count has none', () {
      expect(SheenRollingDigits.hasWords(_en), isTrue);
      expect(SheenRollingDigits.hasWords(_ar), isTrue);
      for (final number in ['€ 1,240', 'USD 2,770.80', '2,770.80 ر.س', '12:48', '3', 'Free']) {
        expect(SheenRollingDigits.hasWords(number), isFalse, reason: number);
      }
    });
  });

  group('SheenRollingDigits with words between its numbers', () {
    for (final (text, direction, words) in [
      (_en, TextDirection.ltr, ['Tue ', ' Oct · ', ' PM']),
      (_ar, TextDirection.rtl, ['الثلاثاء ', ' أكتوبر · ', ' م']),
    ]) {
      testWidgets('keeps every word run whole and rolls only the digit runs (${direction.name})', (t) async {
        final handle = t.ensureSemantics();
        await t.pumpWidget(host(SheenRollingDigits(text, style: _style), direction: direction));
        expect(t.takeException(), isNull);
        // one paragraph of the whole text in the page's direction, its words whole and drawn, its runs of digits clear
        expect(t.widget<RichText>(_paragraph).text.toPlainText(), text);
        expect(_words(t), words);
        expect(_spans(t).where((s) => s.$2).map((s) => s.$1), ['27', '12:00']);
        expect(t.renderObject<RenderParagraph>(_paragraph).textDirection, direction);
        // the runs of digits, each left to right, the separator inside its run
        expect(_slotChars(t), ['2', '7', '1', '2', ':', '0', '0']);
        // in the page's order: the day before the time in English, to the right of it in Arabic
        final day = t.getRect(_run(1)), time = t.getRect(_run(0));
        expect(day.left < time.left, direction == TextDirection.ltr);
        // each row of slots lies over its run in the paragraph, on the run's line
        final paragraph = t.renderObject<RenderParagraph>(_paragraph);
        final origin = t.getTopLeft(_paragraph);
        for (final (key, run) in [(1, '27'), (0, '12:00')]) {
          final start = text.indexOf(run);
          final box = paragraph
              .getBoxesForSelection(
                TextSelection(baseOffset: start, extentOffset: start + run.length),
                boxHeightStyle: BoxHeightStyle.max,
              )
              .single;
          expect(t.getRect(_run(key)), box.toRect().shift(origin), reason: run);
        }
        expect(find.bySemanticsLabel(text), findsOneWidget);
        handle.dispose();
      });
    }

    testWidgets('a changed digit rolls in its run; the words stay as they are', (t) async {
      await t.pumpWidget(host(const SheenRollingDigits(_en, style: _style)));
      await t.pumpWidget(host(const SheenRollingDigits('Tue 27 Oct · 12:30 PM', style: _style)));
      await t.pump(const Duration(milliseconds: 100));
      // mid-roll the tens of the minutes holds the old 0 leaving and the new 3 coming
      final tens = find.descendant(of: _run(0), matching: find.byKey(const ValueKey('slot-1')));
      final shown = t.widgetList<Text>(find.descendant(of: tens, matching: find.byType(Text))).map((w) => w.data);
      expect(shown, unorderedEquals(['0', '3']));
      expect(_words(t), ['Tue ', ' Oct · ', ' PM']);
      await t.pumpAndSettle();
      expect(t.widgetList<Text>(find.descendant(of: tens, matching: find.byType(Text))).map((w) => w.data), ['3']);
    });

    for (final direction in TextDirection.values) {
      testWidgets('at the largest text it wraps at its spaces, up to maxLines, with no error (${direction.name})', (
        t,
      ) async {
        final text = direction == TextDirection.ltr ? _en : _ar;
        await t.pumpWidget(
          host(
            SizedBox(width: 200, child: SheenRollingDigits(text, style: _style)),
            direction: direction,
            textScale: 3.1,
          ),
        );
        expect(t.takeException(), isNull);
        const line = 18 * 3.1;
        expect(t.getSize(_paragraph).height, greaterThan(line * 1.5));
        // a run the line keeps whole rolls over its box; the paragraph draws the rest
        for (final r in [0, 1]) {
          if (_run(r).evaluate().isEmpty) continue;
          expect(t.getRect(_run(r)).right, lessThanOrEqualTo(t.getRect(_paragraph).right + .5));
        }
        await t.pumpWidget(
          host(
            SizedBox(width: 200, child: SheenRollingDigits(text, style: _style, maxLines: 2)),
            direction: direction,
            textScale: 3.1,
          ),
        );
        expect(t.takeException(), isNull);
        expect(t.getSize(_paragraph).height, lessThanOrEqualTo(line * 2 + .5));
        expect(t.widget<RichText>(_paragraph).overflow, TextOverflow.ellipsis);
      });
    }
  });

  group('SheenRollingDigits with one number', () {
    testWidgets('rolls as before: the words around it whole, each digit in a slot of its own', (t) async {
      await t.pumpWidget(host(const SheenRollingDigits('USD 2,770.80', style: _style)));
      expect(find.text('USD '), findsOneWidget);
      expect(find.text('7'), findsNWidgets(2));
      expect(_run(0), findsNothing);
      await t.pumpWidget(host(const SheenRollingDigits('12:48', style: _style)));
      expect(find.text(':'), findsOneWidget);
      expect(find.text('12:48'), findsNothing);
    });
  });

  group('SheenActionBar with a figure of words', () {
    for (final direction in TextDirection.values) {
      testWidgets('sets it 16 bold on up to two lines, the caption under it, in a bar 72 high (${direction.name})', (
        t,
      ) async {
        final ltr = direction == TextDirection.ltr;
        await t.pumpWidget(
          host(
            SizedBox(
              width: 340,
              child: SheenActionBar(
                value: ltr ? _en : _ar,
                caption: ltr ? 'Weekly · 3 h · 2 pros' : 'أسبوعي · 3 ساعات',
                actionLabel: ltr ? 'Continue' : 'متابعة',
                onAction: () {},
              ),
            ),
            direction: direction,
          ),
        );
        expect(t.takeException(), isNull);
        final figure = t.widget<SheenRollingDigits>(find.byType(SheenRollingDigits));
        expect(figure.style.fontSize, 16);
        expect(figure.style.fontWeight, SheenWeight.bold);
        expect(figure.maxLines, 2);
        expect(find.ancestor(of: find.byType(SheenRollingDigits), matching: find.byType(FittedBox)), findsNothing);
        // the test font sets every glyph a square, so the slot takes two lines of 20
        final paragraph = t.renderObject<RenderParagraph>(_paragraph);
        expect(paragraph.size.height, 40);
        expect(t.getSize(find.byType(SheenActionBar)).height, 72);
        final caption = t.getRect(find.text(ltr ? 'Weekly · 3 h · 2 pros' : 'أسبوعي · 3 ساعات'));
        expect(caption.top, greaterThanOrEqualTo(t.getRect(_paragraph).bottom));
      });
    }

    testWidgets('a figure of one number keeps 18 on one line, scaled down when long', (t) async {
      await t.pumpWidget(
        host(
          SizedBox(
            width: 340,
            child: SheenActionBar(value: '€ 1,240', actionLabel: 'Book', onAction: () {}),
          ),
        ),
      );
      final figure = t.widget<SheenRollingDigits>(find.byType(SheenRollingDigits));
      expect(figure.style.fontSize, 18);
      expect(figure.maxLines, isNull);
      expect(find.ancestor(of: find.byType(SheenRollingDigits), matching: find.byType(FittedBox)), findsOneWidget);
    });
  });
}
