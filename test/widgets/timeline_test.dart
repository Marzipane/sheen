import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _steps = [
  SheenTimelineStep('Ordered', state: SheenStepState.done, detail: 'Mon 2 Mar, 9:12'),
  SheenTimelineStep('Packed', state: SheenStepState.current, detail: 'At the warehouse', time: '10:40'),
  SheenTimelineStep('Delivered', state: SheenStepState.upcoming),
];

Widget _timeline({
  List<SheenTimelineStep> steps = _steps,
  TextDirection direction = TextDirection.ltr,
  Brightness brightness = Brightness.light,
}) => host(
  Align(
    alignment: Alignment.topCenter,
    child: SizedBox(width: 300, child: SheenTimeline(steps: steps)),
  ),
  direction: direction,
  brightness: brightness,
);

Finder _step(int i) => find.byKey(ValueKey('sheen-timeline-step-$i'));
Finder _marker(int i) => find.descendant(of: _step(i), matching: find.byKey(const ValueKey('sheen-timeline-marker')));

void main() {
  group('SheenStepState', () {
    test('of counts as a steps line does: done before the current step, upcoming after it', () {
      expect(
        [for (var i = 0; i < 4; i++) SheenStepState.of(i, 1)],
        [SheenStepState.done, SheenStepState.current, SheenStepState.upcoming, SheenStepState.upcoming],
      );
      expect(SheenStepState.of(0, 0), SheenStepState.current);
    });
  });

  group('SheenTimeline', () {
    testWidgets('the text starts 34 after the start: a 22 marker column and 12; steps sit 16 apart', (t) async {
      await t.pumpWidget(_timeline());
      final box = t.getRect(find.byType(SheenTimeline));
      expect(t.getRect(find.text('Ordered')).left - box.left, 34);
      expect(t.getRect(find.text('Mon 2 Mar, 9:12')).left - box.left, 34);
      // the label (15 x 1.5, which the test engine lays out as 23) and the detail line under it, then 16 to the next step
      final label = t.getSize(find.text('Ordered')).height, detail = t.getSize(find.text('Mon 2 Mar, 9:12')).height;
      expect(label, moreOrLessEquals(22.5, epsilon: .5));
      expect(detail, moreOrLessEquals(19.5, epsilon: .5));
      expect(t.getRect(find.text('Mon 2 Mar, 9:12')).top - t.getRect(find.text('Ordered')).top, label);
      expect(t.getRect(_step(0)).height, label + detail + 16);
      expect(t.getRect(_step(1)).top, t.getRect(_step(0)).bottom);
      expect(t.getRect(find.text('Packed')).top - t.getRect(find.text('Mon 2 Mar, 9:12')).bottom, 16);
      // the last step has no space under it
      expect(t.getRect(_step(2)).height, label);
      expect(t.getRect(_step(2)).bottom, box.bottom);
      expect(t.getSize(_marker(0)).width, 22);
    });

    testWidgets('a time sits at the end in 13-point tabular figures, the detail line under the label', (t) async {
      await t.pumpWidget(_timeline());
      final box = t.getRect(find.byType(SheenTimeline));
      final time = t.getRect(find.text('10:40'));
      expect(time.right, box.right);
      expect(time.top, t.getRect(find.text('Packed')).top);
      expect(t.getRect(find.text('At the warehouse')).right, lessThanOrEqualTo(time.left - 12));
      final style = t.widget<Text>(find.text('10:40')).style!;
      expect(style.fontSize, 13);
      expect(style.fontFeatures, contains(const FontFeature.tabularFigures()));
    });

    for (final b in Brightness.values) {
      testWidgets('labels 15 semibold in the text colour, detail and time 13 in the secondary text colour ($b)', (
        t,
      ) async {
        await t.pumpWidget(_timeline(brightness: b));
        final c = b == Brightness.light ? SheenColors.light() : SheenColors.dark();
        for (final label in ['Ordered', 'Packed', 'Delivered']) {
          final style = t.widget<Text>(find.text(label)).style!;
          expect(style.fontSize, 15);
          expect(style.fontWeight, SheenWeight.semibold);
          expect(style.height, 1.5);
          expect(style.color, c.text, reason: label);
        }
        for (final small in ['Mon 2 Mar, 9:12', 'At the warehouse', '10:40']) {
          final style = t.widget<Text>(find.text(small)).style!;
          expect(style.fontSize, 13);
          expect(style.height, 1.5);
          expect(style.color, c.textSecondary, reason: small);
        }
      });

      testWidgets('dots: done success, current accent with a 4 halo at 25 %, upcoming track, failed danger ($b)', (
        t,
      ) async {
        await t.pumpWidget(
          _timeline(
            brightness: b,
            steps: const [
              SheenTimelineStep('Ordered', state: SheenStepState.done),
              SheenTimelineStep('Packed', state: SheenStepState.current),
              SheenTimelineStep('Lost', state: SheenStepState.failed),
              SheenTimelineStep('Delivered', state: SheenStepState.upcoming),
            ],
          ),
        );
        final c = b == Brightness.light ? SheenColors.light() : SheenColors.dark();
        final h0 = t.getSize(_marker(0)).height;
        // the line from 14 under the top to 2 past the step, 2 wide in the middle of the column, then the ring, then the dot
        expect(
          t.renderObject(_marker(0)),
          paints
            ..rect(rect: Rect.fromLTRB(10, 14, 12, h0 + 2), color: c.track)
            ..circle(x: 11, y: 10, radius: 9, color: c.surface)
            ..circle(x: 11, y: 10, radius: 6, color: c.success),
        );
        expect(
          t.renderObject(_marker(1)),
          paints
            ..rect(color: c.track)
            ..circle(x: 11, y: 10, radius: 10, color: c.accent.withValues(alpha: .25))
            ..circle(x: 11, y: 10, radius: 6, color: c.accent),
        );
        expect(
          t.renderObject(_marker(2)),
          paints
            ..rect(color: c.track)
            ..circle(radius: 9, color: c.surface)
            ..circle(radius: 6, color: c.danger),
        );
        // the last step draws no line on
        expect(
          t.renderObject(_marker(3)),
          paints
            ..circle(radius: 9, color: c.surface)
            ..circle(radius: 6, color: c.track),
        );
        expect(t.renderObject(_marker(3)), isNot(paints..rect()));
      });
    }

    testWidgets('right to left, the dots sit at the right and the time at the left', (t) async {
      await t.pumpWidget(_timeline(direction: TextDirection.rtl));
      final box = t.getRect(find.byType(SheenTimeline));
      expect(box.right - t.getRect(find.text('Ordered')).right, 34);
      expect(t.getRect(_marker(0)).right, box.right);
      expect(t.getRect(find.text('10:40')).left, box.left);
    });

    testWidgets('a long label wraps under itself, and the line follows the step\'s height', (t) async {
      await t.pumpWidget(
        _timeline(
          steps: const [
            SheenTimelineStep(
              'Picked up from the second warehouse on the far side of town',
              state: SheenStepState.done,
            ),
            SheenTimelineStep('Delivered', state: SheenStepState.upcoming),
          ],
        ),
      );
      final label = t.getRect(find.textContaining('Picked up'));
      expect(label.height, greaterThan(23));
      expect(t.getSize(_marker(0)).height, label.height + 16);
    });

    testWidgets('a screen reader hears each step once, the current one selected, or its semanticLabel', (t) async {
      final h = t.ensureSemantics();
      await t.pumpWidget(
        _timeline(
          steps: const [
            SheenTimelineStep('Ordered', state: SheenStepState.done, semanticLabel: 'Ordered, done'),
            SheenTimelineStep('Packed', state: SheenStepState.current, detail: 'At the warehouse'),
            SheenTimelineStep('Delivered', state: SheenStepState.upcoming),
          ],
        ),
      );
      expect(find.bySemanticsLabel('Ordered, done'), findsOneWidget);
      expect(find.bySemanticsLabel('Ordered'), findsNothing);
      expect(t.getSemantics(find.text('Packed')).getSemanticsData().label, contains('At the warehouse'));
      expect(t.getSemantics(find.text('Packed')), isSemantics(isSelected: true));
      expect(t.getSemantics(find.text('Delivered')), isSemantics(isSelected: false));
      h.dispose();
    });
  });
}
