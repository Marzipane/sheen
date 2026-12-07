import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

// The test font sets every glyph, the space included, as a square of its size: a tonal label is 15 a letter, a glass
// one 13. With 18 at each side, a segment's own width is its letters times that plus 36.

const _short = [SheenSegment('Day'), SheenSegment('Week'), SheenSegment('Month')];

// one label too long for a third of a 360 tonal track (116), the three together fit its 352: 81, 81 and 156
const _oneLong = [SheenSegment('All'), SheenSegment('New'), SheenSegment('Upcoming')];

// too long together for a 360 tonal track: 111, 171, 186 and 111, 2 apart, 585 in all
const _long = [SheenSegment('Today'), SheenSegment('This week'), SheenSegment('Next month'), SheenSegment('Later')];

final _control = find.byType(SheenSegmentedControl);
final _segments = find.descendant(of: _control, matching: find.byType(SheenPressable));
const _pill = ValueKey('sheen-segmented-pill');
final _lens = find.descendant(of: _control, matching: find.byType(SheenLens));

List<Rect> _rects(WidgetTester t) => [for (var i = 0; i < _segments.evaluate().length; i++) t.getRect(_segments.at(i))];

/// A control that takes the tapped segment, [width] wide.
Widget _seg({
  SheenSegmentedLook look = SheenSegmentedLook.tonal,
  SheenSegmentOverflow? overflow = SheenSegmentOverflow.scroll,
  List<SheenSegment> segments = _long,
  int index = 0,
  double width = 360,
}) {
  var chosen = index;
  return SizedBox(
    width: width,
    child: StatefulBuilder(
      builder: (context, setState) => overflow == null
          ? SheenSegmentedControl(
              look: look,
              segments: segments,
              index: chosen,
              onChanged: (i) => setState(() => chosen = i),
            )
          : SheenSegmentedControl(
              look: look,
              segments: segments,
              index: chosen,
              overflow: overflow,
              onChanged: (i) => setState(() => chosen = i),
            ),
    ),
  );
}

double _offset(WidgetTester t) =>
    t.state<ScrollableState>(find.descendant(of: _control, matching: find.byType(Scrollable))).position.pixels;

void _expectWhole(WidgetTester t, List<SheenSegment> segments) {
  for (final s in segments) {
    expect(t.renderObject<RenderParagraph>(find.text(s.label)).didExceedMaxLines, isFalse, reason: s.label);
  }
}

