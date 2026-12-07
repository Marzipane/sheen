import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _block = ValueKey('sheen-skeleton-block');
const _steps = ['Ordered', 'Packed', 'Sent', 'Here'];

/// The 7-point corners of a block that keeps no shape of its own.
final _corners = RoundedRectangleBorder(borderRadius: BorderRadius.circular(7));

Widget _line({
  SheenStepsLook look = SheenStepsLook.bars,
  List<String> steps = _steps,
  int current = 2,
  double width = 358,
  TextDirection direction = TextDirection.ltr,
  double textScale = 1,
  bool scoped = true,
}) {
  final line = SizedBox(
    width: width,
    child: SheenStepsLine(steps: steps, current: current, look: look),
  );
  return host(
    scoped ? SheenSkeletonScope(label: 'Loading', child: line) : line,
    direction: direction,
    textScale: textScale,
  );
}

/// Every skeleton block of the line, in the order the line builds them.
Finder _blocks() => find.descendant(of: find.byType(SheenStepsLine), matching: find.byKey(_block));

ShapeDecoration _decorationOf(WidgetTester t, Finder block) =>
    t.widget<DecoratedBox>(find.descendant(of: block, matching: find.byType(DecoratedBox)).first).decoration
        as ShapeDecoration;

/// The blocks of the line whose shape is [shape], first step first.
List<Rect> _rectsOf(WidgetTester t, ShapeBorder shape) => [
  for (var i = 0; i < _blocks().evaluate().length; i++)
    if (_decorationOf(t, _blocks().at(i)).shape == shape) t.getRect(_blocks().at(i)),
];

/// The bars of a [SheenStepsLook.bars] line, laid out with no scope.
List<Rect> _liveBars(WidgetTester t) {
  final bars = find.descendant(of: find.byType(SheenStepsLine), matching: find.byType(ColoredBox));
  return [for (var i = 0; i < bars.evaluate().length; i++) t.getRect(bars.at(i))];
}

/// The height of one line of the bar labels' style at [scale].
double _labelLine(WidgetTester t, double scale) {
  final p = t.renderObject<RenderParagraph>(
    find.descendant(of: find.byType(SheenStepsLine), matching: find.byType(RichText)).first,
  );
  final painter = TextPainter(
    text: TextSpan(text: 'A', style: p.text.style),
    textDirection: TextDirection.ltr,
    textScaler: TextScaler.linear(scale),
  )..layout();
  final h = painter.preferredLineHeight;
  painter.dispose();
  return h;
}

void main() {
  for (final dir in TextDirection.values) {
    testWidgets('bars: each bar a square-ended block in the track colour, each label a line under it ($dir)', (
      t,
    ) async {
      await t.pumpWidget(_line(direction: dir, scoped: false));
      expect(_blocks(), findsNothing, reason: 'outside a scope nothing changes');
      final live = _liveBars(t);
      expect(live, hasLength(4));
      await t.pumpWidget(_line(direction: dir));
      expect(_blocks(), findsNWidgets(8));
      final track = SheenColors.light().track;
      final bars = _rectsOf(t, const RoundedRectangleBorder());
      final labels = _rectsOf(t, _corners);
      expect(bars, live, reason: 'each bar keeps its place and size, the lit ones too');
      expect(labels, hasLength(4));
      final line = _labelLine(t, 1);
      for (var i = 0; i < 4; i++) {
        expect(bars[i].height, 3);
        // a line as wide as its bar, 12 under it, as tall as the label's line
        expect(labels[i].left, bars[i].left, reason: 'label $i');
        expect(labels[i].width, bars[i].width, reason: 'label $i');
        expect(labels[i].top, bars[i].bottom + SheenSpace.m, reason: 'label $i');
        expect(labels[i].height, moreOrLessEquals(line, epsilon: .01), reason: 'label $i');
      }
      // the first step sits at the start edge
      final first = bars.first, last = bars.last;
      expect(dir == TextDirection.ltr ? first.left < last.left : first.left > last.left, isTrue);
      for (var i = 0; i < 8; i++) {
        expect(_decorationOf(t, _blocks().at(i)).color, track);
      }
      final hidden = find.descendant(of: find.byType(SheenStepsLine), matching: find.byType(Visibility));
      expect(hidden, findsNWidgets(8), reason: 'the bars and labels hidden under their blocks');
      for (var i = 0; i < 8; i++) {
        expect(t.widget<Visibility>(hidden.at(i)).visible, isFalse);
      }
    });
  }

  testWidgets('bars with empty labels, for steps not known yet: each label still a line of its height', (t) async {
    await t.pumpWidget(_line(steps: const ['', '', '', ''], current: 0));
    final labels = _rectsOf(t, _corners);
    expect(labels, hasLength(4));
    for (final r in labels) {
      expect(r.height, moreOrLessEquals(_labelLine(t, 1), epsilon: .01));
      expect(r.width, (358 - 3 * 6) / 4);
    }
  });

  testWidgets('bars at twice the text size: the label lines grow with the text, the bars stay 3 high', (t) async {
    await t.pumpWidget(_line(textScale: 2));
    final labels = _rectsOf(t, _corners), bars = _rectsOf(t, const RoundedRectangleBorder());
    expect(labels, hasLength(4));
    expect(bars, hasLength(4));
    for (final r in labels) {
      expect(r.height, moreOrLessEquals(_labelLine(t, 2), epsilon: .01));
    }
    for (final r in bars) {
      expect(r.height, 3);
    }
  });

  testWidgets('dots: each dot a circle block, each joining line a block, each label a block of its own size', (
    t,
  ) async {
    await t.pumpWidget(_line(look: SheenStepsLook.dots, width: 600, scoped: false));
    final liveLabels = [for (final s in _steps) t.getRect(find.text(s))];
    await t.pumpWidget(_line(look: SheenStepsLook.dots, width: 600));
    final dots = _rectsOf(t, const CircleBorder());
    expect(dots, hasLength(4));
    for (final r in dots) {
      expect(r.size, const Size.square(20));
    }
    final joins = _rectsOf(t, RoundedRectangleBorder(borderRadius: BorderRadius.circular(1)));
    expect(joins, hasLength(3));
    for (var i = 0; i < 3; i++) {
      expect(joins[i].height, 2);
      expect(joins[i].left, greaterThan(dots[i].right));
      expect(joins[i].right, lessThan(dots[i + 1].left));
    }
    expect(_rectsOf(t, _corners), liveLabels, reason: 'each label a block of its own size, where it was');
    for (var i = 0; i < _blocks().evaluate().length; i++) {
      expect(_decorationOf(t, _blocks().at(i)).color, SheenColors.light().track);
    }
  });

  testWidgets('dots on a narrow line keep only the current label, as a block', (t) async {
    await t.pumpWidget(_line(look: SheenStepsLook.dots, width: 220));
    expect(_rectsOf(t, const CircleBorder()), hasLength(4));
    expect(_rectsOf(t, _corners), hasLength(1));
  });

  for (final look in SheenStepsLook.values) {
    testWidgets('a skeleton line ($look) says nothing; the scope says its label', (t) async {
      final h = t.ensureSemantics();
      await t.pumpWidget(_line(look: look, width: 600));
      for (final s in _steps) {
        expect(find.semantics.byPredicate((n) => n.label.contains(s)), findsNothing, reason: s);
      }
      expect(find.semantics.byPredicate((n) => n.flagsCollection.isSelected == Tristate.isTrue), findsNothing);
      expect(find.semantics.byLabel('Loading'), findsOneWidget);
      h.dispose();
    });
  }
}
