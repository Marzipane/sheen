import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// Nine start times, as a grid of equal chips shows them.
const _times = ['09:00', '09:30', '10:00', '10:30', '11:00', '11:30', '12:00', '12:30', '13:00'];

const _face = ValueKey('sheen-chip-face');

/// The capsule each chip draws, in order.
List<Rect> _faces(WidgetTester t) => [
  for (var i = 0; i < find.byKey(_face).evaluate().length; i++) t.getRect(find.byKey(_face).at(i)),
];

Widget _grid(SheenChipSize size, {double spacing = 8, void Function(String)? onTap}) => SizedBox(
  width: 360,
  child: SheenChipRow(
    layout: SheenChipLayout.grid,
    spacing: spacing,
    padding: EdgeInsets.zero,
    children: [
      for (final l in _times) SheenChip(label: l, selected: l == '10:00', size: size, onTap: () => onTap?.call(l)),
    ],
  ),
);

void main() {
  for (final (size, capsule) in [
    (SheenChipSize.regular, SheenControlSize.chip),
    (SheenChipSize.small, SheenControlSize.chipSmall),
  ]) {
    group('SheenChipLayout.grid, $size chips', () {
      testWidgets('the capsules sit 8 apart across and down', (t) async {
        await t.pumpWidget(host(_grid(size)));
        final f = _faces(t);
        for (final r in f) {
          expect(r.height, capsule);
        }
        expect(f[1].left - f[0].right, 8, reason: 'across');
        expect(f[2].left - f[1].right, 8, reason: 'across');
        expect(f[4].top - f[0].bottom, 8, reason: 'down, first to second row');
        expect(f[8].top - f[4].bottom, 8, reason: 'down, second to third row');
      });

      testWidgets('a wider spacing keeps the capsules that far apart, across and down', (t) async {
        await t.pumpWidget(host(_grid(size, spacing: 12)));
        final f = _faces(t);
        expect(f[1].left - f[0].right, 12);
        expect(f[4].top - f[0].bottom, 12);
      });

      testWidgets('the grid reaches 4 above its first capsule and 4 below its last', (t) async {
        await t.pumpWidget(host(_grid(size)));
        final grid = t.getRect(find.byType(SheenChipRow));
        final f = _faces(t);
        expect(f.first.top - grid.top, 4);
        expect(grid.bottom - f.last.bottom, 4);
        expect(grid.height, 3 * capsule + 2 * 8 + 2 * 4);
      });

      testWidgets('a tap in the gap between two rows lands on one of their chips', (t) async {
        final taps = <String>[];
        await t.pumpWidget(host(_grid(size, onTap: taps.add)));
        final f = _faces(t);
        await t.tapAt(Offset(f[0].center.dx, (f[0].bottom + f[4].top) / 2));
        expect(taps, hasLength(1));
        expect(taps.single, anyOf('09:00', '11:00'));
      });
    });
  }
}
