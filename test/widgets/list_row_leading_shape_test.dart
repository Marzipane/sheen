import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _block = ValueKey('sheen-skeleton-block');
const _avatar = ValueKey('avatar');

/// The shape of the skeleton block standing for the row's leading widget.
ShapeBorder _leadingBlockShape(WidgetTester t) {
  final block = find.ancestor(of: find.byKey(_avatar), matching: find.byKey(_block)).first;
  final box = find.descendant(of: block, matching: find.byType(DecoratedBox)).first;
  return (t.widget<DecoratedBox>(box).decoration as ShapeDecoration).shape;
}

Widget _loading(SheenListRow row) => host(SheenSkeletonScope(label: 'Loading', child: row));

/// A round 40-point avatar, as an app draws a person's photo or initials.
const _round = SizedBox.square(
  key: _avatar,
  dimension: 40,
  child: DecoratedBox(
    decoration: BoxDecoration(shape: BoxShape.circle, color: Color(0xFF8899AA)),
  ),
);

void main() {
  testWidgets('by default a leading widget loads as a block with 7-point corners, as before', (t) async {
    await t.pumpWidget(_loading(const SheenListRow(title: 'Maria', leading: _round)));
    expect(_leadingBlockShape(t), RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)));
  });

  testWidgets('leadingShape circle: a round avatar loads as a circle of its own size', (t) async {
    await t.pumpWidget(_loading(const SheenListRow(title: 'Maria', leading: _round, leadingShape: BoxShape.circle)));
    expect(_leadingBlockShape(t), const CircleBorder());
    expect(
      t.getSize(find.ancestor(of: find.byKey(_avatar), matching: find.byKey(_block)).first),
      const Size.square(40),
    );
  });

  testWidgets('leadingShape changes nothing outside a skeleton scope', (t) async {
    await t.pumpWidget(host(const SheenListRow(title: 'Maria', leading: _round, leadingShape: BoxShape.circle)));
    expect(find.byKey(_block), findsNothing);
    expect(find.byKey(_avatar), findsOneWidget);
  });
}
