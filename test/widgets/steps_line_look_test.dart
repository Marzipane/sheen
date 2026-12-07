import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _steps = ['Ordered', 'Packed', 'Sent', 'Here'];

Widget _line({
  double width = 358,
  int current = 1,
  List<String> steps = _steps,
  SheenStepsLook? look = SheenStepsLook.bars,
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
  double textScale = 1,
}) => host(
  SizedBox(
    width: width,
    child: look == null
        ? SheenStepsLine(steps: steps, current: current)
        : SheenStepsLine(steps: steps, current: current, look: look),
  ),
  brightness: brightness,
  direction: direction,
  textScale: textScale,
);

/// The bars of a [SheenStepsLook.bars] line, first step first.
Finder _bars() => find.descendant(of: find.byType(SheenStepsLine), matching: find.byType(ColoredBox));

List<Rect> _barRects(WidgetTester t) => [for (var i = 0; i < _bars().evaluate().length; i++) t.getRect(_bars().at(i))];

/// The height of one line of [label]'s own style at its own text scale, as the engine lays it out.
double _oneLine(WidgetTester t, String label) {
  final p = t.renderObject<RenderParagraph>(find.text(label));
  final painter = TextPainter(
    text: TextSpan(text: label, style: p.text.style),
    textDirection: TextDirection.ltr,
    textScaler: p.textScaler,
  )..layout();
  final h = painter.preferredLineHeight;
  painter.dispose();
  return h;
}

/// The left and right edges of the glyphs [label] draws, in its paragraph's own box.
(double, double) _glyphs(WidgetTester t, String label) {
  final p = t.renderObject<RenderParagraph>(find.text(label));
  final boxes = p.getBoxesForSelection(TextSelection(baseOffset: 0, extentOffset: label.length));
  return (
    boxes.map((b) => b.left).reduce((a, b) => a < b ? a : b),
    boxes.map((b) => b.right).reduce((a, b) => a > b ? a : b),
  );
}

