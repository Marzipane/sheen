import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _shot = ValueKey('shot');
const _block = ValueKey('sheen-skeleton-block');

/// The decoration of the card that [of] finds.
BoxDecoration _cardOf(WidgetTester t, Finder of) =>
    t.widget<Container>(find.descendant(of: of, matching: find.byType(Container)).first).decoration! as BoxDecoration;

/// The shape of the skeleton block that stands for the text [text].
ShapeBorder _blockShape(WidgetTester t, String text) {
  final block = find.ancestor(of: find.text(text), matching: find.byKey(_block)).first;
  final d = t.widget<DecoratedBox>(find.descendant(of: block, matching: find.byType(DecoratedBox)).first).decoration;
  return (d as ShapeDecoration).shape;
}

/// The colours of the shot at [points], in the shot's own coordinates.
Future<List<Color>> _pixels(WidgetTester t, List<Offset> points) async {
  final capture = t.renderObject<RenderRepaintBoundary>(find.byKey(_shot)).toImage();
  return (await t.runAsync(() async {
    final image = await capture;
    final data = await image.toByteData();
    final out = [
      for (final p in points)
        () {
          final v = data!.getUint32((p.dy.floor() * image.width + p.dx.floor()) * 4);
          return Color((v & 0xFF) << 24 | v >> 8);
        }(),
    ];
    image.dispose();
    return out;
  }))!;
}

const _rows = [
  SheenListRow(title: 'Deep clean', subtitle: 'Every room, 4 hours'),
  SheenListRow(title: 'Regular clean', subtitle: 'Kitchen and baths, 2 hours'),
];

final _choices = [
  const SheenChoice(value: 1, title: 'Weekly', detail: 'Same pro each time'),
  const SheenChoice(value: 2, title: 'Once', detail: 'Pick any day'),
];

