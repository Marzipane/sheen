import 'dart:ui' show BoxHeightStyle;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _style = TextStyle(fontSize: 18, height: 1);
const _en = 'Tue 27 Oct · 12:00 PM';
const _ar = 'الثلاثاء 27 أكتوبر · 12:00 م';

/// The largest text scale the tests take, as the other largest-text tests do.
const double _largest = 3.1;

Finder get _paragraph => find.descendant(of: find.byType(SheenRollingDigits), matching: find.byType(RichText)).first;

/// Run [i] of the text, counted from its end.
Finder _run(int i) => find.byKey(ValueKey('run-$i'));

/// Whether the paragraph draws [run] clear, under its rolling slots.
bool _clear(WidgetTester t, String run) {
  var clear = false;
  t.widget<RichText>(_paragraph).text.visitChildren((span) {
    if (span is TextSpan && span.text == run) clear = span.style?.color?.a == 0;
    return true;
  });
  return clear;
}

/// Each row of slots lies over its run in the paragraph: run 1 is "27", run 0 "12:00".
void _expectOverRuns(WidgetTester t, String text, {String reason = ''}) {
  final paragraph = t.renderObject<RenderParagraph>(_paragraph);
  final origin = t.getTopLeft(_paragraph);
  for (final (key, run) in [(1, '27'), (0, '12:00')]) {
    if (_run(key).evaluate().isEmpty) continue;
    final start = text.indexOf(run);
    final box = paragraph
        .getBoxesForSelection(
          TextSelection(baseOffset: start, extentOffset: start + run.length),
          boxHeightStyle: BoxHeightStyle.max,
        )
        .single;
    final slots = t.getRect(_run(key)), drawn = box.toRect().shift(origin);
    expect(slots.left, moreOrLessEquals(drawn.left, epsilon: .01), reason: '$run $reason');
    expect(slots.top, moreOrLessEquals(drawn.top, epsilon: .01), reason: '$run $reason');
    expect(slots.width, moreOrLessEquals(drawn.width, epsilon: .5), reason: '$run $reason');
  }
}

void main() {
  for (final (text, direction) in [(_en, TextDirection.ltr), (_ar, TextDirection.rtl)]) {
    for (final scale in [1.0, _largest]) {
      final name = '${direction.name}, text scale $scale';

      testWidgets('in a width it must fill, each row of slots stays over its run ($name)', (t) async {
        t.view.physicalSize = const Size(1600, 1200);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        // an Expanded beside a button, and a stretched column: the paragraph is wider than its text
        await t.pumpWidget(
          host(
            SizedBox(
              width: 1200,
              child: Row(
                children: [
                  Expanded(child: SheenRollingDigits(text, style: _style)),
                  const SizedBox(width: 120, height: 40),
                ],
              ),
            ),
            direction: direction,
            textScale: scale,
          ),
        );
        expect(t.takeException(), isNull);
        expect(_run(0), findsOneWidget);
        expect(_run(1), findsOneWidget);
        _expectOverRuns(t, text, reason: 'Expanded');
        // the paragraph fills the width and starts at the page's start
        final paragraph = t.getRect(_paragraph);
        expect(paragraph.width, moreOrLessEquals(1080, epsilon: .01));
        await t.pumpWidget(
          host(
            SizedBox(
              width: 900,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [SheenRollingDigits(text, style: _style)],
              ),
            ),
            direction: direction,
            textScale: scale,
          ),
        );
        expect(t.takeException(), isNull);
        _expectOverRuns(t, text, reason: 'stretched column');
      });

      testWidgets('in an IntrinsicWidth it takes its text\'s width, with no error ($name)', (t) async {
        await t.pumpWidget(
          host(
            IntrinsicWidth(child: SheenRollingDigits(text, style: _style)),
            direction: direction,
            textScale: scale,
          ),
        );
        expect(t.takeException(), isNull);
        final painter = TextPainter(
          text: TextSpan(text: text, style: _style),
          textDirection: direction,
          textScaler: TextScaler.linear(scale),
        )..layout();
        // the text's width, or the screen's 800 when the largest text is wider, where it wraps
        final width = painter.width < 800 ? painter.width : 800.0;
        expect(t.getSize(find.byType(SheenRollingDigits)).width, moreOrLessEquals(width, epsilon: .5));
        painter.dispose();
        _expectOverRuns(t, text, reason: 'IntrinsicWidth');
      });
    }

    testWidgets('a run the ellipsis cuts stays drawn in the paragraph, with no slots over it (${direction.name})', (
      t,
    ) async {
      // one line, cut inside the time: the ellipsis takes the place of its last figures
      final painter = TextPainter(
        text: TextSpan(text: text, style: _style),
        textDirection: direction,
      )..layout();
      final full = painter.width;
      painter.dispose();
      await t.pumpWidget(
        host(
          SizedBox(
            width: full - 3 * 18,
            child: SheenRollingDigits(text, style: _style, maxLines: 1),
          ),
          direction: direction,
        ),
      );
      expect(t.takeException(), isNull);
      expect(_run(0), findsNothing);
      expect(_clear(t, '12:00'), isFalse);
      // the day, shown whole, still rolls
      expect(_run(1), findsOneWidget);
      expect(_clear(t, '27'), isTrue);
      _expectOverRuns(t, text);
    });
  }
}
