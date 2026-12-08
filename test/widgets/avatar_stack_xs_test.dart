import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';
import 'package:sheen/social.dart';

import '../helpers.dart';

const _people = ['Sam Lee', 'Ana Ruiz', 'Kai Chen', 'Noa Levi'];

String _plus(int n) => '+$n';

Widget _stack({double size = SheenAvatarSize.xs, double? overlap = SheenAvatarSize.xsOverlap, int max = 3}) =>
    SheenAvatarStack(names: _people, size: size, overlap: overlap, max: max, moreLabel: _plus);

/// The width of every ring around a circle of the stack: the faces and the count.
Set<double> _rings(WidgetTester t) => {
  for (final e
      in find
          .descendant(of: find.byType(SheenAvatarStack), matching: find.byType(DecoratedBox))
          .evaluate()
          .map((e) => e.widget as DecoratedBox))
    if (e.decoration case BoxDecoration(border: final Border border)) border.top.width,
};

double _fontOf(WidgetTester t, String text) => t.widget<Text>(find.text(text)).style!.fontSize!;

void main() {
  test('SheenAvatarSize.xs is 18 points, its overlap 7', () {
    expect(SheenAvatarSize.xs, 18);
    expect(SheenAvatarSize.xsOverlap, 7);
  });

  testWidgets('two xs faces: 18 across, the second 7 over the first, 29 by 18 in all', (t) async {
    await t.pumpWidget(
      host(
        const SheenAvatarStack(
          names: ['Sam Lee', 'Ana Ruiz'],
          size: SheenAvatarSize.xs,
          overlap: SheenAvatarSize.xsOverlap,
        ),
      ),
    );
    expect(t.getSize(find.byType(SheenAvatarStack)), const Size(29, 18));
    final faces = find.byType(SheenAvatar);
    expect(t.getSize(faces.first), const Size.square(18));
    expect(t.getTopLeft(faces.at(1)).dx - t.getTopLeft(faces.first).dx, 18 - 7);
  });

  testWidgets('right to left the first face sits at the right and the second 11 to its left', (t) async {
    await t.pumpWidget(
      host(
        const SheenAvatarStack(
          names: ['Sam Lee', 'Ana Ruiz'],
          size: SheenAvatarSize.xs,
          overlap: SheenAvatarSize.xsOverlap,
        ),
        direction: TextDirection.rtl,
      ),
    );
    final stack = t.getRect(find.byType(SheenAvatarStack));
    final first = t.getRect(find.byType(SheenAvatar).first), second = t.getRect(find.byType(SheenAvatar).at(1));
    expect(first.right, stack.right);
    expect(first.left - second.left, 11);
  });

  testWidgets('an xs stack rings its faces and its count with 1.5 points of the ground', (t) async {
    await t.pumpWidget(host(SheenCard(child: _stack())));
    expect(_rings(t), {1.5});
    final rings = find.descendant(
      of: find.byType(SheenAvatarStack),
      matching: find.byWidgetPredicate(
        (w) => w is DecoratedBox && w.decoration is BoxDecoration && (w.decoration as BoxDecoration).border != null,
      ),
    );
    // two faces and the count, each in its ring of the card's surface
    expect(rings, findsNWidgets(3));
    final colors = t.element(find.byType(SheenAvatarStack)).sheen.colors;
    for (final e in rings.evaluate()) {
      expect(((e.widget as DecoratedBox).decoration as BoxDecoration).border!.top.color, colors.surface);
    }
  });

  testWidgets('an xs face sets its initials at 9 points, and the count at 8, bold in the secondary text', (t) async {
    await t.pumpWidget(host(_stack()));
    expect(_fontOf(t, 'SL'), 9);
    expect(_fontOf(t, 'AR'), 9);
    final count = t.widget<Text>(find.text('+2')).style!;
    expect(count.fontSize, 8);
    expect(count.fontWeight, SheenWeight.bold);
    expect(count.color, SheenColors.light().textSecondary);
    expect(t.getSize(find.byKey(const ValueKey('sheen-avatar-more'))), const Size.square(18));
  });

  testWidgets('a lone xs avatar sets its initials at 9 points too', (t) async {
    await t.pumpWidget(host(const SheenAvatar(name: 'Sam Lee', size: SheenAvatarSize.xs)));
    expect(_fontOf(t, 'SL'), 9);
  });

  testWidgets('at a large text size the xs figures and circles keep their sizes', (t) async {
    await t.pumpWidget(host(_stack(), textScale: 2));
    expect(t.getSize(find.byType(SheenAvatarStack)), const Size(18 + 11 * 2, 18));
    expect(t.getSize(find.text('SL')).height, 9);
    expect(t.getSize(find.text('+2')).height, 8);
    expect(t.takeException(), isNull);
  });

  for (final size in [28.0, SheenAvatarSize.small]) {
    testWidgets('a ${size.round()} stack keeps its 2-point ring and the figures it had', (t) async {
      await t.pumpWidget(host(_stack(size: size, overlap: null)));
      expect(_rings(t), {2});
      // since 0.6.22 a small face sets its initials at 12, as the mockups set a 30-point face; other sizes keep 0.38
      expect(_fontOf(t, 'SL'), closeTo(size == SheenAvatarSize.small ? 12 : size * .38, .001));
      expect(_fontOf(t, '+2'), closeTo(size * .35, .001));
      expect(t.getSize(find.byType(SheenAvatarStack)).width, closeTo(size + size * .68 * 2, .001));
      await t.pumpWidget(host(_stack(size: size, overlap: SheenAvatarSize.smallOverlap)));
      expect(t.getSize(find.byType(SheenAvatarStack)).width, size + (size - SheenAvatarSize.smallOverlap) * 2);
    });
  }

  group('in a list row\'s subtitleLeading', () {
    const subtitle = 'Sam & Ana · AED 212.27';
    Widget row() => const SizedBox(
      width: 361,
      child: SheenListRow(
        title: 'Home cleaning',
        subtitle: subtitle,
        subtitleLeading: SheenAvatarStack(
          names: ['Sam Lee', 'Ana Ruiz'],
          size: SheenAvatarSize.xs,
          overlap: SheenAvatarSize.xsOverlap,
        ),
      ),
    );

    testWidgets('the faces sit 4 before the subtitle and centred on its line', (t) async {
      await t.pumpWidget(host(row()));
      final faces = t.getRect(find.byType(SheenAvatarStack)), text = t.getRect(find.text(subtitle));
      expect(text.left - faces.right, SheenSpace.xs);
      expect(faces.center.dy, moreOrLessEquals(text.center.dy, epsilon: .01));
      expect(faces.left, t.getRect(find.text('Home cleaning')).left);
    });

    testWidgets('right to left the faces sit 4 after the subtitle, at the line\'s start on the right', (t) async {
      await t.pumpWidget(host(row(), direction: TextDirection.rtl));
      final faces = t.getRect(find.byType(SheenAvatarStack)), text = t.getRect(find.text(subtitle));
      expect(faces.left - text.right, SheenSpace.xs);
      expect(faces.right, t.getRect(find.text('Home cleaning')).right);
    });
  });
}
