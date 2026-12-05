import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';
import 'package:sheen/social.dart';

import '../helpers.dart';

void main() {
  test('SheenSpace.ml is the 14-point half step, outside the grid of values', () {
    expect(SheenSpace.ml, 14);
    expect(SheenSpace.values, isNot(contains(SheenSpace.ml)));
    expect(SheenSpace.values, everyElement(predicate<double>((v) => v % 4 == 0)));
  });

  test('SheenCardInset.tight: 14 at the sides, 12 above and below', () {
    expect(SheenCardInset.tight, const EdgeInsets.symmetric(horizontal: 14, vertical: 12));
  });

  testWidgets('a card with SheenCardInset.tight places its content 14 in and 12 down', (t) async {
    await t.pumpWidget(
      host(
        const SheenCard(
          padding: SheenCardInset.tight,
          child: SizedBox(key: ValueKey('content'), width: 100, height: 20),
        ),
      ),
    );
    expect(
      t.getTopLeft(find.byKey(const ValueKey('content'))) - t.getTopLeft(find.byType(SheenCard)),
      const Offset(14, 12),
    );
  });

  test('SheenAvatarSize.small is 30 points, its overlap 8', () {
    expect(SheenAvatarSize.small, 30);
    expect(SheenAvatarSize.smallOverlap, 8);
  });

  testWidgets('six people at the small size: two faces and a count, 74 by 30', (t) async {
    await t.pumpWidget(
      host(
        SheenAvatarStack(
          names: const ['Maria', 'Joy', 'Ana', 'Lea', 'Rose', 'Mia'],
          size: SheenAvatarSize.small,
          overlap: SheenAvatarSize.smallOverlap,
          moreLabel: (n) => '+$n',
        ),
      ),
    );
    expect(t.getSize(find.byType(SheenAvatarStack)), const Size(74, 30));
    final faces = find.byType(SheenAvatar);
    expect(t.getSize(faces.first), const Size(30, 30));
    expect(t.getTopLeft(faces.at(1)).dx - t.getTopLeft(faces.first).dx, 30 - 8);
  });
}
