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
    testWidgets('the defaults: a glyph alone and a labelled chip both take a 44 box around the capsule they draw', (
      t,
    ) async {
      await t.pumpWidget(host(_glyph()));
      expect(t.widget<SheenChip>(find.byType(SheenChip)).tapTargetSize, SheenTapTargetSize.padded);
      expect(t.getSize(find.byType(SheenChip)), const Size.square(SheenSpace.hit));
      expect(t.getSize(find.byKey(_face)), const Size(38, 36), reason: 'the capsule stays 38 x 36');
      await t.pumpWidget(host(SheenChip(label: 'Today', selected: false, onTap: () {})));
      expect(t.widget<SheenChip>(find.byType(SheenChip)).tapTargetSize, SheenTapTargetSize.padded);
      expect(t.getSize(find.byType(SheenChip)).height, SheenSpace.hit);
      expect(t.getSize(find.byKey(_face)).height, 36);
    });

    for (final (size, height) in [(SheenChipSize.regular, 36.0), (SheenChipSize.small, 34.0)]) {
      testWidgets('by default and padded, a glyph alone takes a 44 box and draws its $size capsule in the middle', (
        t,
      ) async {
        for (final target in [null, SheenTapTargetSize.padded]) {
          await t.pumpWidget(host(_glyph(size: size, tapTargetSize: target)));
          final box = t.getRect(find.byType(SheenChip));
          final drawn = t.getRect(find.byKey(_face));
          expect(box.size, const Size.square(SheenSpace.hit), reason: '$target');
          expect(drawn.size, Size(38, height), reason: 'it draws as before ($target)');
          expect(drawn.center, box.center, reason: '$target');
        }
      });

      testWidgets('shrink-wrapped, a glyph alone lays out at the $size capsule it draws', (t) async {
        await t.pumpWidget(host(_glyph(size: size, tapTargetSize: SheenTapTargetSize.shrinkWrap)));
        expect(t.getSize(find.byType(SheenChip)), Size(38, height));
        expect(t.getRect(find.byType(SheenChip)), t.getRect(find.byKey(_face)));
      });

      testWidgets('a tap 3 outside the drawn $size chip lands by default and padded, and misses shrink-wrapped', (
        t,
      ) async {
        for (final target in [null, SheenTapTargetSize.padded]) {
          var taps = 0;
          await t.pumpWidget(host(_room(_glyph(size: size, tapTargetSize: target, onTap: () => taps++))));
          await _tapAround(t);
          expect(taps, 4, reason: '$target');
        }
        var taps = 0;
        await t.pumpWidget(
          host(_room(_glyph(size: size, tapTargetSize: SheenTapTargetSize.shrinkWrap, onTap: () => taps++))),
        );
        await _tapAround(t);
        expect(taps, 0);
        await t.tapAt(t.getRect(find.byKey(_face)).center);
        expect(taps, 1, reason: 'the drawn chip still takes taps');
      });
    }

    for (final dir in TextDirection.values) {
      testWidgets('a badge around a glyph alone sits at the capsule\'s corner at every tap target size ($dir)', (
        t,
      ) async {
        for (final size in SheenChipSize.values) {
          for (final target in [null, ...SheenTapTargetSize.values]) {
            // a danger count sits 6 past the capsule's top and 8 past its end, an info count 4 and 4, a dot 2 and 2
            for (final (badged, outTop, outEnd) in [
              (
                SheenBadge(
                  count: 2,
                  child: _glyph(size: size, tapTargetSize: target),
                ),
                6.0,
                8.0,
              ),
              (
                SheenBadge(
                  count: 2,
                  tone: SheenTone.info,
                  child: _glyph(size: size, tapTargetSize: target),
                ),
                4.0,
                4.0,
              ),
              (
                SheenBadge.dot(
                  child: _glyph(size: size, tapTargetSize: target),
                ),
                2.0,
                2.0,
              ),
            ]) {
              final reason = '$size $target ${badged.tone} dot: ${badged.dot}';
              await t.pumpWidget(host(_room(badged), direction: dir));
              final drawn = t.getRect(find.byKey(_face));
              final badge = t.getRect(find.byKey(const ValueKey('sheen-badge')));
              expect(badge.top, drawn.top - outTop, reason: reason);
              if (dir == TextDirection.ltr) {
                expect(badge.right, drawn.right + outEnd, reason: reason);
              } else {
                expect(badge.left, drawn.left - outEnd, reason: reason);
              }
            }
          }
        }
      });
    }

    testWidgets('a badge around a labelled chip keeps its place at the corner of the chip\'s box', (t) async {
      await t.pumpWidget(
        host(
          _room(
            SheenBadge(
              count: 2,
              child: SheenChip(label: 'Today', selected: false, onTap: () {}),
            ),
          ),
        ),
      );
      final box = t.getRect(find.byType(SheenChip));
      final badge = t.getRect(find.byKey(const ValueKey('sheen-badge')));
      expect(badge.top, box.top - 6);
      expect(badge.right, box.right + 8);
    });

    for (final layout in [SheenChipLayout.scroll, SheenChipLayout.wrap]) {
      testWidgets('beside a labelled chip, a $layout row keeps its height and the capsules line up', (t) async {
        for (final size in SheenChipSize.values) {
          Widget row(List<Widget> children) => host(
            SizedBox(
              width: 360,
              child: SheenChipRow(layout: layout, children: children),
            ),
          );
          final labelled = SheenChip(label: 'Today', selected: false, size: size, onTap: () {});
          await t.pumpWidget(row([labelled]));
          final alone = t.getSize(find.byType(SheenChipRow)).height;
          await t.pumpWidget(
            row([
              SheenBadge(
                count: 2,
                tone: SheenTone.info,
                child: _glyph(size: size),
              ),
              labelled,
            ]),
          );
          expect(t.getSize(find.byType(SheenChipRow)).height, alone, reason: '$size');
          final faces = find.byKey(_face);
          expect(t.getRect(faces.at(0)).top, t.getRect(faces.at(1)).top, reason: '$size');
          expect(t.getRect(faces.at(0)).bottom, t.getRect(faces.at(1)).bottom, reason: '$size');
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
