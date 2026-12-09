import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _block = ValueKey('sheen-skeleton-block');

/// A glyph, a face and a face: a long first title that takes two lines, as a group of hosts to pick from might be.
List<SheenChoice<String>> _hosts() => const [
  SheenChoice(value: 'any', title: 'Anyone free', detail: 'We pick', icon: SheenIcons.star),
  SheenChoice(
    value: 'ada',
    title: 'Ada',
    detail: '6 trips',
    leading: SheenAvatar(name: 'Ada', size: SheenChoiceGroup.tileLeadingSize, initials: SheenInitials.one),
  ),
  SheenChoice(
    value: 'joan',
    title: 'Joan',
    detail: '2 trips',
    leading: SheenAvatar(name: 'Joan', size: SheenChoiceGroup.tileLeadingSize, initials: SheenInitials.one),
  ),
];

Widget _group({
  String? current = 'ada',
  ValueChanged<String>? onPick,
  List<SheenChoice<String>>? choices,
  double width = 340,
  TextDirection direction = TextDirection.ltr,
  double textScale = 1,
  Brightness brightness = Brightness.light,
  bool scoped = false,
  bool sheet = false,
}) {
  Widget group = SizedBox(
    width: width,
    child: SheenChoiceGroup<String>(
      look: SheenChoiceLook.tiles,
      choices: choices ?? _hosts(),
      current: current,
      onPick: onPick ?? (_) {},
    ),
  );
  if (sheet) group = SheenNested(child: group);
  if (scoped) group = SheenSkeletonScope(label: 'Loading', child: group);
  return host(group, direction: direction, textScale: textScale, brightness: brightness);
}

Finder _tile(int i) => find.byKey(ValueKey('sheen-choice-tile-$i'));

/// The marks, first tile first.
Finder get _marks => find.byKey(const ValueKey('sheen-choice-tile-mark'));

ShapeDecoration _decorationOf(WidgetTester t, Finder f) => t.widget<DecoratedBox>(f).decoration as ShapeDecoration;

RoundedRectangleBorder _cardShape(WidgetTester t, int i) => _decorationOf(t, _tile(i)).shape as RoundedRectangleBorder;

BorderSide _markRing(WidgetTester t, int i) =>
    (_decorationOf(t, find.descendant(of: _marks.at(i), matching: find.byType(DecoratedBox))).shape as CircleBorder)
        .side;

