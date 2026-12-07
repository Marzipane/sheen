import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';
import 'package:sheen/social.dart';

import '../helpers.dart';

const _face = SheenAvatar(name: 'Sam Lee', size: SheenAvatarSize.small);

/// A face built at run time, so the rows under test are not constant and their asserts run in the test.
Widget face() => _face;

Widget listRow({
  String? icon,
  Widget? leading,
  VoidCallback? onTap,
  SheenRowDensity density = SheenRowDensity.compact,
}) => SizedBox(
  width: 360,
  child: SheenListRow(
    title: 'Sam Lee',
    subtitle: 'Today',
    icon: icon,
    leading: leading,
    onTap: onTap,
    density: density,
  ),
);

Widget tileRow({String? icon, Widget? leading}) => SizedBox(
  width: 360,
  child: SheenTileRow(icon: icon, leading: leading, caption: 'Today', title: 'Sam Lee', subtitle: '3 items'),
);

void main() {
  group('SheenListRow.leading', () {
    testWidgets('sits in the tile\'s place: same row height, same text start, centred on the row', (t) async {
      for (final density in SheenRowDensity.values) {
        // the row animates its padding when the density changes; let it settle
        await t.pumpWidget(host(listRow(icon: SheenIcons.user, density: density)));
        await t.pumpAndSettle();
        final tiled = t.getRect(find.byType(SheenListRow));
        final tiledTitle = t.getRect(find.text('Sam Lee'));
        await t.pumpWidget(host(listRow(leading: _face, density: density)));
        await t.pumpAndSettle();
        final row = t.getRect(find.byType(SheenListRow));
        final face = t.getRect(find.byType(SheenAvatar));
        expect(row.height, tiled.height, reason: '$density');
        expect(t.getRect(find.text('Sam Lee')).left, tiledTitle.left, reason: '$density');
        expect(face.size, const Size.square(30));
        expect(face.center.dy, moreOrLessEquals(row.center.dy));
        expect(face.left, density == SheenRowDensity.compact ? 14 : 16);
      }
    });

    testWidgets('right to left it sits at the right edge', (t) async {
      await t.pumpWidget(host(listRow(leading: _face), direction: TextDirection.rtl));
      final row = t.getRect(find.byType(SheenListRow));
      final face = t.getRect(find.byType(SheenAvatar));
      expect(face.right, row.right - 14);
      expect(face.left - t.getRect(find.text('Sam Lee')).right, greaterThanOrEqualTo(12));
    });

    testWidgets('a wider widget, such as a stack of faces, pushes the text along by its width', (t) async {
      await t.pumpWidget(
        host(
          listRow(
            leading: const SheenAvatarStack(
              names: ['Sam Lee', 'Ana Ruiz'],
              size: SheenAvatarSize.small,
              overlap: SheenAvatarSize.smallOverlap,
            ),
          ),
        ),
      );
      final stack = t.getRect(find.byType(SheenAvatarStack));
      expect(stack.width, 30 + 22);
      expect(t.getRect(find.text('Sam Lee').first).left, stack.right + 12);
    });

    testWidgets('screen readers skip it: a tappable row reads its label once', (t) async {
      final handle = t.ensureSemantics();
      await t.pumpWidget(host(listRow(leading: _face, onTap: () {})));
      expect(t.getSemantics(find.byType(SheenPressable)).label, 'Sam Lee, Today');
      expect(find.bySemanticsLabel('Sam Lee'), findsNothing, reason: 'the face adds no node of its own');
      handle.dispose();
    });

    test('icon and leading together are refused', () {
      expect(() => SheenListRow(title: 'Sam Lee', icon: SheenIcons.user, leading: face()), throwsAssertionError);
    });
  });

  group('SheenTileRow.leading', () {
    testWidgets('sits in the tile\'s place: same height, same text start', (t) async {
      await t.pumpWidget(host(tileRow(icon: SheenIcons.user)));
      final tiled = t.getRect(find.byType(SheenTileRow));
      final tiledTitle = t.getRect(find.text('Sam Lee'));
      await t.pumpWidget(host(tileRow(leading: _face)));
      final row = t.getRect(find.byType(SheenTileRow));
      expect(row.height, tiled.height);
      expect(t.getRect(find.text('Sam Lee')).left, tiledTitle.left);
      expect(t.getRect(find.byType(SheenAvatar)).center.dy, moreOrLessEquals(row.center.dy));
    });

    testWidgets('right to left it sits at the start edge, the right', (t) async {
      await t.pumpWidget(host(tileRow(leading: _face), direction: TextDirection.rtl));
      expect(t.getRect(find.byType(SheenAvatar)).right, t.getRect(find.byType(SheenTileRow)).right);
    });

    test('it takes either icon or leading', () {
      expect(() => SheenTileRow(title: 'Sam Lee', icon: SheenIcons.user, leading: face()), throwsAssertionError);
      final title = ['Sam', 'Lee'].join(' ');
      expect(() => SheenTileRow(title: title), throwsAssertionError);
    });
  });
}
