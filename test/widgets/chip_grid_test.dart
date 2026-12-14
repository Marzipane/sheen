import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// Nine start times, as a grid of equal chips shows them.
const _times = ['09:00', '09:30', '10:00', '10:30', '11:00', '11:30', '12:00', '12:30', '13:00'];

/// The capsule each chip draws, in order.
List<Rect> faces(WidgetTester t) => [
  for (final e in find.byKey(const ValueKey('sheen-chip-face')).evaluate()) t.getRect(find.byWidget(e.widget)),
];

Widget grid({int columns = 4, SheenChipSize size = SheenChipSize.regular}) => SizedBox(
  width: 360,
  child: SheenChipRow(
    layout: SheenChipLayout.grid,
    columns: columns,
    children: [for (final l in _times) SheenChip(label: l, selected: l == '10:00', size: size, onTap: () {})],
  ),
);

void main() {
  testWidgets('four equal cells across: each capsule fills its cell, 8 apart across and down', (t) async {
    await t.pumpWidget(host(grid()));
    expect(find.byType(SingleChildScrollView), findsNothing);
    final f = faces(t);
    // 360 less 16 at each side and three gaps of 8: four cells of 76
    const cell = (360 - 32 - 3 * 8) / 4;
    for (final r in f) {
      expect(r.width, cell);
      expect(r.height, SheenControlSize.chip);
    }
    final tops = f.map((r) => r.top).toSet().toList()..sort();
    expect(tops, hasLength(3), reason: 'nine chips on three rows of four');
    expect(f[0].left, 16);
    expect(f[3].right, 360 - 16);
    expect(f[1].left - f[0].right, 8);
    expect(f[4].top - f[0].bottom, 8, reason: 'the capsules sit 8 apart down as well');
    expect(f[8].left, 16, reason: 'the last row starts at the start edge');
    expect(f[8].width, cell, reason: 'a short last row keeps the cell width');
  });

  testWidgets('the label sits in the middle of its capsule, selected or not', (t) async {
    await t.pumpWidget(host(grid()));
    for (final l in ['09:00', '10:00']) {
      final face = t.getRect(
        find.descendant(of: find.widgetWithText(SheenChip, l), matching: find.byKey(const ValueKey('sheen-chip-face'))),
      );
      expect(t.getRect(find.text(l)).center.dx, moreOrLessEquals(face.center.dx), reason: l);
    }
  });

  testWidgets('columns sets the cells across', (t) async {
    await t.pumpWidget(host(grid(columns: 3)));
    final f = faces(t);
    expect(f.map((r) => r.top).toSet(), hasLength(3));
    expect(f[0].width, (360 - 32 - 2 * 8) / 3);
  });

  testWidgets('one column fewer at the largest text sizes, not before', (t) async {
    await t.pumpWidget(host(grid(), textScale: 1.3));
    expect(faces(t).map((r) => r.top).toSet(), hasLength(3), reason: 'at 1.3 it keeps four across');
    await t.pumpWidget(host(grid(), textScale: 1.35));
    final f = faces(t);
    expect(f.map((r) => r.top).toSet(), hasLength(3), reason: 'nine chips on three rows of three');
    expect(f[0].width, (360 - 32 - 2 * 8) / 3);
    expect(f[3].left, 16, reason: 'the fourth chip starts the second row');
  });

  testWidgets('never more cells across than the widest label fits: every time shows in full', (t) async {
    // at twice the size a time is too wide for three cells of 360 but two still hold it
    await t.pumpWidget(host(grid(), textScale: 2));
    for (final l in _times) {
      expect(t.renderObject<RenderParagraph>(find.text(l)).didExceedMaxLines, isFalse, reason: '$l is cut');
    }
    final f = faces(t);
    expect(f.map((r) => r.top).toSet(), hasLength(5), reason: 'nine chips on five rows of two');
    expect(f[0].width, (360 - 32 - 8) / 2);
    expect(f[2].left, 16, reason: 'the third chip starts the second row');
  });

  testWidgets('a label too wide for any cell takes a whole row', (t) async {
    await t.pumpWidget(host(grid(), textScale: 4));
    final f = faces(t);
    expect(f.map((r) => r.top).toSet(), hasLength(9), reason: 'one chip a row');
    expect(f[0].width, 360 - 32);
  });

  testWidgets('inside a parent that asks its intrinsic height, the grid gives its rows', (t) async {
    await t.pumpWidget(host(IntrinsicHeight(child: grid())));
    expect(t.takeException(), isNull);
    final f = faces(t);
    expect(
      t.getSize(find.byType(IntrinsicHeight)).height,
      moreOrLessEquals(f.last.bottom - f.first.top + 8, epsilon: .5),
    );
  });

  testWidgets("the grid's baseline is its first cell's, so a row aligned by baseline places it right", (t) async {
    await t.pumpWidget(
      host(
        const Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text('Starts'),
            Expanded(child: _Grid()),
          ],
        ),
      ),
    );
    // the paragraph's own baseline, read outside layout
    double baseline(Finder text) =>
        t.getTopLeft(text).dy +
        // ignore: invalid_use_of_protected_member
        t.renderObject<RenderParagraph>(text).computeDistanceToActualBaseline(TextBaseline.alphabetic);
    expect(baseline(find.text('Starts')), moreOrLessEquals(baseline(find.text('09:00'))));
  });

  testWidgets('a single column never drops to none', (t) async {
    await t.pumpWidget(host(grid(columns: 1), textScale: 1.35));
    expect(faces(t).first.width, 360 - 32);
  });

  testWidgets('right to left, the first cell is at the right', (t) async {
    await t.pumpWidget(host(grid(), direction: TextDirection.rtl));
    final f = faces(t);
    expect(f[0].right, t.getRect(find.byType(SheenChipRow)).right - 16);
    expect(f[0].left - f[1].right, 8);
  });

  testWidgets('small chips keep their 34-point capsules in the cells', (t) async {
    await t.pumpWidget(host(grid(size: SheenChipSize.small)));
    for (final r in faces(t)) {
      expect(r.height, SheenControlSize.chipSmall);
    }
  });

  testWidgets('outside a grid a chip keeps its own width', (t) async {
    await t.pumpWidget(host(SheenChip(label: '09:00', selected: false, onTap: () {})));
    final face = t.getRect(find.byKey(const ValueKey('sheen-chip-face')));
    expect(face.width, lessThan(100));
    expect(t.getRect(find.text('09:00')).left - face.left, 14);
  });

  test('the largest text sizes start past 1.3', () {
    expect(SheenType.isLargeText(const TextScaler.linear(1.3)), isFalse);
    expect(SheenType.isLargeText(const TextScaler.linear(1.35)), isTrue);
    expect(SheenType.isLargeText(TextScaler.noScaling), isFalse);
  });
}

/// The grid of [grid] at the width a row gives it.
class _Grid extends StatelessWidget {
  const _Grid();

  @override
  Widget build(BuildContext context) => SheenChipRow(
    layout: SheenChipLayout.grid,
    children: [for (final l in _times) SheenChip(label: l, selected: false, onTap: () {})],
  );
}