void main() {
  group('SheenStepsLook.dots', () {
    testWidgets('is the default, and the line draws as before: numbered dots, a check, 2-high joining lines', (
      t,
    ) async {
      expect(const SheenStepsLine(steps: _steps, current: 1).look, SheenStepsLook.dots);

      Future<Map<String, Rect>> layout(SheenStepsLook? look) async {
        await t.pumpWidget(_line(width: 420, steps: const ['Room', 'Guests', 'Payment'], look: look));
        return {
          for (final s in ['Room', 'Guests', 'Payment', '3']) s: t.getRect(find.text(s)),
          'check': t.getRect(find.byType(SheenIcon)),
        };
      }

      final byDefault = await layout(null);
      expect(byDefault, await layout(SheenStepsLook.dots));

      await layout(null);
      expect(_bars(), findsNothing);
      final dots = t.widgetList<Container>(
        find.descendant(
          of: find.byType(SheenStepsLine),
          matching: find.byWidgetPredicate(
            (w) => w is Container && (w.decoration as BoxDecoration?)?.shape == BoxShape.circle,
          ),
        ),
      );
      expect(dots, hasLength(3));
      for (final d in dots) {
        expect(d.constraints, const BoxConstraints.tightFor(width: 20, height: 20));
      }
      final lines = find.descendant(
        of: find.byType(SheenStepsLine),
        matching: find.byWidgetPredicate((w) => w is Container && w.margin != null),
      );
      expect(lines, findsNWidgets(2));
      expect(t.getSize(lines.first).height, 2);
    });
  });

  group('SheenStepsLook.bars', () {
    testWidgets('one bar per step: 3 high, 6 apart, equal widths, the label 12 under it', (t) async {
      await t.pumpWidget(_line());
      final bars = _barRects(t);
      expect(bars, hasLength(4));
      final line = t.getRect(find.byType(SheenStepsLine));
      expect(bars.first.left, line.left);
      expect(bars.last.right, line.right);
      for (var i = 0; i < 4; i++) {
        expect(bars[i].height, 3, reason: 'bar $i');
        expect(bars[i].top, line.top, reason: 'bar $i');
        expect(bars[i].width, (358 - 3 * 6) / 4, reason: 'bar $i');
        if (i > 0) expect(bars[i].left - bars[i - 1].right, 6, reason: 'gap before bar $i');
        final label = t.getRect(find.text(_steps[i]));
        expect(label.top - bars[i].bottom, 12, reason: _steps[i]);
        expect(label.left, bars[i].left, reason: _steps[i]);
        expect(label.width, bars[i].width, reason: _steps[i]);
        // one line of 11.5-point semibold text with a 1.5 line height
        expect(label.height, _oneLine(t, _steps[i]), reason: _steps[i]);
        final style = t.widget<Text>(find.text(_steps[i])).style!;
        expect(style.fontSize, 11.5, reason: _steps[i]);
        expect(style.height, 1.5, reason: _steps[i]);
        expect(style.fontWeight, SheenWeight.semibold, reason: _steps[i]);
      }
      expect(line.height, 3 + 12 + _oneLine(t, _steps.first));
      expect(find.byType(SheenIcon), findsNothing);
      expect(find.text('1'), findsNothing);
    });

    for (final (brightness, colors) in [
      (Brightness.light, SheenThemeData.light().colors),
      (Brightness.dark, SheenThemeData.dark().colors),
    ]) {
      testWidgets('${brightness.name}: done and current bars in the accent text colour, the next ones on the track', (
        t,
      ) async {
        await t.pumpWidget(_line(brightness: brightness, current: 2));
        final bars = [for (var i = 0; i < 4; i++) t.widget<ColoredBox>(_bars().at(i)).color];
        expect(bars, [colors.accentText, colors.accentText, colors.accentText, colors.track]);
        final labels = [for (final s in _steps) t.widget<Text>(find.text(s)).style!.color];
        expect(labels, [colors.text, colors.text, colors.text, colors.textTertiary]);
      });
    }

    testWidgets('the first step current: only its bar lights, the rest wait on the track', (t) async {
      await t.pumpWidget(_line(current: 0));
      final colors = SheenThemeData.light().colors;
      expect(
        [for (var i = 0; i < 4; i++) t.widget<ColoredBox>(_bars().at(i)).color],
        [colors.accentText, colors.track, colors.track, colors.track],
      );
    });

    testWidgets('every label shows, on narrow lines and at large text too', (t) async {
      for (final (width, scale) in [(358.0, 1.0), (240.0, 1.0), (240.0, 2.0)]) {
        await t.pumpWidget(_line(width: width, textScale: scale));
        for (final s in _steps) {
          expect(find.text(s), findsOneWidget, reason: '$s at $width, scale $scale');
          final p = t.renderObject<RenderParagraph>(find.text(s));
          expect(p.size.height, _oneLine(t, s), reason: '$s keeps one line at $width, scale $scale');
          expect(p.textScaler, TextScaler.linear(scale), reason: '$s follows the text size');
        }
        expect(t.takeException(), isNull);
      }
    });

    testWidgets('a long label keeps one line and ends in an ellipsis inside its bar', (t) async {
      const long = 'Out for delivery to the back door';
      await t.pumpWidget(_line(steps: const ['Ordered', 'Packed', long, 'Here'], current: 2));
      expect(t.takeException(), isNull);
      final text = t.widget<Text>(find.text(long));
      expect(text.maxLines, 1);
      expect(text.overflow, TextOverflow.ellipsis);
      final p = t.renderObject<RenderParagraph>(find.text(long));
      expect(p.didExceedMaxLines, isTrue);
      expect(t.getRect(find.text(long)).width, t.getRect(_bars().at(2)).width);
      expect(p.size.height, _oneLine(t, long));
    });

    testWidgets('each step is a node with its label, the current one selected, a cut label in full', (t) async {
      const long = 'Out for delivery to the back door';
      final handle = t.ensureSemantics();
      await t.pumpWidget(_line(steps: const ['Ordered', 'Packed', long, 'Here'], current: 2));
      for (final (i, s) in ['Ordered', 'Packed', long, 'Here'].indexed) {
        final node = t.getSemantics(find.text(s));
        expect(node.label, s);
        expect(node.flagsCollection.isSelected, i == 2 ? Tristate.isTrue : Tristate.isFalse, reason: s);
      }
      expect(find.bySemanticsLabel(long), findsOneWidget);
      handle.dispose();
    });

    testWidgets('Arabic: the first step sits at the right, the labels at the start of their bars', (t) async {
      await t.pumpWidget(_line(direction: TextDirection.rtl));
      final bars = _barRects(t);
      final line = t.getRect(find.byType(SheenStepsLine));
      expect(bars.first.right, line.right);
      expect(bars.last.left, line.left);
      for (var i = 1; i < 4; i++) {
        expect(bars[i - 1].left - bars[i].right, 6, reason: 'gap after bar $i');
      }
      for (final (i, s) in _steps.indexed) {
        expect(t.getRect(find.text(s)).right, bars[i].right, reason: s);
        final (_, right) = _glyphs(t, s);
        expect(right, closeTo(bars[i].width, 0.01), reason: '$s starts at the right of its bar');
      }

      await t.pumpWidget(_line());
      for (final s in _steps) {
        final (left, _) = _glyphs(t, s);
        expect(left, closeTo(0, 0.01), reason: '$s starts at the left of its bar');
      }
    });
  });
}
