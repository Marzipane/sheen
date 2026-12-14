import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// A tappable row with a tile, a title and a value, 360 wide; [density] null leaves the option out.
Widget row({SheenRowDensity? density, String? subtitle, Widget? below, String? icon = SheenIcons.calendar}) => SizedBox(
  width: 360,
  child: density == null
      ? SheenListRow(title: 'Order', subtitle: subtitle, below: below, icon: icon, value: 'Today', onTap: () {})
      : SheenListRow(
          title: 'Order',
          subtitle: subtitle,
          below: below,
          icon: icon,
          value: 'Today',
          onTap: () {},
          density: density,
        ),
);

final calendar = find.byWidgetPredicate((w) => w is SheenIcon && w.name == SheenIcons.calendar);
final chevron = find.byWidgetPredicate((w) => w is SheenIcon && w.name == SheenIcons.chevron);

Rect tileOf(WidgetTester t) {
  final tile = t.getRect(find.ancestor(of: calendar, matching: find.byType(Container)).first);
  expect(tile.size, const Size(30, 30));
  return tile;
}

/// The row's parts from the start edge to the end edge: the tile, the title, the value and the chevron.
({Rect row, Rect tile, Rect title, Rect value, Rect chevron}) partsOf(WidgetTester t) => (
  row: t.getRect(find.byType(SheenListRow)),
  tile: tileOf(t),
  title: t.getRect(find.text('Order')),
  value: t.getRect(find.text('Today')),
  chevron: t.getRect(chevron),
);

/// Checks the side padding and the gaps between the parts, in [direction].
void expectSpacing(WidgetTester t, TextDirection direction, {required double side, required double gap}) {
  final p = partsOf(t);
  final reason = '$direction';
  if (direction == TextDirection.ltr) {
    expect(p.tile.left - p.row.left, side, reason: reason);
    expect(p.title.left - p.tile.right, gap, reason: reason);
    expect(p.value.left - p.title.right, gap, reason: reason);
    expect(p.chevron.left - p.value.right, gap, reason: reason);
    expect(p.row.right - p.chevron.right, side, reason: reason);
  } else {
    expect(p.row.right - p.tile.right, side, reason: reason);
    expect(p.tile.left - p.title.right, gap, reason: reason);
    expect(p.title.left - p.value.right, gap, reason: reason);
    expect(p.value.left - p.chevron.right, gap, reason: reason);
    expect(p.chevron.left - p.row.left, side, reason: reason);
  }
}