void main() {
  group('SheenSegmentedControl.overflow', () {
    testWidgets('ellipsis by default: equal segments, a long label cut, nothing scrolls', (t) async {
      await t.pumpWidget(host(_seg(overflow: null)));
      expect(t.widget<SheenSegmentedControl>(_control).overflow, SheenSegmentOverflow.ellipsis);
      expect(find.descendant(of: _control, matching: find.byType(Scrollable)), findsNothing);
      final rects = _rects(t);
      for (final r in rects) {
        expect(r.width, (360 - 8 - 3 * 2) / 4);
      }
      expect(t.renderObject<RenderParagraph>(find.text('Next month')).didExceedMaxLines, isTrue);
    });

    for (final look in SheenSegmentedLook.values) {
      testWidgets('scroll, labels that fit their shares ($look): the equal segments of ellipsis', (t) async {
        await t.pumpWidget(host(_seg(look: look, overflow: null, segments: _short, index: 1)));
        final equal = _rects(t);
        await t.pumpWidget(host(_seg(look: look, segments: _short, index: 1)));
        expect(_rects(t), equal);
        expect(find.descendant(of: _control, matching: find.byType(Scrollable)), findsNothing);
      });
    }

    testWidgets('scroll, one label too long for its share: each segment its own width plus an equal share of the '
        'rest, and the track filled', (t) async {
      await t.pumpWidget(host(_seg(segments: _oneLong, index: 2)));
      final box = t.getRect(_control);
      final rects = _rects(t);
      // 352 inside the track, 81 + 81 + 156 and two gaps of 2 leave 30: 10 more each
      expect([for (final r in rects) r.width], [91, 91, 166]);
      expect(rects.first.left, box.left + 4);
      expect(rects.last.right, box.right - 4);
      expect(rects[1].left - rects[0].right, 2);
      expect(t.getRect(find.byKey(_pill)), rects[2]);
      _expectWhole(t, _oneLong);
      expect(find.descendant(of: _control, matching: find.byType(Scrollable)), findsNothing);
    });

    for (final dir in TextDirection.values) {
      testWidgets('scroll, too long together ($dir): each segment its own width, 2 apart, scrolling sideways in the '
          'track, the chosen one in view, the pill with it', (t) async {
        await t.pumpWidget(host(_seg(index: 2), direction: dir));
        await t.pump();
        final box = t.getRect(_control);
        expect(box.height, 48);
        final rects = _rects(t);
        expect([for (final r in rects) r.width], [111, 171, 186, 111]);
        for (var i = 1; i < rects.length; i++) {
          final gap = dir == TextDirection.ltr
              ? rects[i].left - rects[i - 1].right
              : rects[i - 1].left - rects[i].right;
          expect(gap, 2);
        }
        _expectWhole(t, _long);
        // Next month starts 286 in; it ends 4 before the track's end once 120 scrolled
        expect(_offset(t), 120);
        final chosen = rects[2];
        if (dir == TextDirection.ltr) {
          expect(chosen.right, box.right - 4);
        } else {
          expect(chosen.left, box.left + 4);
        }
        expect(t.getRect(find.byKey(_pill)), chosen);

        // This week, half hidden at the start, scrolls into view when chosen, and the pill slides under it
        await t.tap(find.text('This week'), warnIfMissed: false);
        await t.pumpAndSettle();
        expect(_offset(t), 113);
        final week = _rects(t)[1];
        if (dir == TextDirection.ltr) {
          expect(week.left, box.left + 4);
        } else {
          expect(week.right, box.right - 4);
        }
        // the spring settles within a hair of the segment
        expect(t.getRect(find.byKey(_pill)), rectMoreOrLessEquals(week, epsilon: .01));
      });
    }

    testWidgets('scroll, too long together, glass: the lens follows the chosen segment through the scroll', (t) async {
      await t.pumpWidget(host(_seg(look: SheenSegmentedLook.glass, index: 3, width: 300)));
      await t.pump();
      final box = t.getRect(_control);
      final rects = _rects(t);
      // 13 a letter and 36 at the sides, no gap
      expect([for (final r in rects) r.width], [101, 153, 166, 101]);
      expect(rects[1].left, rects[0].right);
      _expectWhole(t, _long);
      expect(rects.last.right, box.right - 3, reason: 'the last segment scrolled into view');
      final lens = t.getRect(_lens);
      expect((lens.left, lens.width), (rects.last.left, rects.last.width));
      expect(lens.top - box.top, 3);
    });

    testWidgets(
      'no scrollbar, even where the platform draws one',
      (t) async {
        await t.pumpWidget(host(_seg(index: 2)));
        await t.pump();
        expect(find.descendant(of: _control, matching: find.byType(Scrollable)), findsOneWidget);
        expect(find.descendant(of: _control, matching: find.byType(RawScrollbar)), findsNothing);
      },
      variant: const TargetPlatformVariant({TargetPlatform.macOS, TargetPlatform.windows}),
    );

    testWidgets('the track keeps its shape over the scrolled segments', (t) async {
      await t.pumpWidget(host(_seg(index: 2)));
      await t.pump();
      final clip = find.ancestor(
        of: find.descendant(of: _control, matching: find.byType(Scrollable)),
        matching: find.byType(ClipPath),
      );
      expect(clip, findsOneWidget);
      expect((t.widget<ClipPath>(clip).clipper! as ShapeBorderClipper).shape, const StadiumBorder());
      expect(t.getRect(clip), t.getRect(_control));
    });

    testWidgets('large text leaves the scrolled segments as they are, as the control keeps the system size', (t) async {
      await t.pumpWidget(host(_seg(index: 2)));
      await t.pump();
      final plain = _rects(t);
      await t.pumpWidget(host(_seg(index: 2), textScale: 2));
      await t.pump();
      expect(_rects(t), plain);
    });

    testWidgets('a screen reader still hears each segment and which one is chosen', (t) async {
      final h = t.ensureSemantics();
      await t.pumpWidget(host(_seg(index: 2)));
      await t.pump();
      expect(t.getSemantics(find.bySemanticsLabel('Next month')), isSemantics(isSelected: true));
      expect(t.getSemantics(find.bySemanticsLabel('Today')), isSemantics(isSelected: false));
      h.dispose();
    });
  });
}
