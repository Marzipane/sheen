import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _block = ValueKey('sheen-skeleton-block');

const _steps = [
  SheenTimelineStep('Ordered', state: SheenStepState.done, detail: 'Mon 2 Mar', time: '9:12'),
  SheenTimelineStep('Packed', state: SheenStepState.current, detail: 'At the warehouse', time: '11:40'),
  SheenTimelineStep('Delivered', state: SheenStepState.upcoming),
];

Widget _timeline({bool scoped = true, TextDirection direction = TextDirection.ltr}) {
  const timeline = SizedBox(width: 340, child: SheenTimeline(steps: _steps));
  return host(
    scoped ? const SheenSkeletonScope(label: 'Loading', child: timeline) : timeline,
    direction: direction,
  );
}

/// The block in place of [text].
Finder _blockOf(String text) => find.ancestor(of: find.text(text), matching: find.byKey(_block));

/// Step [i]'s marker: its dot, ring and line.
Finder _marker(int i) => find.descendant(
  of: find.byKey(ValueKey('sheen-timeline-step-$i')),
  matching: find.byKey(const ValueKey('sheen-timeline-marker')),
);

void main() {
  group('SheenTimeline inside a SheenSkeletonScope', () {
    for (final direction in TextDirection.values) {
      testWidgets('each label and detail line is a block as wide as the text column, each time one of its size '
          '(${direction.name})', (t) async {
        await t.pumpWidget(_timeline(direction: direction));
        final blocks = find.descendant(of: find.byType(SheenTimeline), matching: find.byKey(_block));
        // three labels, two detail lines, two times
        expect(blocks, findsNWidgets(7));
        final ltr = direction == TextDirection.ltr;
        final column = t.getRect(_blockOf('Ordered'));
        double start(Rect r) => ltr ? r.left : r.right;
        // a step's label and detail fill its text column, which ends before its time; every column starts at one edge
        for (final (label, detail) in [('Ordered', 'Mon 2 Mar'), ('Packed', 'At the warehouse')]) {
          final a = t.getRect(_blockOf(label)), b = t.getRect(_blockOf(detail));
          expect(b.left, a.left, reason: detail);
          expect(b.right, a.right, reason: detail);
          expect(start(a), start(column), reason: label);
          expect(a.height, t.getRect(find.text(label)).height, reason: label);
          expect(b.height, t.getRect(find.text(detail)).height, reason: detail);
        }
        // the last step, with no time, takes the time's room too
        final last = t.getRect(_blockOf('Delivered'));
        expect(start(last), start(column));
        expect(last.width, greaterThan(column.width));
        for (final time in ['9:12', '11:40']) {
          expect(t.getRect(_blockOf(time)), t.getRect(find.text(time)), reason: time);
        }
        // the text column ends before the time, which sits at the end
        expect(column.width, lessThan(340 - 22 - 12));
        expect(t.getRect(_blockOf('9:12')).center.dx > column.center.dx, ltr);
        final decoration =
            t
                    .widget<DecoratedBox>(
                      find.descendant(of: _blockOf('Packed'), matching: find.byType(DecoratedBox)).first,
                    )
                    .decoration
                as ShapeDecoration;
        expect(decoration.color, SheenColors.light().track);
        expect(decoration.shape, RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)));
      });
    }

    testWidgets('every dot takes the track colour with its surface ring, the current one too, and pulses', (t) async {
      await t.pumpWidget(_timeline());
      final c = SheenColors.light();
      for (var i = 0; i < 3; i++) {
        // the line on to the next step (none after the last), the 3-point ring, the 12-point dot
        final marks = i < 2 ? (paints..rect(color: c.track)) : paints;
        expect(
          t.renderObject(_marker(i)),
          marks
            ..circle(radius: 9, color: c.surface)
            ..circle(radius: 6, color: c.track),
          reason: 'step $i',
        );
        expect(find.ancestor(of: _marker(i), matching: find.byType(FadeTransition)), findsWidgets);
      }
      // a live timeline keeps its colours: the current dot the accent in its halo
      await t.pumpWidget(_timeline(scoped: false));
      expect(
        t.renderObject(_marker(1)),
        paints
          ..rect(color: c.track)
          ..circle(radius: 10, color: c.accent.withValues(alpha: .25))
          ..circle(radius: 6, color: c.accent),
      );
      expect(
        t.renderObject(_marker(0)),
        paints
          ..rect(color: c.track)
          ..circle(radius: 9, color: c.surface)
          ..circle(radius: 6, color: c.success),
      );
    });

    testWidgets('it says nothing; outside a scope each step reads its label and state', (t) async {
      final handle = t.ensureSemantics();
      await t.pumpWidget(_timeline());
      expect(find.bySemanticsLabel(RegExp('Packed')), findsNothing);
      await t.pumpWidget(_timeline(scoped: false));
      expect(find.bySemanticsLabel(RegExp('Packed')), findsOneWidget);
      expect(find.byKey(_block), findsNothing);
      handle.dispose();
    });
  });
}
