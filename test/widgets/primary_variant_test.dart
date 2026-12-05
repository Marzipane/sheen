import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

void main() {
  SheenGlass glassOf(WidgetTester t) =>
      t.widget<SheenGlass>(find.descendant(of: find.byType(SheenPrimaryButton), matching: find.byType(SheenGlass)));

  test('the satin recipe: the web button, one to one', () {
    const accent = Color(0xFF0A5FE0);
    final s = SheenGlassStyle.satin(accent: accent);
    expect(s.tint, accent);
    expect(s.body, const [Color.fromRGBO(255, 255, 255, .1), Color.fromRGBO(255, 255, 255, 0)]);
    expect(s.bodyStops, const [0, .6]);
    expect(s.blur, 0);
    expect(s.innerTop, const Color.fromRGBO(255, 255, 255, .3));
    expect(s.innerTopWidth, .5);
    expect(s.innerBottom, isNull);
    expect(s.highlight, isNull);
    expect(s.rim, const [
      Color.fromRGBO(255, 255, 255, .3),
      Color.fromRGBO(255, 255, 255, .08),
      Color.fromRGBO(255, 255, 255, .12),
    ]);
    expect(s.rimStops, const [0, .5, 1]);
    expect(s.rimAngle, 170);
    expect(s.shadows, [SheenGlassStyle.cssShadow(0, 6, 16, accent.withValues(alpha: .24))]);
  });

  testWidgets('variant satin draws the satin recipe from the theme accent and a 16/600 label', (t) async {
    for (final b in Brightness.values) {
      await t.pumpWidget(
        host(
          SheenPrimaryButton(label: 'Start cleaning', onPressed: () {}, variant: SheenPrimaryVariant.satin),
          brightness: b,
        ),
      );
      final colors = b == Brightness.light ? SheenColors.light() : SheenColors.dark();
      expect(glassOf(t).style, SheenGlassStyle.satin(accent: colors.accent), reason: '$b');
      final label = t.widget<Text>(find.text('Start cleaning')).style!;
      expect(label.fontSize, 16);
      expect(label.fontWeight, FontWeight.w600);
      expect(label.color, colors.onAccent);
    }
  });

  testWidgets('by default the button keeps the theme glass and the 17-point label', (t) async {
    await t.pumpWidget(host(SheenPrimaryButton(label: 'Continue', onPressed: () {})));
    expect(glassOf(t).style, isNull);
    expect(glassOf(t).variant, SheenGlassVariant.prominent);
    expect(t.widget<Text>(find.text('Continue')).style!.fontSize, 17);
    expect(t.getSize(find.byType(SheenPrimaryButton)).height, 50);
  });

  testWidgets('a disabled satin button dims as the glass one does', (t) async {
    await t.pumpWidget(
      host(const SheenPrimaryButton(label: 'Start', onPressed: null, variant: SheenPrimaryVariant.satin)),
    );
    final dim = t.widget<Opacity>(
      find.descendant(of: find.byType(SheenPrimaryButton), matching: find.byType(Opacity)).first,
    );
    expect(dim.opacity, SheenOpacity.disabled);
  });

  group('SheenActionBar', () {
    Widget bar(SheenPrimaryVariant variant, {String? value}) => SizedBox(
      width: 358,
      child: SheenActionBar(value: value, actionLabel: 'Start cleaning', onAction: () {}, variant: variant),
    );

    testWidgets('satin alone: a 48 high button centred in the 72 bar, 22 from the start, 10 from the end', (t) async {
      for (final dir in TextDirection.values) {
        await t.pumpWidget(host(bar(SheenPrimaryVariant.satin), direction: dir));
        final box = t.getRect(find.byType(SheenActionBar));
        final button = t.getRect(find.byType(SheenPrimaryButton));
        expect(box.height, 72, reason: '$dir');
        expect(button.height, 48, reason: '$dir');
        expect(button.top - box.top, 12, reason: '$dir');
        final start = dir == TextDirection.ltr ? button.left - box.left : box.right - button.right;
        final end = dir == TextDirection.ltr ? box.right - button.right : button.left - box.left;
        expect(start, 22, reason: '$dir');
        expect(end, SheenControlSize.actionBarInset, reason: '$dir');
        expect(t.widget<SheenPrimaryButton>(find.byType(SheenPrimaryButton)).variant, SheenPrimaryVariant.satin);
      }
    });

    testWidgets('satin with a figure: the button is 48 high in the 72 bar', (t) async {
      await t.pumpWidget(host(bar(SheenPrimaryVariant.satin, value: 'AED 240')));
      expect(t.getSize(find.byType(SheenActionBar)).height, 72);
      expect(t.getSize(find.byType(SheenPrimaryButton)).height, 48);
      expect(t.widget<SheenPrimaryButton>(find.byType(SheenPrimaryButton)).variant, SheenPrimaryVariant.satin);
    });

    testWidgets('by default the button stays 52 high, 10 in from every edge of a bar it fills', (t) async {
      await t.pumpWidget(host(bar(SheenPrimaryVariant.glass)));
      final box = t.getRect(find.byType(SheenActionBar));
      final button = t.getRect(find.byType(SheenPrimaryButton));
      expect(button.height, 52);
      expect(box.height, 72);
      expect(button.left - box.left, 10);
      expect(box.right - button.right, 10);
      await t.pumpWidget(host(bar(SheenPrimaryVariant.glass, value: 'AED 240')));
      expect(t.getSize(find.byType(SheenPrimaryButton)).height, 52);
      expect(t.widget<SheenPrimaryButton>(find.byType(SheenPrimaryButton)).variant, SheenPrimaryVariant.glass);
    });
  });
}
