import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// The deal fill of sheen's web pages (`--sheen-deal-fill`), light and dark: the fill of a danger button.
const _dealLight = Color(0xFFC62828), _dealDark = Color(0xFFD93036);

const _white = Color(0xFFFFFFFF);

const _shot = ValueKey('shot');

SheenThemeData _theme(Brightness b) => b == Brightness.light ? SheenThemeData.light() : SheenThemeData.dark();

SheenGlass _glassOf(WidgetTester t) =>
    t.widget<SheenGlass>(find.descendant(of: find.byType(SheenPrimaryButton), matching: find.byType(SheenGlass)));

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

Widget _button({SheenTone? tone, SheenPrimaryVariant variant = SheenPrimaryVariant.flat, String label = 'Cancel'}) =>
    RepaintBoundary(
      key: _shot,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: SizedBox(
          width: 240,
          child: SheenPrimaryButton(label: label, tone: tone, variant: variant, expand: true, onPressed: () {}),
        ),
      ),
    );

void main() {
  group('SheenPrimaryVariant.flat', () {
    testWidgets('danger: a solid deal-red capsule with no sheen, rim or shadow, and a white 16-point label', (t) async {
      for (final b in Brightness.values) {
        for (final d in TextDirection.values) {
          await t.pumpWidget(
            host(
              _button(tone: SheenTone.danger),
              brightness: b,
              direction: d,
            ),
          );
          final red = b == Brightness.light ? _dealLight : _dealDark;
          final glass = _glassOf(t);
          expect(glass.style, SheenGlassStyle.solid(color: red), reason: '$b $d');
          expect(glass.style!.shadows, isEmpty, reason: '$b $d');
          expect(glass.style!.blur, 0, reason: '$b $d');
          final text = t.widget<Text>(find.text('Cancel')).style!;
          expect(text.color, _white, reason: '$b $d');
          expect(text.fontSize, 16, reason: '$b $d');
        }
      }
    });

    testWidgets('accent: a solid accent capsule under the accent label colour', (t) async {
      for (final b in Brightness.values) {
        await t.pumpWidget(host(_button(), brightness: b));
        expect(_glassOf(t).style, SheenGlassStyle.solid(color: _theme(b).colors.accent), reason: '$b');
        expect(t.widget<Text>(find.text('Cancel')).style!.color, _theme(b).colors.onAccent, reason: '$b');
      }
    });

    testWidgets('paints one flat colour from the top edge to the bottom, and nothing around it', (t) async {
      for (final b in Brightness.values) {
        await t.pumpWidget(host(_button(tone: SheenTone.danger), brightness: b));
        final red = b == Brightness.light ? _dealLight : _dealDark;
        final box = t.getRect(find.byType(SheenPrimaryButton)).shift(-t.getTopLeft(find.byKey(_shot)));
        // beside the label (the test font draws squares): just under the top edge, the middle, just over the bottom
        final x = box.left + box.height;
        final colours = await _pixels(t, [
          Offset(x, box.top + 2),
          Offset(x, box.center.dy),
          Offset(x, box.bottom - 2),
          // under the capsule, where a shadow would fall
          Offset(box.center.dx, box.bottom + 6),
        ]);
        expect(colours.take(3), everyElement(red), reason: '$b');
        expect(colours.last.a, 0, reason: '$b: nothing is painted under the capsule');
      }
    });

    testWidgets('the other looks keep their sheen: glass and satin are not flat', (t) async {
      for (final v in [SheenPrimaryVariant.glass, SheenPrimaryVariant.satin]) {
        await t.pumpWidget(host(_button(tone: SheenTone.danger, variant: v)));
        final box = t.getRect(find.byType(SheenPrimaryButton)).shift(-t.getTopLeft(find.byKey(_shot)));
        final colours = await _pixels(t, [Offset(box.left + box.height, box.top + 2)]);
        expect(colours.single, isNot(_dealLight), reason: '$v');
      }
    });

    testWidgets('at the largest text size the label stays whole, left to right and right to left', (t) async {
      for (final d in TextDirection.values) {
        await t.pumpWidget(
          host(
            SizedBox(
              width: 340,
              child: SheenPrimaryButton(
                label: 'Cancel',
                tone: SheenTone.danger,
                variant: SheenPrimaryVariant.flat,
                expand: true,
                onPressed: () {},
              ),
            ),
            direction: d,
            textScale: 3.1,
          ),
        );
        expect(t.takeException(), isNull, reason: '$d');
        expect(t.getSize(find.byType(SheenPrimaryButton)).height, greaterThanOrEqualTo(16 * 3.1), reason: '$d');
      }
    });

    testWidgets('in a SheenActionBar it is 48 high and centred in the bar, as satin is', (t) async {
      await t.pumpWidget(
        host(
          SizedBox(
            width: 360,
            child: SheenActionBar(actionLabel: 'Cancel visit', onAction: () {}, variant: SheenPrimaryVariant.flat),
          ),
        ),
      );
      expect(t.getSize(find.byType(SheenPrimaryButton)).height, SheenControlSize.button);
      expect(t.getSize(find.byType(SheenActionBar)).height, 72);
    });
  });

  group('showSheenConfirmSheet primaryVariant', () {
    Future<void> open(
      WidgetTester t, {
      SheenPrimaryVariant? variant,
      TextDirection direction = TextDirection.ltr,
    }) async {
      t.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      // a new app each time, so no sheet stays open from the last one
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(
        host(
          Builder(
            builder: (c) => GestureDetector(
              onTap: () => variant == null
                  ? showSheenConfirmSheet(
                      context: c,
                      title: 'Cancel this visit?',
                      primaryLabel: 'Cancel visit',
                      secondaryLabel: 'Keep it',
                      primaryTone: SheenTone.danger,
                    )
                  : showSheenConfirmSheet(
                      context: c,
                      title: 'Cancel this visit?',
                      primaryLabel: 'Cancel visit',
                      secondaryLabel: 'Keep it',
                      primaryTone: SheenTone.danger,
                      primaryVariant: variant,
                    ),
              child: const Text('open'),
            ),
          ),
          direction: direction,
        ),
      );
      await t.tap(find.text('open'));
      await t.pumpAndSettle();
    }

    testWidgets('flat: the danger button is the flat red capsule, 48 high, left to right and right to left', (t) async {
      for (final d in TextDirection.values) {
        await open(t, variant: SheenPrimaryVariant.flat, direction: d);
        final button = t.widget<SheenPrimaryButton>(find.byType(SheenPrimaryButton));
        expect(button.variant, SheenPrimaryVariant.flat, reason: '$d');
        expect(button.tone, SheenTone.danger, reason: '$d');
        expect(_glassOf(t).style, SheenGlassStyle.solid(color: _dealLight), reason: '$d');
        expect(t.getSize(find.byType(SheenPrimaryButton)).height, SheenControlSize.button, reason: '$d');
        expect(t.widget<Text>(find.text('Cancel visit')).style!.fontSize, 16, reason: '$d');
      }
    });

    testWidgets('by default the primary button keeps the glass look', (t) async {
      await open(t);
      expect(t.widget<SheenPrimaryButton>(find.byType(SheenPrimaryButton)).variant, SheenPrimaryVariant.glass);
      final body = t.widget<SheenConfirmSheetBody>(find.byType(SheenConfirmSheetBody));
      expect(body.primaryVariant, SheenPrimaryVariant.glass);
    });
  });
}
