import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _stats = [
  SheenStat(value: '12', label: 'Done'),
  SheenStat(value: '3', label: 'Left'),
  SheenStat(value: '4.9', label: 'Rating'),
];

Widget stats({double width = 361, List<SheenStat> of = _stats}) => SizedBox(
  width: width,
  child: SheenStatRow(stats: of),
);

Finder _tiles() => find.byKey(const ValueKey('sheen-stat-tile'));

List<Rect> tiles(WidgetTester t) => [for (final e in _tiles().evaluate()) t.getRect(find.byWidget(e.widget))];

void main() {
  testWidgets('three equal tiles across, 8 apart', (t) async {
    await t.pumpWidget(host(stats()));
    final r = tiles(t);
    expect(r, hasLength(3));
    const w = (361 - 2 * 8) / 3;
    for (final tile in r) {
      expect(tile.width, moreOrLessEquals(w));
    }
    expect(r[0].left, 0);
    expect(r[1].left - r[0].right, moreOrLessEquals(8));
    expect(r[2].right, moreOrLessEquals(361));
    expect(r.map((e) => e.top).toSet(), hasLength(1));
  });

  testWidgets('a tile: the surface, 18-point corners, 12 inside, value 20/700 tabular over a 12 label, 2 apart', (
    t,
  ) async {
    await t.pumpWidget(host(stats()));
    final colors = t.element(_tiles().first).sheen.colors;
    final box = t.widget<DecoratedBox>(_tiles().first).decoration as BoxDecoration;
    expect(box.color, colors.surface);
    expect(box.borderRadius, BorderRadius.circular(18));
    expect(box.boxShadow, isNull);
    final tile = tiles(t).first;
    final value = t.getRect(find.text('12'));
    final label = t.getRect(find.text('Done'));
    expect(value.left - tile.left, 12);
    expect(value.top - tile.top, 12);
    expect(label.top - value.bottom, 2);
    expect(tile.bottom - label.bottom, 12);
    final vs = t.widget<Text>(find.text('12')).style!;
    expect((vs.fontSize, vs.fontWeight, vs.color), (20, FontWeight.w700, colors.text));
    expect(vs.fontFeatures, contains(const FontFeature.tabularFigures()));
    final ls = t.widget<Text>(find.text('Done')).style!;
    expect((ls.fontSize, ls.color), (12, colors.textSecondary));
  });

  testWidgets('the tiles of a line take the height of the tallest', (t) async {
    await t.pumpWidget(
      host(
        stats(
          of: const [
            SheenStat(value: '12', label: 'Done'),
            SheenStat(value: '3', label: 'Left over from the week before last'),
          ],
        ),
      ),
    );
    final r = tiles(t);
    expect(r[0].height, r[1].height);
    expect(r[0].height, greaterThan(12 + 24 + 2 + 15 + 12), reason: 'the long label wraps');
  });

  testWidgets('right to left the first tile sits at the right', (t) async {
    await t.pumpWidget(host(stats(), direction: TextDirection.rtl));
    final row = t.getRect(find.byType(SheenStatRow));
    expect(t.getRect(find.text('12')).right, moreOrLessEquals(row.right - 12));
    expect(tiles(t).first.right, moreOrLessEquals(row.right));
  });

  testWidgets('at the largest text sizes the tiles wrap at 140 points or wider', (t) async {
    await t.pumpWidget(host(stats(), textScale: 1.3));
    expect(tiles(t).map((e) => e.top).toSet(), hasLength(1), reason: 'at 1.3 they keep one line');
    await t.pumpWidget(host(stats(), textScale: 1.35));
    final r = tiles(t);
    // two fit in 361 at 140 and more, with 8 between: 176.5 each
    expect(r.map((e) => e.top).toSet(), hasLength(2));
    for (final tile in r) {
      expect(tile.width, moreOrLessEquals((361 - 8) / 2));
    }
    expect(r[2].left, 0, reason: 'the last line starts at the start edge');
    expect(r[2].top - r[0].bottom, moreOrLessEquals(8));
  });

  testWidgets('at the largest text a wide row keeps every tile on one line', (t) async {
    await t.pumpWidget(host(stats(width: 600), textScale: 1.35));
    final r = tiles(t);
    expect(r.map((e) => e.top).toSet(), hasLength(1));
    expect(r.first.width, moreOrLessEquals((600 - 16) / 3), reason: 'the tiles stretch to fill the line');
  });

  for (final direction in TextDirection.values) {
    testWidgets('fewer tiles to a line where a figure is wider than its tile, so it never breaks ($direction)', (
      t,
    ) async {
      const amounts = [
        SheenStat(value: '1,240 h', label: 'Worked'),
        SheenStat(value: '1,052', label: 'Jobs'),
        SheenStat(value: 'AED 12,756.94', label: 'Tips'),
      ];
      // the test font's letters are as wide as they are high: 12,756.94 takes 180 at 20 points
      for (final (width, scale, across) in [(700.0, 1.0, 3), (460.0, 1.0, 2), (361.0, 1.0, 1), (460.0, 2.0, 1)]) {
        await t.pumpWidget(
          host(
            stats(width: width, of: amounts),
            textScale: scale,
            direction: direction,
          ),
        );
        final r = tiles(t);
        final reason = '$width wide at text scale $scale';
        expect(r.where((e) => e.top == r.first.top), hasLength(across), reason: reason);
        for (final tile in r) {
          expect(tile.width, moreOrLessEquals((width - 8 * (across - 1)) / across), reason: reason);
        }
        final amount = t.renderObject<RenderParagraph>(find.text('AED 12,756.94'));
        final number = amount.getBoxesForSelection(const TextSelection(baseOffset: 4, extentOffset: 13));
        expect(number.map((box) => box.top).toSet(), hasLength(1), reason: '$reason: the number stays on one line');
      }
    });
  }

  testWidgets('a figure wider than the whole row breaks, one tile to a line', (t) async {
    await t.pumpWidget(
      host(
        stats(
          width: 200,
          of: const [
            SheenStat(value: '1,234,567.89', label: 'Total'),
            SheenStat(value: '3', label: 'Left'),
          ],
        ),
      ),
    );
    expect(t.takeException(), isNull);
    expect(tiles(t).map((e) => e.width), [200, 200]);
  });

  testWidgets('inside a sheet the tiles take the muted surface', (t) async {
    await t.pumpWidget(host(SheenNested(child: stats())));
    final box = t.widget<DecoratedBox>(_tiles().first).decoration as BoxDecoration;
    expect(box.color, t.element(_tiles().first).sheen.colors.surfaceMuted);
  });

  testWidgets('a screen reader hears each tile as its value and label', (t) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(host(stats()));
    expect(find.bySemanticsLabel('12 Done'), findsOneWidget);
    expect(find.bySemanticsLabel('4.9 Rating'), findsOneWidget);
    expect(find.bySemanticsLabel('Done'), findsNothing);
    handle.dispose();
  });

  testWidgets('no stats, nothing drawn', (t) async {
    await t.pumpWidget(host(stats(of: const [])));
    expect(t.getSize(find.byType(SheenStatRow)), const Size(361, 0));
  });
}
