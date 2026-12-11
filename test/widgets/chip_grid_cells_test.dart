import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _face = ValueKey('sheen-chip-face');

/// The capsule of the chip labelled [label].
Rect _faceOf(WidgetTester t, String label) =>
    t.getRect(find.descendant(of: find.widgetWithText(SheenChip, label), matching: find.byKey(_face)));

bool _tabular(WidgetTester t, String label) =>
    t.widget<Text>(find.text(label)).style!.fontFeatures?.contains(const FontFeature.tabularFigures()) ?? false;

Widget _row(
  SheenChipLayout layout,
  List<String> labels, {
  double width = 360,
  SheenChipSize size = SheenChipSize.regular,
}) => SizedBox(
  width: width,
  child: SheenChipRow(
    layout: layout,
    padding: EdgeInsets.zero,
    children: [for (final l in labels) SheenChip(label: l, selected: false, size: size, onTap: () {})],
  ),
);

void main() {
  for (final size in SheenChipSize.values) {
    group('a grid cell, $size chips', () {
      testWidgets('the label takes tabular figures', (t) async {
        await t.pumpWidget(host(_row(SheenChipLayout.grid, ['09:00', '11:11'], size: size)));
        expect(_tabular(t, '09:00'), isTrue);
        expect(_tabular(t, '11:11'), isTrue);
      });

      testWidgets('the capsule keeps no room at its sides: a long label spans it edge to edge', (t) async {
        // 120 across, narrower than the label: the grid drops to one cell a row, and the label still fills the capsule
        await t.pumpWidget(host(_row(SheenChipLayout.grid, ['09:00–09:30', '10:00'], width: 120, size: size)));
        final face = _faceOf(t, '09:00–09:30');
        final label = t.getRect(find.text('09:00–09:30'));
        expect(face.width, 120);
        expect(label.left, face.left);
        expect(label.right, face.right);
      });

      testWidgets('right to left, the long label spans the capsule as well', (t) async {
        await t.pumpWidget(
          host(
            _row(SheenChipLayout.grid, ['09:00–09:30', '10:00'], width: 120, size: size),
            direction: TextDirection.rtl,
          ),
        );
        final face = _faceOf(t, '09:00–09:30');
        final label = t.getRect(find.text('09:00–09:30'));
        expect(label.left, face.left);
        expect(label.right, face.right);
      });
    });
  }

  for (final layout in [SheenChipLayout.scroll, SheenChipLayout.wrap]) {
    testWidgets('$layout chips keep their side room and proportional figures', (t) async {
      for (final (size, side) in [(SheenChipSize.regular, 14.0), (SheenChipSize.small, 13.0)]) {
        await t.pumpWidget(host(_row(layout, ['09:00', '11:11'], size: size)));
        expect(_tabular(t, '09:00'), isFalse, reason: '$size');
        final face = _faceOf(t, '09:00');
        final label = t.getRect(find.text('09:00'));
        expect(label.left - face.left, side, reason: '$size');
        expect(face.right - label.right, side, reason: '$size');
      }
    });
  }

  testWidgets('a chip outside any row keeps proportional figures', (t) async {
    await t.pumpWidget(host(SheenChip(label: '09:00', selected: false, onTap: () {})));
    expect(_tabular(t, '09:00'), isFalse);
  });
}