void main() {
  group('SheenRowDensity.comfortable', () {
    testWidgets('a one-line row with a tile is 58 high: the tile 14 under the top and 14 over the bottom', (t) async {
      for (final dir in TextDirection.values) {
        await t.pumpWidget(host(row(density: SheenRowDensity.comfortable), direction: dir));
        final p = partsOf(t);
        expect(p.row.height, 58, reason: '$dir');
        expect(p.tile.top - p.row.top, 14, reason: '$dir');
        expect(p.row.bottom - p.tile.bottom, 14, reason: '$dir');
      }
    });

    testWidgets('16 at the sides and 14 between the tile, the title, the value and the chevron, mirrored in Arabic', (
      t,
    ) async {
      for (final dir in TextDirection.values) {
        await t.pumpWidget(host(row(density: SheenRowDensity.comfortable), direction: dir));
        expectSpacing(t, dir, side: 16, gap: 14);
      }
    });

    testWidgets('a taller row keeps 14 above and below its text', (t) async {
      await t.pumpWidget(
        host(
          row(
            density: SheenRowDensity.comfortable,
            subtitle: 'Tue 27 Oct, 12:00',
            below: const SheenStatusPill(label: 'Sent'),
          ),
        ),
      );
      final rowBox = t.getRect(find.byType(SheenListRow));
      expect(t.getRect(find.text('Order')).top - rowBox.top, 14);
      expect(rowBox.bottom - t.getRect(find.byType(SheenStatusPill)).bottom, 14);
    });

    testWidgets('a one-line row without a tile is 54 high: its title on the web row\'s line of 1.5, 14 above and '
        'below, as `.sheen-list-row`', (t) async {
      for (final dir in TextDirection.values) {
        await t.pumpWidget(host(row(density: SheenRowDensity.comfortable, icon: null), direction: dir));
        final rowBox = t.getRect(find.byType(SheenListRow));
        // the text engine sets the line of 25.5 whole, at 26
        expect(rowBox.height, 54, reason: '$dir');
        final title = t.getRect(find.text('Order'));
        expect(title.height, 26, reason: '$dir');
        expect(title.top - rowBox.top, 14, reason: '$dir');
        expect(t.widget<Text>(find.text('Order')).style!.leadingDistribution, TextLeadingDistribution.even);
      }
    });

    testWidgets('a row with a subtitle is 71 high: the title\'s line of 1.5, the subtitle\'s 13 on a line of 1.3', (
      t,
    ) async {
      for (final dir in TextDirection.values) {
        await t.pumpWidget(
          host(
            row(density: SheenRowDensity.comfortable, icon: null, subtitle: 'Tue 27 Oct'),
            direction: dir,
          ),
        );
        // 14, the title's 26, the subtitle's 16.9 set whole at 17, and 14: the web row's 70.4 to the whole point
        expect(t.getSize(find.byType(SheenListRow)).height, 71, reason: '$dir');
        expect(t.getRect(find.text('Tue 27 Oct')).top, t.getRect(find.text('Order')).bottom, reason: '$dir');
      }
    });

    testWidgets('a one-line row with smaller text is still at least 52 high', (t) async {
      await t.pumpWidget(host(row(density: SheenRowDensity.comfortable, icon: null), textScale: .8));
      expect(t.getSize(find.byType(SheenListRow)).height, 52);
    });

    testWidgets('the value sets on the same line of 1.5 as the title', (t) async {
      await t.pumpWidget(host(row(density: SheenRowDensity.comfortable, icon: null)));
      final value = t.widgetList<Text>(find.byType(Text)).firstWhere((x) => x.data != 'Order' && x.data != null);
      expect(value.style!.height, closeTo(1.5, 1e-9));
    });

    testWidgets('at a larger text size each line keeps the 3.4 points of room the 1.5 adds at the usual size', (
      t,
    ) async {
      for (final scale in [1.5, 3.1]) {
        await t.pumpWidget(host(row(density: SheenRowDensity.comfortable, icon: null), textScale: scale));
        final style = t.widget<Text>(find.text('Order')).style!;
        // the type's own 1.3 line at the larger size, and the usual size's room on top
        expect(style.height! * 17 * scale, closeTo(1.3 * 17 * scale + 3.4, 1e-6), reason: '$scale');
      }
    });
  });

  group('SheenRowDensity.medium', () {
    testWidgets('a one-line row with a tile is 54 high: the tile 12 under the top and 12 over the bottom', (t) async {
      for (final dir in TextDirection.values) {
        await t.pumpWidget(host(row(density: SheenRowDensity.medium), direction: dir));
        final p = partsOf(t);
        expect(p.row.height, 54, reason: '$dir');
        expect(p.tile.top - p.row.top, 12, reason: '$dir');
        expect(p.row.bottom - p.tile.bottom, 12, reason: '$dir');
      }
    });

    testWidgets('16 at the sides and 12 between the tile, the title, the value and the chevron, mirrored in Arabic', (
      t,
    ) async {
      for (final dir in TextDirection.values) {
        await t.pumpWidget(host(row(density: SheenRowDensity.medium), direction: dir));
        expectSpacing(t, dir, side: 16, gap: 12);
      }
    });

    testWidgets('a taller row keeps 12 above and below its text', (t) async {
      await t.pumpWidget(
        host(
          row(
            density: SheenRowDensity.medium,
            subtitle: 'Tue 27 Oct, 12:00',
            below: const SheenStatusPill(label: 'Sent'),
          ),
        ),
      );
      final rowBox = t.getRect(find.byType(SheenListRow));
      expect(t.getRect(find.text('Order')).top - rowBox.top, 12);
      expect(rowBox.bottom - t.getRect(find.byType(SheenStatusPill)).bottom, 12);
    });

    testWidgets('a one-line row without a tile is at least 52 high', (t) async {
      await t.pumpWidget(host(row(density: SheenRowDensity.medium, icon: null)));
      expect(t.getSize(find.byType(SheenListRow)).height, 52);
    });
  });

  group('SheenRowDensity.compact, the default', () {
    testWidgets('a one-line row with a tile stays 50 high, its tile centred', (t) async {
      for (final density in [null, SheenRowDensity.compact]) {
        await t.pumpWidget(host(row(density: density)));
        final p = partsOf(t);
        expect(p.row.height, 50, reason: '$density');
        expect(p.tile.top - p.row.top, 10, reason: '$density');
      }
    });

    testWidgets('14 at the sides and 12 between the parts, mirrored in Arabic', (t) async {
      for (final density in [null, SheenRowDensity.compact]) {
        for (final dir in TextDirection.values) {
          await t.pumpWidget(host(row(density: density), direction: dir));
          expectSpacing(t, dir, side: 14, gap: 12);
        }
      }
    });

    testWidgets('a taller row keeps 6 above and below its text', (t) async {
      await t.pumpWidget(
        host(
          row(
            subtitle: 'Tue 27 Oct, 12:00',
            below: const SheenStatusPill(label: 'Sent'),
          ),
        ),
      );
      final rowBox = t.getRect(find.byType(SheenListRow));
      expect(t.getRect(find.text('Order')).top - rowBox.top, 6);
      expect(rowBox.bottom - t.getRect(find.byType(SheenStatusPill)).bottom, 6);
    });

    testWidgets('a one-line row without a tile is at least 50 high', (t) async {
      await t.pumpWidget(host(row(icon: null)));
      expect(t.getSize(find.byType(SheenListRow)).height, 50);
    });
  });

  testWidgets('in a group the line between rows spans the rows, at every density', (t) async {
    for (final density in SheenRowDensity.values) {
      await t.pumpWidget(
        host(
          SizedBox(
            width: 360,
            child: SheenListGroup(
              children: [
                SheenListRow(title: 'Order', icon: SheenIcons.calendar, onTap: () {}, density: density),
                SheenListRow(title: 'Delivery', icon: SheenIcons.calendar, onTap: () {}, density: density),
              ],
            ),
          ),
        ),
      );
      final line = t.getRect(
        find.descendant(
          of: find.byType(SheenListGroup),
          matching: find.byWidgetPredicate((w) => w is SizedBox && w.height == .5),
        ),
      );
      final first = t.getRect(find.byType(SheenListRow).first);
      expect(line.left, first.left, reason: '$density');
      expect(line.right, first.right, reason: '$density');
      expect(line.top, first.bottom, reason: '$density');
    }
  });
}