void main() {
  group('SheenCardShadow', () {
    for (final dir in TextDirection.values) {
      testWidgets('a list group keeps the card\'s soft shadow by default, and none with SheenCardShadow.none ($dir)', (
        t,
      ) async {
        await t.pumpWidget(
          host(
            const SizedBox(width: 340, child: SheenListGroup(children: _rows)),
            direction: dir,
          ),
        );
        expect(_cardOf(t, find.byType(SheenListGroup)).boxShadow, SheenCard.lightShadow);
        await t.pumpWidget(
          host(
            const SizedBox(
              width: 340,
              child: SheenListGroup(shadow: SheenCardShadow.none, children: _rows),
            ),
            direction: dir,
          ),
        );
        final card = _cardOf(t, find.byType(SheenListGroup));
        expect(card.boxShadow, isNull);
        expect(card.color, SheenColors.light().surface, reason: 'the ground stays the card\'s');
        expect(card.borderRadius, BorderRadius.circular(20));
      });
    }

    testWidgets('a flat group paints nothing past its edge', (t) async {
      await t.pumpWidget(
        host(
          const RepaintBoundary(
            key: _shot,
            child: Padding(
              padding: EdgeInsets.all(24),
              child: SizedBox(
                width: 300,
                child: SheenListGroup(shadow: SheenCardShadow.none, children: _rows),
              ),
            ),
          ),
        ),
      );
      final group = t.getRect(find.byType(SheenListGroup)).shift(-t.getTopLeft(find.byKey(_shot)));
      final colours = await _pixels(t, [
        Offset(group.center.dx, group.bottom + 6),
        Offset(group.center.dx, group.bottom + 2),
      ]);
      expect(colours.map((c) => c.a), everyElement(0));
    });

    testWidgets('a card takes it too; in dark and in a sheet a card has no shadow either way', (t) async {
      await t.pumpWidget(host(const SheenCard(shadow: SheenCardShadow.none, child: SizedBox(width: 100, height: 40))));
      expect(_cardOf(t, find.byType(SheenCard)).boxShadow, isNull);
      await t.pumpWidget(host(const SheenCard(child: SizedBox(width: 100, height: 40)), brightness: Brightness.dark));
      expect(_cardOf(t, find.byType(SheenCard)).boxShadow, isNull);
    });

    testWidgets('a choice group hands it to its list', (t) async {
      for (final (shadow, expected) in [
        (null, SheenCard.lightShadow),
        (SheenCardShadow.soft, SheenCard.lightShadow),
        (SheenCardShadow.none, null),
      ]) {
        await t.pumpWidget(
          host(
            SizedBox(
              width: 340,
              child: shadow == null
                  ? SheenChoiceGroup<int>(choices: _choices, current: 1, onPick: (_) {})
                  : SheenChoiceGroup<int>(choices: _choices, current: 1, onPick: (_) {}, shadow: shadow),
            ),
          ),
        );
        expect(t.widget<SheenListGroup>(find.byType(SheenListGroup)).shadow, shadow ?? SheenCardShadow.soft);
        expect(_cardOf(t, find.byType(SheenListGroup)).boxShadow, expected, reason: '$shadow');
      }
    });
  });

  group('a list row with a subtitle in a SheenSkeletonScope', () {
    for (final dir in TextDirection.values) {
      testWidgets('the title and subtitle bars stand apart, the row\'s ground between them ($dir)', (t) async {
        await t.pumpWidget(
          host(
            const RepaintBoundary(
              key: _shot,
              child: SizedBox(
                width: 340,
                child: SheenSkeletonScope(
                  label: 'Loading',
                  child: SheenListGroup(children: _rows),
                ),
              ),
            ),
            direction: dir,
          ),
        );
        expect(_blockShape(t, 'Deep clean'), const SheenSkeletonLineShape());
        expect(_blockShape(t, 'Every room, 4 hours'), const SheenSkeletonLineShape());
        final origin = t.getTopLeft(find.byKey(_shot));
        final title = t.getRect(find.text('Deep clean')).shift(-origin);
        final subtitle = t.getRect(find.text('Every room, 4 hours')).shift(-origin);
        expect(title.bottom, subtitle.top, reason: 'the two lines stack with no space between them');
        final x = dir == TextDirection.ltr ? title.left + 4 : title.right - 4;
        final colours = await _pixels(t, [
          Offset(x, title.center.dy),
          Offset(x, title.bottom),
          Offset(x, subtitle.center.dy),
        ]);
        final light = SheenColors.light();
        expect(colours, [light.track, light.surface, light.track]);
      });
    }

    testWidgets('a list of choices with details: each row\'s two bars stand apart', (t) async {
      await t.pumpWidget(
        host(
          RepaintBoundary(
            key: _shot,
            child: SizedBox(
              width: 340,
              child: SheenSkeletonScope(
                label: 'Loading',
                child: SheenChoiceGroup<int>(choices: _choices, current: 1, onPick: (_) {}),
              ),
            ),
          ),
        ),
      );
      final origin = t.getTopLeft(find.byKey(_shot));
      for (final (title, detail) in [('Weekly', 'Same pro each time'), ('Once', 'Pick any day')]) {
        expect(_blockShape(t, title), const SheenSkeletonLineShape(), reason: title);
        expect(_blockShape(t, detail), const SheenSkeletonLineShape(), reason: detail);
        final top = t.getRect(find.text(title)).shift(-origin);
        final colours = await _pixels(t, [Offset(top.left + 4, top.bottom)]);
        expect(colours.single, SheenColors.light().surface, reason: title);
      }
    });

    testWidgets('a one-line row keeps the plain block: nothing stacks on it', (t) async {
      await t.pumpWidget(
        host(
          const SizedBox(
            width: 340,
            child: SheenSkeletonScope(
              label: 'Loading',
              child: SheenListGroup(children: [SheenListRow(title: 'Deep clean')]),
            ),
          ),
        ),
      );
      expect(_blockShape(t, 'Deep clean'), RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)));
    });
  });
}
