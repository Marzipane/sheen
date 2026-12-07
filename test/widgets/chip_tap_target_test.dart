import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _face = ValueKey('sheen-chip-face');

SheenChip _glyph({
  SheenChipSize size = SheenChipSize.regular,
  SheenTapTargetSize? tapTargetSize,
  VoidCallback? onTap,
}) => tapTargetSize == null
    ? SheenChip.iconOnly(
        icon: SheenIcons.sliders,
        semanticLabel: 'Filters',
        selected: false,
        size: size,
        onTap: onTap ?? () {},
      )
    : SheenChip.iconOnly(
        icon: SheenIcons.sliders,
        semanticLabel: 'Filters',
        selected: false,
        size: size,
        tapTargetSize: tapTargetSize,
        onTap: onTap ?? () {},
      );

/// [child] 20 in from the page's corner, so taps around it stay on the page.
Widget _room(Widget child) => Padding(padding: const EdgeInsets.all(20), child: child);

/// Taps 3 above and 3 below the drawn chip, and 2.5 past its sides (the padded box holds 3 there, its far edge out).
Future<void> _tapAround(WidgetTester t) async {
  final drawn = t.getRect(find.byKey(_face));
  for (final at in [
    drawn.topCenter - const Offset(0, 3),
    drawn.bottomCenter + const Offset(0, 3),
    drawn.centerLeft - const Offset(2.5, 0),
    drawn.centerRight + const Offset(2.5, 0),
  ]) {
    await t.tapAt(at);
  }
}

void main() {
  group('SheenChip.tapTargetSize', () {
    testWidgets('the defaults keep today\'s layout: a glyph alone shrink-wrapped, a labelled chip padded', (t) async {
      await t.pumpWidget(host(_glyph()));
      expect(t.widget<SheenChip>(find.byType(SheenChip)).tapTargetSize, SheenTapTargetSize.shrinkWrap);
      expect(t.getSize(find.byType(SheenChip)), const Size(38, 36));
      await t.pumpWidget(host(SheenChip(label: 'Today', selected: false, onTap: () {})));
      expect(t.widget<SheenChip>(find.byType(SheenChip)).tapTargetSize, SheenTapTargetSize.padded);
      expect(t.getSize(find.byType(SheenChip)).height, SheenSpace.hit);
      expect(t.getSize(find.byKey(_face)).height, 36);
    });

    for (final (size, height) in [(SheenChipSize.regular, 36.0), (SheenChipSize.small, 34.0)]) {
      testWidgets('padded, a glyph alone takes a 44 box and draws its $size capsule in the middle', (t) async {
        await t.pumpWidget(host(_glyph(size: size, tapTargetSize: SheenTapTargetSize.padded)));
        final box = t.getRect(find.byType(SheenChip));
        final drawn = t.getRect(find.byKey(_face));
        expect(box.size, const Size.square(SheenSpace.hit));
        expect(drawn.size, Size(38, height), reason: 'it draws as before');
        expect(drawn.center, box.center);
      });

      testWidgets('a tap 3 outside the drawn $size chip lands when padded and misses by default', (t) async {
        var taps = 0;
        await t.pumpWidget(
          host(_room(_glyph(size: size, tapTargetSize: SheenTapTargetSize.padded, onTap: () => taps++))),
        );
        await _tapAround(t);
        expect(taps, 4);
        taps = 0;
        await t.pumpWidget(host(_room(_glyph(size: size, onTap: () => taps++))));
        await _tapAround(t);
        expect(taps, 0);
        await t.tapAt(t.getRect(find.byKey(_face)).center);
        expect(taps, 1, reason: 'the drawn chip still takes taps');
      });
    }

    for (final dir in TextDirection.values) {
      testWidgets('a badge around a padded glyph sits on the 44 box\'s corner, 3 past and 4 above the capsule ($dir)', (
        t,
      ) async {
        await t.pumpWidget(
          host(
            _room(SheenBadge(count: 2, child: _glyph(tapTargetSize: SheenTapTargetSize.padded))),
            direction: dir,
          ),
        );
        final drawn = t.getRect(find.byKey(_face));
        final badge = t.getRect(find.byKey(const ValueKey('sheen-badge')));
        // a danger count sits 6 past the child's top and 8 past its end; the child is the 44 box
        expect(badge.top, drawn.top - 4 - 6);
        if (dir == TextDirection.ltr) {
          expect(badge.right, drawn.right + 3 + 8);
        } else {
          expect(badge.left, drawn.left - 3 - 8);
        }
      });
    }

    testWidgets('shrink-wrapped, a labelled chip lays out at the capsule it draws and takes taps only there', (
      t,
    ) async {
      var taps = 0;
      await t.pumpWidget(
        host(
          _room(
            SheenChip(
              label: 'Today',
              selected: false,
              tapTargetSize: SheenTapTargetSize.shrinkWrap,
              onTap: () => taps++,
            ),
          ),
        ),
      );
      expect(t.getRect(find.byType(SheenChip)), t.getRect(find.byKey(_face)));
      expect(t.getSize(find.byKey(_face)).height, 36);
      await _tapAround(t);
      expect(taps, 0);
    });

    testWidgets('in a grid cell the cell sets the box, whatever the tap target size', (t) async {
      await t.pumpWidget(
        host(
          SizedBox(
            width: 360,
            child: SheenChipRow(
              layout: SheenChipLayout.grid,
              padding: EdgeInsets.zero,
              children: [
                for (final l in ['09:00', '09:30', '10:00', '10:30', '11:00'])
                  SheenChip(
                    label: l,
                    selected: false,
                    size: SheenChipSize.small,
                    tapTargetSize: SheenTapTargetSize.shrinkWrap,
                    onTap: () {},
                  ),
              ],
            ),
          ),
        ),
      );
      final first = t.getRect(find.byKey(_face).first);
      final fifth = t.getRect(find.byKey(_face).last);
      expect(fifth.top - first.bottom, 8);
      expect(t.getSize(find.byType(SheenChip).first).height, 34 + 8);
    });
  });
}