void main() {
  group('SheenChoiceGroup.look', () {
    testWidgets('list, the default, keeps the group one card of rows', (t) async {
      final group = SheenChoiceGroup<String>(choices: _hosts(), onPick: (_) {});
      expect(group.look, SheenChoiceLook.list);
      await t.pumpWidget(host(SizedBox(width: 340, child: group)));
      expect(find.byType(SheenListGroup), findsOneWidget);
      expect(find.byType(SheenListRow), findsNWidgets(3));
      expect(_tile(0), findsNothing);
      // a leading widget takes the row's leading place
      expect(t.widget<SheenListRow>(find.byType(SheenListRow).at(1)).leading, isA<SheenAvatar>());
    });

    testWidgets('tiles: three equal cards across, 8 apart, the cards of a line as tall as the tallest', (t) async {
      await t.pumpWidget(_group());
      expect(find.byType(SheenListGroup), findsNothing);
      final rects = [for (var i = 0; i < 3; i++) t.getRect(_tile(i))];
      for (final r in rects) {
        expect(r.width, moreOrLessEquals((340 - 2 * 8) / 3, epsilon: .01));
        expect(r.top, rects.first.top);
        expect(r.height, rects.first.height);
      }
      expect(rects[1].left - rects[0].right, moreOrLessEquals(8, epsilon: .01));
      expect(rects[2].left - rects[1].right, moreOrLessEquals(8, epsilon: .01));
      // the first title takes two lines: 14, the 44 square, 4, two lines of 15 at 1.5, 4, a caption line of 12 at
      // 1.25, 12 (the test font rounds a line to whole points)
      expect(rects.first.height, moreOrLessEquals(14 + 44 + 4 + 45 + 4 + 15 + 12, epsilon: 1));
    });

    testWidgets('more choices go on to the next line, 8 under, and an empty cell keeps its width', (t) async {
      await t.pumpWidget(
        _group(
          choices: [
            ..._hosts(),
            const SheenChoice(value: 'mia', title: 'Mia', detail: '1 trip'),
          ],
        ),
      );
      final first = t.getRect(_tile(0)), fourth = t.getRect(_tile(3));
      expect(fourth.top - first.bottom, moreOrLessEquals(8, epsilon: .01));
      expect(fourth.left, first.left);
      expect(fourth.width, moreOrLessEquals(first.width, epsilon: .01));
    });

    testWidgets('a card: 20-point corners on the ground with a 1-point ring in the separator colour', (t) async {
      for (final sheet in [false, true]) {
        await t.pumpWidget(_group(sheet: sheet));
        final c = SheenColors.light();
        expect(_decorationOf(t, _tile(0)).color, sheet ? c.surfaceMuted : c.surface);
        expect(_cardShape(t, 0).borderRadius, BorderRadius.circular(20));
        expect(_cardShape(t, 0).side, BorderSide(color: c.separator));
      }
    });

    testWidgets('the current card: a 2-point accent ring, 6 % of the accent over the ground, a 6-point mark', (
      t,
    ) async {
      for (final brightness in Brightness.values) {
        await t.pumpWidget(_group(brightness: brightness));
        final c = brightness == Brightness.light ? SheenColors.light() : SheenColors.dark();
        expect(_cardShape(t, 1).side, BorderSide(color: c.accentText, width: 2));
        expect(_decorationOf(t, _tile(1)).color, Color.alphaBlend(c.accent.withValues(alpha: .06), c.surface));
        expect(_markRing(t, 1), BorderSide(color: c.accentText, width: 6));
        expect(_markRing(t, 0), BorderSide(color: c.textTertiary, width: 2));
        expect(_markRing(t, 2), BorderSide(color: c.textTertiary, width: 2));
      }
    });

    for (final direction in TextDirection.values) {
      testWidgets('the mark is 20 across, 10 in from the top and the start (${direction.name})', (t) async {
        await t.pumpWidget(_group(direction: direction));
        for (var i = 0; i < 3; i++) {
          final card = t.getRect(_tile(i)), mark = t.getRect(_marks.at(i));
          expect(mark.size, const Size(20, 20));
          expect(mark.top - card.top, 10);
          if (direction == TextDirection.ltr) {
            expect(mark.left - card.left, 10);
          } else {
            expect(card.right - mark.right, 10);
          }
        }
        // in right-to-left text the first card is at the right
        final first = t.getRect(_tile(0)), last = t.getRect(_tile(2));
        expect(first.left < last.left, direction == TextDirection.ltr);
      });
    }

    testWidgets('the content is centred: the 44 square 14 down, then the title and the detail, 4 apart', (t) async {
      await t.pumpWidget(_group());
      final card = t.getRect(_tile(1));
      final face = t.getRect(find.byType(SheenAvatar).first);
      expect(face.size, const Size(44, 44));
      expect(face.top - card.top, 14);
      expect(face.center.dx, moreOrLessEquals(card.center.dx, epsilon: .01));
      final title = t.getRect(find.text('Ada')), detail = t.getRect(find.text('6 trips'));
      expect(title.top - face.bottom, 4);
      expect(detail.top - title.bottom, 4);
      expect(title.center.dx, moreOrLessEquals(card.center.dx, epsilon: .01));
      final titleStyle = t.widget<Text>(find.text('Ada')).style!;
      expect(titleStyle.fontSize, 15);
      expect(titleStyle.fontWeight, SheenWeight.bold);
      expect(titleStyle.height, 1.5);
      final detailStyle = t.widget<Text>(find.text('6 trips')).style!;
      expect(detailStyle.fontSize, 12);
      expect(detailStyle.color, SheenColors.light().textSecondary);
    });

    testWidgets('a glyph sits on a 44-point circle in the accent at 12 %, 18 points in the accent text colour', (
      t,
    ) async {
      await t.pumpWidget(_group());
      final c = SheenColors.light();
      final glyph = find.byWidgetPredicate((w) => w is SheenIcon && w.name == SheenIcons.star);
      expect(t.widget<SheenIcon>(glyph).size, 18);
      expect(t.widget<SheenIcon>(glyph).color, c.accentText);
      final circle = find.ancestor(of: glyph, matching: find.byType(DecoratedBox)).first;
      expect(t.getSize(circle), const Size(44, 44));
      expect(_decorationOf(t, circle).shape, const CircleBorder());
      expect(_decorationOf(t, circle).color, c.accent.withValues(alpha: .12));
    });

    testWidgets('a tap anywhere on a card picks it, and a screen reader hears one radio per card', (t) async {
      final handle = t.ensureSemantics();
      final picks = <String>[];
      await t.pumpWidget(_group(onPick: picks.add));
      // the title and the mark only draw: the card under them takes the tap
      await t.tap(find.text('Joan'), warnIfMissed: false);
      await t.tap(_marks.at(0), warnIfMissed: false);
      expect(picks, ['joan', 'any']);
      expect(
        t.getSemantics(_tile(1)),
        isSemantics(label: 'Ada, 6 trips', isChecked: true, isInMutuallyExclusiveGroup: true, hasTapAction: true),
      );
      expect(
        t.getSemantics(_tile(2)),
        isSemantics(label: 'Joan, 2 trips', isChecked: false, isInMutuallyExclusiveGroup: true),
      );
      final group = find.byWidgetPredicate((w) => w is Semantics && w.properties.role == SemanticsRole.radioGroup);
      expect(group, findsOneWidget);
      handle.dispose();
    });

    for (final direction in TextDirection.values) {
      testWidgets('at the largest text fewer cards go across and nothing overflows (${direction.name})', (t) async {
        // a screen tall enough for three cards one under another, as a page's scroll would hold them
        t.view.physicalSize = const Size(800, 3000);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        for (final width in [265.0, 343.0]) {
          await t.pumpWidget(_group(direction: direction, textScale: 3.1, width: width));
          expect(t.takeException(), isNull, reason: 'width $width');
          final first = t.getRect(_tile(0)), second = t.getRect(_tile(1));
          // six times 17 at 3.1 is 316: one card a line at either width
          expect(first.width, moreOrLessEquals(width, epsilon: .01));
          expect(second.top - first.bottom, moreOrLessEquals(8, epsilon: .01));
          for (final text in ['Anyone free', 'We pick', 'Ada']) {
            final title = t.getRect(find.text(text));
            final card = t.getRect(_tile(text == 'Ada' ? 1 : 0));
            expect(card.contains(title.topLeft) && card.contains(title.bottomRight), isTrue, reason: text);
          }
        }
      });
    }

    testWidgets('at a text scale of 1.3 two cards go across', (t) async {
      await t.pumpWidget(_group(textScale: 1.3));
      // six times 17 at 1.3 is 132.6: two across in 340
      expect(t.getRect(_tile(0)).width, moreOrLessEquals((340 - 8) / 2, epsilon: .01));
      expect(t.getRect(_tile(2)).top, greaterThan(t.getRect(_tile(0)).bottom));
    });

    testWidgets('inside a SheenSkeletonScope the cards keep their ground, ring and empty mark, with blocks', (t) async {
      final picks = <String>[];
      await t.pumpWidget(_group(scoped: true, onPick: picks.add));
      final c = SheenColors.light();
      for (var i = 0; i < 3; i++) {
        expect(_decorationOf(t, _tile(i)).color, c.surface);
        expect(_cardShape(t, i).side, BorderSide(color: c.separator));
        expect(_markRing(t, i), BorderSide(color: c.textTertiary, width: 2));
      }
      // the glyph circle is a round block; the titles and details are blocks of their own size
      final glyph = find.byWidgetPredicate((w) => w is SheenIcon && w.name == SheenIcons.star);
      final circle = find.ancestor(of: glyph, matching: find.byKey(_block));
      expect(
        _decorationOf(t, find.descendant(of: circle, matching: find.byType(DecoratedBox)).first).shape,
        const CircleBorder(),
      );
      for (final text in ['Anyone free', 'We pick', 'Ada', '6 trips']) {
        final block = find.ancestor(of: find.text(text), matching: find.byKey(_block));
        expect(block, findsOneWidget, reason: text);
        expect(t.getRect(block), t.getRect(find.text(text)), reason: text);
      }
      await t.tap(_tile(2), warnIfMissed: false);
      expect(picks, isEmpty);
    });
  });

  group('SheenChoiceLook.tiles on phone widths', () {
    /// Three cards on one line, each a third of [width] less the gaps.
    void expectThreeAcross(WidgetTester t, double width, String reason) {
      final rects = [for (var i = 0; i < 3; i++) t.getRect(_tile(i))];
      for (final r in rects) {
        expect(r.top, rects.first.top, reason: reason);
        expect(r.width, moreOrLessEquals((width - 2 * 8) / 3, epsilon: .01), reason: reason);
      }
    }

    // a line exactly three narrowest cards wide used to divide to a hair under 3 and set two and one: the column of a
    // 1080-pixel Android phone at 2.625 (411.43 points less the page's 16 at each side) and of a 428-point phone
    for (final direction in TextDirection.values) {
      for (final width in [1080 / 2.625 - 32, 396.0]) {
        testWidgets('three across in a ${width.toStringAsFixed(2)}-point column (${direction.name})', (t) async {
          await t.pumpWidget(_group(width: width, direction: direction));
          expectThreeAcross(t, width, '$width');
        });
      }

      for (final (physical, ratio) in [(1080.0, 2.625), (1284.0, 3.0)]) {
        final screen = physical / ratio;
        testWidgets('three across on a page of a ${screen.toStringAsFixed(2)}-point phone (${direction.name})', (
          t,
        ) async {
          t.view.devicePixelRatio = ratio;
          t.view.physicalSize = Size(physical, 2400);
          addTearDown(t.view.reset);
          await t.pumpWidget(
            host(
              SheenPage(
                title: 'Who',
                children: [
                  SheenChoiceGroup<String>(
                    look: SheenChoiceLook.tiles,
                    choices: _hosts(),
                    current: 'ada',
                    onPick: (_) {},
                  ),
                ],
              ),
              direction: direction,
            ),
          );
          expect(t.takeException(), isNull);
          final column = t.getSize(find.byType(SheenChoiceGroup<String>)).width;
          expectThreeAcross(t, column, '$screen');
        });
      }
    }

    testWidgets('three across at every half point from 340 to 440', (t) async {
      for (var width = 340.0; width <= 440; width += .5) {
        await t.pumpWidget(_group(width: width));
        expectThreeAcross(t, width, '$width');
      }
    });
  });
}
