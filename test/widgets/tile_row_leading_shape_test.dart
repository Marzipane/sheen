import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _block = ValueKey('sheen-skeleton-block');
const _avatar = ValueKey('avatar');

Finder _leadingBlock() => find.ancestor(of: find.byKey(_avatar), matching: find.byKey(_block)).first;

/// The shape of the skeleton block standing for the row's leading widget.
ShapeBorder _leadingBlockShape(WidgetTester t) {
  final box = find.descendant(of: _leadingBlock(), matching: find.byType(DecoratedBox)).first;
  return (t.widget<DecoratedBox>(box).decoration as ShapeDecoration).shape;
}

Widget _loading(SheenTileRow row, {TextDirection direction = TextDirection.ltr, double textScale = 1}) => host(
  SizedBox(
    width: 360,
    child: SheenSkeletonScope(label: 'Loading', child: row),
  ),
  direction: direction,
  textScale: textScale,
);

/// A round 30-point avatar, the glyph tile's height, as an app draws a person's photo or initials.
const _round = SizedBox.square(
  key: _avatar,
  dimension: 30,
  child: DecoratedBox(
    decoration: BoxDecoration(shape: BoxShape.circle, color: Color(0xFF8899AA)),
  ),
);

void main() {
  testWidgets('by default a leading widget loads as a block with 7-point corners, as before', (t) async {
    await t.pumpWidget(_loading(const SheenTileRow(title: 'Maria', caption: 'Your pro', leading: _round)));
    expect(_leadingBlockShape(t), RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)));
  });

  testWidgets('leadingShape circle: a round avatar loads as a circle of its own size, at the start', (t) async {
    for (final direction in TextDirection.values) {
      await t.pumpWidget(
        _loading(
          const SheenTileRow(title: 'Maria', caption: 'Your pro', leading: _round, leadingShape: BoxShape.circle),
          direction: direction,
        ),
      );
      expect(_leadingBlockShape(t), const CircleBorder(), reason: '$direction');
      final block = t.getRect(_leadingBlock());
      expect(block.size, const Size.square(30), reason: '$direction');
      final row = t.getRect(find.byType(SheenTileRow));
      if (direction == TextDirection.ltr) {
        expect(block.left, row.left, reason: '$direction');
      } else {
        expect(block.right, row.right, reason: '$direction');
      }
    }
  });

  testWidgets('leadingShape circle keeps the circle at the largest text size', (t) async {
    await t.pumpWidget(
      _loading(
        const SheenTileRow(
          title: 'Maria Santos',
          caption: 'Your pro',
          subtitle: 'Arrives at 10:00',
          leading: _round,
          leadingShape: BoxShape.circle,
        ),
        textScale: largestTextScale,
      ),
    );
    expect(t.takeException(), isNull);
    expect(_leadingBlockShape(t), const CircleBorder());
  });

  testWidgets('leadingShape changes nothing outside a skeleton scope, nor with a glyph tile', (t) async {
    await t.pumpWidget(host(const SheenTileRow(title: 'Maria', leading: _round, leadingShape: BoxShape.circle)));
    expect(find.byKey(_block), findsNothing);
    expect(find.byKey(_avatar), findsOneWidget);
    await t.pumpWidget(
      _loading(const SheenTileRow(title: 'Team meeting', icon: SheenIcons.calendar, leadingShape: BoxShape.circle)),
    );
    expect(t.takeException(), isNull);
  });
}
