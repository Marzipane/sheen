import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _days = [SheenSegment('Day'), SheenSegment('Week'), SheenSegment('Month')];

Widget seg({
  SheenSegmentedLook look = SheenSegmentedLook.tonal,
  int index = 1,
  List<SheenSegment> segments = _days,
  double width = 300,
  ValueChanged<int>? onChanged,
}) => SizedBox(
  width: width,
  child: SheenSegmentedControl(look: look, segments: segments, index: index, onChanged: onChanged ?? (_) {}),
);

final _control = find.byType(SheenSegmentedControl);
final _segments = find.descendant(of: _control, matching: find.byType(SheenPressable));
const _pill = ValueKey('sheen-segmented-pill');
const _track = ValueKey('sheen-segmented-track');

void main() {
  ShapeDecoration deco(WidgetTester t, Key key) =>
      t.widget<DecoratedBox>(find.byKey(key)).decoration as ShapeDecoration;
  TextStyle style(WidgetTester t, String text) => t.widget<Text>(find.text(text)).style!;
  List<Rect> segmentRects(WidgetTester t) => [
    for (var i = 0; i < _segments.evaluate().length; i++) t.getRect(_segments.at(i)),
  ];

  // The tonal geometry, the same on the page and in a sheet: a 48 track with 4 on every side, 40-high segments 2
  // apart and of equal width, and the pill on the chosen one.
  void expectTonalGeometry(WidgetTester t) {
    final box = t.getRect(_control);
    expect(box.height, 48);
    expect(t.getRect(find.byKey(_track)), box);
    final rects = segmentRects(t);
    expect(rects, hasLength(3));
    expect(rects.first.left - box.left, 4);
    expect(box.right - rects.last.right, 4);
    for (final r in rects) {
      expect(r.top - box.top, 4);
      expect(r.height, 40);
      expect(r.width, (300 - 2 * 4 - 2 * 2) / 3);
    }
    expect(rects[1].left - rects[0].right, 2);
    expect(rects[2].left - rects[1].right, 2);
    expect(t.getRect(find.byKey(_pill)), rects[1]);
  }

  // The tonal colours and type: the tonal fill under a surface pill, no ring, no shadow, every label 15 semibold.
  void expectTonalLook(WidgetTester t, SheenColors c, String why) {
    final track = deco(t, _track), pill = deco(t, _pill);
    expect(track.color, c.fillTonalOnMuted, reason: why);
    expect(pill.color, c.surface, reason: why);
    for (final d in [track, pill]) {
      expect(d.shape, const StadiumBorder(), reason: why);
      expect(d.shadows, anyOf(isNull, isEmpty), reason: why);
    }
    expect(find.descendant(of: _control, matching: find.byType(SheenGlass)), findsNothing);
    expect(find.descendant(of: _control, matching: find.byType(SheenLens)), findsNothing);
    expect(style(t, 'Week').color, c.text, reason: why);
    for (final l in ['Day', 'Month']) {
      expect(style(t, l).color, c.textSecondary, reason: '$why $l');
    }
    for (final l in ['Day', 'Week', 'Month']) {
      expect(style(t, l).fontSize, 15, reason: '$why $l');
      expect(style(t, l).fontWeight, SheenWeight.semibold, reason: '$why $l');
    }
  }

  group('SheenSegmentedLook.tonal', () {
    testWidgets(
      'a 48 track with 4 on every side, 40-high segments 2 apart and of equal width, the pill on the chosen',
      (t) async {
        await t.pumpWidget(host(seg()));
        expectTonalGeometry(t);
        // stadiums: radius 24 for the 48 track, 20 for the 40 pill
        expect(t.getSize(find.byKey(_pill)).height / 2, 20);
      },
    );

    testWidgets('the tonal fill, a surface pill, the chosen label in text and the others secondary, light and dark', (
      t,
    ) async {
      for (final b in Brightness.values) {
        await t.pumpWidget(host(seg(), brightness: b));
        expectTonalLook(t, b == Brightness.light ? SheenColors.light() : SheenColors.dark(), '$b');
      }
      // the tonal fill: the text colour at 5 % in light, white at 8 % in dark
      expect(SheenColors.light().fillTonalOnMuted, SheenColors.light().text.withValues(alpha: .05));
      expect(SheenColors.dark().fillTonalOnMuted, const Color.fromRGBO(255, 255, 255, .08));
    });

    testWidgets('inside a sheet it is the same: no grey track, no raised thumb', (t) async {
      for (final b in Brightness.values) {
        await t.pumpWidget(host(SheenNested(child: seg()), brightness: b));
        expectTonalGeometry(t);
        expectTonalLook(t, b == Brightness.light ? SheenColors.light() : SheenColors.dark(), 'nested $b');
      }
    });

    testWidgets('each label keeps 18 at its sides; a long one ends in an ellipsis', (t) async {
      await t.pumpWidget(
        host(
          seg(
            width: 240,
            segments: const [SheenSegment('Morning delivery'), SheenSegment('Evening'), SheenSegment('Any time')],
          ),
        ),
      );
      expect(t.takeException(), isNull);
      final rects = segmentRects(t);
      for (final (i, l) in ['Morning delivery', 'Evening', 'Any time'].indexed) {
        final r = t.getRect(find.text(l));
        expect(r.left, greaterThanOrEqualTo(rects[i].left + 18 - .01), reason: l);
        expect(r.right, lessThanOrEqualTo(rects[i].right - 18 + .01), reason: l);
      }
      expect(t.widget<Text>(find.text('Morning delivery')).overflow, TextOverflow.ellipsis);
    });

    testWidgets('right to left, the first segment and its pill sit at the right', (t) async {
      await t.pumpWidget(host(seg(index: 0)));
      final ltr = t.getRect(_control);
      expect(t.getRect(find.byKey(_pill)).left, ltr.left + 4);
      await t.pumpWidget(host(seg(index: 0), direction: TextDirection.rtl));
      final rtl = t.getRect(_control);
      final pill = t.getRect(find.byKey(_pill));
      expect(pill.right, rtl.right - 4);
      expect(pill, t.getRect(find.ancestor(of: find.text('Day'), matching: find.byType(SheenPressable)).first));
      expect(t.getRect(find.text('Day')).center.dx, greaterThan(t.getRect(find.text('Month')).center.dx));
    });

    testWidgets('the pill slides to a new choice on the spring, and jumps under reduced motion', (t) async {
      for (final reduced in [false, true]) {
        var index = 0;
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(
          host(
            StatefulBuilder(
              builder: (c, set) => seg(index: index, onChanged: (i) => set(() => index = i)),
            ),
            reduceMotion: reduced,
          ),
        );
        final from = t.getRect(find.byKey(_pill)).left;
        await t.tap(find.text('Month'));
        await t.pump();
        await t.pump(const Duration(milliseconds: 40));
        final to = t.getRect(find.ancestor(of: find.text('Month'), matching: find.byType(SheenPressable)).first).left;
        final now = t.getRect(find.byKey(_pill)).left;
        if (reduced) {
          expect(now, to, reason: 'reduced motion');
        } else {
          expect(now, greaterThan(from));
          expect(now, lessThan(to));
        }
        await t.pumpAndSettle();
        expect(t.getRect(find.byKey(_pill)).left, moreOrLessEquals(to, epsilon: .5), reason: 'reduced $reduced');
      }
    });

    testWidgets('with counts the two lines fit in the 40 segment: a 13 semibold label over a 14 tabular count', (
      t,
    ) async {
      await t.pumpWidget(
        host(
          seg(
            index: 0,
            segments: const [
              SheenSegment('Open', count: '126'),
              SheenSegment('Closed', count: '6'),
            ],
          ),
        ),
      );
      expect(t.getSize(_control).height, 48);
      final rects = segmentRects(t);
      for (final (i, (label, count)) in [('Open', '126'), ('Closed', '6')].indexed) {
        expect(rects[i].height, 40);
        final l = t.getRect(find.text(label)), n = t.getRect(find.text(count));
        expect(l.top, greaterThanOrEqualTo(rects[i].top), reason: label);
        expect(n.bottom, lessThanOrEqualTo(rects[i].bottom), reason: count);
        expect(n.top, greaterThanOrEqualTo(l.bottom - .01), reason: '$count under $label');
        expect(l.center.dx, moreOrLessEquals(rects[i].center.dx, epsilon: .01), reason: label);
        expect(style(t, label).fontSize, 13);
        expect(style(t, label).fontWeight, SheenWeight.semibold);
        expect(style(t, count).fontSize, 14);
        expect(style(t, count).fontFeatures, contains(const FontFeature.tabularFigures()));
      }
      expect(style(t, 'Open').color, SheenColors.light().text);
      expect(style(t, 'Closed').color, SheenColors.light().textSecondary);
    });

    testWidgets('a screen reader hears each segment, its count and which one is chosen, as in the glass look', (
      t,
    ) async {
      final h = t.ensureSemantics();
      var picked = -1;
      await t.pumpWidget(
        host(
          seg(
            index: 1,
            segments: const [
              SheenSegment('Open', count: '126'),
              SheenSegment('Closed'),
            ],
            onChanged: (i) => picked = i,
          ),
        ),
      );
      expect(t.getSemantics(find.bySemanticsLabel('Closed')), isSemantics(isSelected: true));
      expect(t.getSemantics(find.bySemanticsLabel('Open, 126')), isSemantics(isSelected: false));
      await t.tap(find.text('Open'));
      expect(picked, 0);
      h.dispose();
    });

    testWidgets('with no choice yet there is no pill', (t) async {
      await t.pumpWidget(host(seg(index: -1)));
      expect(find.byKey(_pill), findsNothing);
      expect(t.getSize(_control).height, 48);
    });
  });

  group('SheenSegmentedLook.glass', () {
    testWidgets('is the default, and draws as before: 36 high, a glass track, the lens under the chosen segment', (
      t,
    ) async {
      final control = SheenSegmentedControl(segments: _days, index: 1, onChanged: (_) {});
      expect(control.look, SheenSegmentedLook.glass);
      await t.pumpWidget(host(SizedBox(width: 300, child: control)));
      final box = t.getRect(_control);
      expect(box.height, 36);
      expect(find.descendant(of: _control, matching: find.byType(SheenGlass)), findsOneWidget);
      expect(find.descendant(of: _control, matching: find.byType(SheenLens)), findsOneWidget);
      expect(find.byKey(_pill), findsNothing);
      expect(find.byKey(_track), findsNothing);
      // 3 at the sides, no gap between segments, the lens 3 under the top and 30 high on the chosen segment
      final rects = segmentRects(t);
      expect(rects.first.left - box.left, 3);
      expect(rects[1].left, rects[0].right);
      expect(rects[1].width, (300 - 2 * 3) / 3);
      final lens = t.getRect(find.descendant(of: _control, matching: find.byType(SheenLens)));
      expect(lens.left, rects[1].left);
      expect(lens.width, rects[1].width);
      expect(lens.top - box.top, 3);
      expect(lens.height, 30);
      // 13 points, bold when chosen and semibold else
      expect(style(t, 'Week').fontSize, 13);
      expect(style(t, 'Week').fontWeight, FontWeight.w700);
      expect(style(t, 'Day').fontWeight, FontWeight.w600);
    });

    testWidgets('inside a sheet keeps its grey track and raised thumb, and with counts its 48 height', (t) async {
      await t.pumpWidget(host(SheenNested(child: seg(look: SheenSegmentedLook.glass))));
      expect(t.getSize(_control).height, 36);
      final track = t.widget<DecoratedBox>(find.descendant(of: _control, matching: find.byType(DecoratedBox)).first);
      expect((track.decoration as ShapeDecoration).color, SheenColors.light().surfaceMuted);
      final thumb = t
          .widgetList<DecoratedBox>(find.descendant(of: _control, matching: find.byType(DecoratedBox)))
          .map((d) => d.decoration as ShapeDecoration)
          .firstWhere((d) => d.color == SheenColors.light().surface);
      expect(thumb.shadows, isNotEmpty);
      await t.pumpWidget(
        host(
          seg(
            look: SheenSegmentedLook.glass,
            segments: const [
              SheenSegment('Open', count: '126'),
              SheenSegment('Closed', count: '6'),
            ],
          ),
        ),
      );
      expect(t.getSize(_control).height, 48);
      expect(style(t, 'Open').fontSize, 12);
    });
  });
}
