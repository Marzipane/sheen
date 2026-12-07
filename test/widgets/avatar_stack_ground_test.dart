import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';
import 'package:sheen/social.dart';

import '../helpers.dart';

const _people = ['Sam Lee', 'Ana Ruiz', 'Kai Chen', 'Noa Levi', 'Eli Park', 'Ida Berg'];

Widget stack() => SheenAvatarStack(
  names: _people,
  size: SheenAvatarSize.small,
  overlap: SheenAvatarSize.smallOverlap,
  moreLabel: (n) => '+$n',
);

/// The colour of every ring around a circle of the stack: two faces and the count.
Set<Color> rings(WidgetTester t) => {
  for (final e
      in find
          .descendant(of: find.byType(SheenAvatarStack), matching: find.byType(DecoratedBox))
          .evaluate()
          .map((e) => e.widget as DecoratedBox))
    if (e.decoration case BoxDecoration(border: final Border border)) border.top.color,
};

void main() {
  testWidgets('on the page the faces ring with the background, as before', (t) async {
    for (final b in Brightness.values) {
      await t.pumpWidget(host(stack(), brightness: b));
      expect(rings(t), {t.element(find.byType(SheenAvatarStack)).sheen.colors.background}, reason: '$b');
    }
  });

  testWidgets('in a card the faces and the count ring with the card\'s surface', (t) async {
    for (final b in Brightness.values) {
      await t.pumpWidget(host(SheenCard(child: stack()), brightness: b));
      final colors = t.element(find.byType(SheenAvatarStack)).sheen.colors;
      expect(rings(t), {colors.surface}, reason: '$b');
      expect(colors.surface, isNot(colors.background));
    }
  });

  testWidgets('in a list row of a group they ring with the group\'s surface', (t) async {
    await t.pumpWidget(
      host(
        SizedBox(
          width: 360,
          child: SheenListGroup(
            children: [SheenListRow(title: 'Team', leading: stack())],
          ),
        ),
      ),
    );
    expect(rings(t), {t.element(find.byType(SheenAvatarStack)).sheen.colors.surface});
  });

  testWidgets('in a card inside a sheet they ring with the muted surface the card takes there', (t) async {
    await t.pumpWidget(host(SheenNested(child: SheenCard(child: stack()))));
    expect(rings(t), {t.element(find.byType(SheenAvatarStack)).sheen.colors.surfaceMuted});
  });

  testWidgets('a card of its own colour passes that colour', (t) async {
    await t.pumpWidget(host(SheenCard(color: SheenTint.blue, child: stack())));
    expect(rings(t), {SheenTint.blue});
  });

  testWidgets('SheenGround.of is the nearest ground, else the background', (t) async {
    late Color outside, inside;
    await t.pumpWidget(
      host(
        Column(
          children: [
            Builder(
              builder: (c) {
                outside = SheenGround.of(c);
                return const SizedBox();
              },
            ),
            SheenGround(
              color: SheenTint.green,
              child: Builder(
                builder: (c) {
                  inside = SheenGround.of(c);
                  return const SizedBox();
                },
              ),
            ),
          ],
        ),
      ),
    );
    expect(outside, t.element(find.byType(Column)).sheen.colors.background);
    expect(inside, SheenTint.green);
  });
}
