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

/// Where each tile lies in its row.
List<Rect> _placed(WidgetTester t) {
  final row = t.getTopLeft(find.byType(SheenStatRow));
  return [for (final tile in tiles(t)) tile.shift(-row)];
}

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

  testWidgets('at the largest text sizes a label keeps its words whole too', (t) async {
    const long = [
      SheenStat(value: '12', label: 'Recommendations'),
      SheenStat(value: '3', label: 'Left'),
      SheenStat(value: '4.9', label: 'Rating'),
    ];
    for (final direction in TextDirection.values) {
      // the test font's letters are as wide as they are high: the label takes 243 at 1.35 times its 12 points
      await t.pumpWidget(host(stats(of: long), textScale: 1.35, direction: direction));
      expect(tiles(t).map((e) => e.width), [361, 361, 361], reason: '$direction: two tiles would be 176.5 wide');
      expect(wordsSplit(t, find.byType(SheenStatRow)), isEmpty, reason: '$direction');
    }
    // at the usual sizes a figure alone decides: the tiles stay side by side
    await t.pumpWidget(host(stats(of: long)));
    expect(tiles(t).map((e) => e.top).toSet(), hasLength(1));
  });

  // each of these asks its child how wide or how high it would like to be before it lays it out
  final parents = <String, Widget Function(Widget row)>{
    'an IntrinsicHeight': (row) => IntrinsicHeight(child: row),
    'a line of cards of one height': (row) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: row),
          const SizedBox(width: 20, height: 10),
        ],
      ),
    ),
    'a sliver that fills the rest of the screen': (row) =>
        CustomScrollView(slivers: [SliverFillRemaining(hasScrollBody: false, child: row)]),
    'a scroll view as high as its content': (row) => SingleChildScrollView(child: IntrinsicHeight(child: row)),
    'a table with columns as wide as their content': (row) => Table(
      defaultColumnWidth: const IntrinsicColumnWidth(),
      children: [
        TableRow(children: [row]),
      ],
    ),
  };
  const mixed = [
    SheenStat(value: '12', label: 'Done'),
    SheenStat(value: '3', label: 'Left over from the week before last'),
    SheenStat(value: '12,756.94', label: 'Tips'),
  ];
  for (final MapEntry(key: name, value: parent) in parents.entries) {
    testWidgets('lays out in $name, its figures whole', (t) async {
      for (final direction in TextDirection.values) {
        for (final scale in [1.0, 1.35, 2.0]) {
          for (final of in [_stats, mixed]) {
            final reason = '$direction at $scale, ${of.last.value}';
            await t.pumpWidget(
              host(
                SizedBox(
                  width: 420,
                  height: 700,
                  // loose, as a parent that is told its height never asks its child for one
                  child: Align(
                    alignment: AlignmentDirectional.topStart,
                    child: parent(SheenStatRow(stats: of)),
                  ),
                ),
                textScale: scale,
                direction: direction,
              ),
            );
            expect(t.takeException(), isNull, reason: reason);
            expect(
              wordsSplit(t, find.byType(SheenStatRow)).where((word) => word.contains(RegExp(r'\d'))),
              isEmpty,
              reason: reason,
            );
            // the tiles lie as they do on a plain page of the same width
            final drawn = _placed(t);
            final width = t.getSize(find.byType(SheenStatRow)).width;
            await t.pumpWidget(
              host(
                stats(width: width, of: of),
                textScale: scale,
                direction: direction,
              ),
            );
            final plain = _placed(t);
            expect(drawn, hasLength(plain.length), reason: reason);
            for (final (i, tile) in drawn.indexed) {
              expect(tile, rectMoreOrLessEquals(plain[i]), reason: '$reason, tile $i');
            }
          }
        }
      }
    });
  }

  testWidgets('as wide as its content, every tile is on one line with its text unbroken', (t) async {
    for (final scale in [1.0, 1.35, 2.0]) {
      await t.pumpWidget(
        host(
          const UnconstrainedBox(
            alignment: Alignment.topLeft,
            constrainedAxis: Axis.vertical,
            clipBehavior: Clip.hardEdge,
            child: IntrinsicWidth(child: SheenStatRow(stats: _stats)),
          ),
          textScale: scale,
        ),
      );
      final r = tiles(t);
      expect(r.map((e) => e.top).toSet(), hasLength(1), reason: 'at $scale');
      for (final tile in r) {
        expect(tile.width, moreOrLessEquals(r.first.width), reason: 'at $scale');
      }
      expect(wordsSplit(t, find.byType(SheenStatRow)), isEmpty, reason: 'at $scale');
    }
  });

  testWidgets('the sizes it answers before it is laid out are the sizes it takes', (t) async {
    // Flutter then compares every render object's intrinsic sizes and dry layout with its layout
    debugCheckIntrinsicSizes = true;
    try {
      for (final scale in [1.0, 1.35, 2.0]) {
        for (final of in [_stats, mixed]) {
          await t.pumpWidget(
            host(
              SizedBox(
                width: 420,
                child: IntrinsicHeight(child: SheenStatRow(stats: of)),
              ),
              textScale: scale,
            ),
          );
          expect(t.takeException(), isNull, reason: 'at $scale, ${of.last.value}');
          final row = t.renderObject<RenderBox>(find.byType(SheenStatRow));
          expect(row.getDryLayout(const BoxConstraints(maxWidth: 420)), row.size, reason: 'at $scale');
          expect(
            row.getDryBaseline(const BoxConstraints(maxWidth: 420), TextBaseline.alphabetic),
            greaterThan(12),
            reason: "at $scale: the figures' baseline, under the tile's 12",
          );
        }
      }
    } finally {
      debugCheckIntrinsicSizes = false;
    }
  });

  testWidgets('a stat that changes moves the tiles again', (t) async {
    await t.pumpWidget(host(stats()));
    final before = tiles(t).first.height;
    await t.pumpWidget(host(stats(of: [..._stats.take(2), mixed[1]])));
    expect(tiles(t).map((e) => e.height).toSet().single, greaterThan(before), reason: 'the longer label wraps');
    await t.pumpWidget(host(stats(of: mixed)));
    expect(tiles(t).map((e) => e.width), [361, 361, 361], reason: 'the longer figure takes a line of its own');
  });

  testWidgets("a tap reaches a tile's place and the row sits on its first line's text", (t) async {
    for (final direction in TextDirection.values) {
      await t.pumpWidget(host(stats(), textScale: 1.35, direction: direction));
      for (final value in ['12', '3', '4.9']) {
        final path = t.hitTestOnBinding(t.getCenter(find.text(value))).path.map((e) => e.target);
        expect(path, contains(t.renderObject(find.text(value))), reason: '$direction $value');
      }
    }
    await t.pumpWidget(
      host(
        SizedBox(
          width: 420,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              const Text('Today', style: TextStyle(fontSize: 20)),
              Expanded(child: stats()),
            ],
          ),
        ),
      ),
    );
    // the same letters at the same size: the day's word and the first line's figures share a line
    expect(t.getRect(find.text('Today')).bottom, moreOrLessEquals(t.getRect(find.text('12')).bottom, epsilon: 4));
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
