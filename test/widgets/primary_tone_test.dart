import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// The deal fill of sheen's web pages (`--sheen-deal-fill`), light and dark: the fill of a danger button.
const _dealLight = Color(0xFFC62828), _dealDark = Color(0xFFD93036);

const _white = Color(0xFFFFFFFF);

SheenColors _colors(Brightness b) => b == Brightness.light ? SheenColors.light() : SheenColors.dark();

SheenThemeData _theme(Brightness b) => b == Brightness.light ? SheenThemeData.light() : SheenThemeData.dark();

SheenGlass _glassOf(WidgetTester t, [Finder? of]) =>
    t.widget<SheenGlass>(find.descendant(of: of ?? find.byType(SheenPrimaryButton), matching: find.byType(SheenGlass)));

Color _labelColor(WidgetTester t, String label) => t.widget<Text>(find.text(label)).style!.color!;

/// The shadows of [style] in [color], each at its own strength.
List<BoxShadow> _shadowsIn(SheenGlassStyle style, Color color) => [
  for (final s in style.shadows) s.copyWith(color: color.withValues(alpha: s.color.a)),
];

void main() {
  test('the danger fill is the badge red: --sheen-deal-fill in light and in dark', () {
    expect(SheenColors.light().badge, _dealLight);
    expect(SheenColors.dark().badge, _dealDark);
  });

  group('SheenPrimaryButton.tone', () {
    testWidgets('danger, glass: the theme\'s prominent glass tinted with the deal red, its shadow red, a white label', (
      t,
    ) async {
      for (final b in Brightness.values) {
        await t.pumpWidget(
          host(
            SheenPrimaryButton(label: 'Cancel visit', tone: SheenTone.danger, onPressed: () {}),
            brightness: b,
          ),
        );
        final red = b == Brightness.light ? _dealLight : _dealDark;
        final prominent = _theme(b).glass.prominent;
        final glass = _glassOf(t);
        expect(glass.variant, SheenGlassVariant.prominent, reason: '$b');
        expect(
          glass.style,
          prominent.copyWith(tint: red, shadows: _shadowsIn(prominent, red)),
          reason: '$b',
        );
        expect(_labelColor(t, 'Cancel visit'), _white, reason: '$b');
        expect(t.widget<Text>(find.text('Cancel visit')).style!.fontSize, 17, reason: '$b');
      }
    });

    testWidgets('danger, satin: the satin recipe built on the deal red, a white 16-point label', (t) async {
      for (final b in Brightness.values) {
        await t.pumpWidget(
          host(
            SheenPrimaryButton(
              label: 'Cancel visit',
              tone: SheenTone.danger,
              variant: SheenPrimaryVariant.satin,
              onPressed: () {},
            ),
            brightness: b,
          ),
        );
        final red = b == Brightness.light ? _dealLight : _dealDark;
        expect(_glassOf(t).style, SheenGlassStyle.satin(accent: red), reason: '$b');
        expect(_labelColor(t, 'Cancel visit'), _white, reason: '$b');
        expect(t.widget<Text>(find.text('Cancel visit')).style!.fontSize, 16, reason: '$b');
      }
    });

    testWidgets('danger at the small size keeps the red and the white label', (t) async {
      await t.pumpWidget(
        host(
          SheenPrimaryButton(label: 'Remove', tone: SheenTone.danger, size: SheenButtonSize.small, onPressed: () {}),
        ),
      );
      expect(_glassOf(t).style!.tint, _dealLight);
      expect(_labelColor(t, 'Remove'), _white);
      expect(t.getSize(find.byType(SheenPrimaryButton)).height, SheenControlSize.buttonSmall);
    });

    testWidgets('danger while loading: the spinner before the label on the red, and no taps', (t) async {
      var taps = 0;
      await t.pumpWidget(
        host(SheenPrimaryButton(label: 'Working...', tone: SheenTone.danger, loading: true, onPressed: () => taps++)),
      );
      expect(find.byType(SheenSpinner), findsOneWidget);
      expect(_glassOf(t).style!.tint, _dealLight);
      expect(_labelColor(t, 'Working...'), _white);
      await t.tap(find.byType(SheenPrimaryButton));
      await t.pump();
      expect(taps, 0);
    });

    testWidgets('danger disabled: the red dims to SheenOpacity.disabled, as the accent does', (t) async {
      for (final variant in SheenPrimaryVariant.values) {
        await t.pumpWidget(
          host(SheenPrimaryButton(label: 'Cancel visit', tone: SheenTone.danger, variant: variant, onPressed: null)),
        );
        final dim = t.widget<Opacity>(
          find.descendant(of: find.byType(SheenPrimaryButton), matching: find.byType(Opacity)).first,
        );
        expect(dim.opacity, SheenOpacity.disabled, reason: '$variant');
        expect(_glassOf(t).style!.tint, _dealLight, reason: '$variant');
      }
    });

    testWidgets('danger while held: the red darkens under the pressed overlay', (t) async {
      await t.pumpWidget(host(SheenPrimaryButton(label: 'Cancel visit', tone: SheenTone.danger, onPressed: () {})));
      final gesture = await t.startGesture(t.getCenter(find.byType(SheenPrimaryButton)));
      await t.pump();
      final overlay = find.byWidgetPredicate(
        (w) =>
            w is DecoratedBox &&
            w.decoration is ShapeDecoration &&
            (w.decoration as ShapeDecoration).color == SheenColors.pressedOverlay,
      );
      expect(overlay, findsOneWidget);
      await gesture.up();
      await t.pumpAndSettle();
    });

    testWidgets('danger with Reduce Transparency or high contrast: a solid red capsule', (t) async {
      await t.pumpWidget(
        host(
          Builder(
            builder: (c) => MediaQuery(
              data: MediaQuery.of(c).copyWith(highContrast: true),
              child: SheenPrimaryButton(label: 'Cancel visit', tone: SheenTone.danger, onPressed: () {}),
            ),
          ),
        ),
      );
      final solid = t.widget<DecoratedBox>(
        find.descendant(of: find.byType(SheenGlass), matching: find.byType(DecoratedBox)).first,
      );
      expect((solid.decoration as ShapeDecoration).color, _dealLight);
      // the accent button keeps the accent, as before
      await t.pumpWidget(
        host(
          Builder(
            builder: (c) => MediaQuery(
              data: MediaQuery.of(c).copyWith(highContrast: true),
              child: SheenPrimaryButton(label: 'Continue', onPressed: () {}),
            ),
          ),
        ),
      );
      final accent = t.widget<DecoratedBox>(
        find.descendant(of: find.byType(SheenGlass), matching: find.byType(DecoratedBox)).first,
      );
      expect((accent.decoration as ShapeDecoration).color, SheenColors.light().accent);
    });

    testWidgets('null, the default, and info keep the accent: the theme glass or the satin accent, onAccent', (
      t,
    ) async {
      expect(SheenPrimaryButton(label: 'Continue', onPressed: () {}).tone, isNull);
      for (final b in Brightness.values) {
        for (final tone in [null, SheenTone.info]) {
          await t.pumpWidget(
            host(
              SheenPrimaryButton(label: 'Continue', tone: tone, onPressed: () {}),
              brightness: b,
            ),
          );
          expect(_glassOf(t).style, isNull, reason: '$b $tone');
          expect(_labelColor(t, 'Continue'), _colors(b).onAccent, reason: '$b $tone');
          await t.pumpWidget(
            host(
              SheenPrimaryButton(label: 'Continue', tone: tone, variant: SheenPrimaryVariant.satin, onPressed: () {}),
              brightness: b,
            ),
          );
          expect(_glassOf(t).style, SheenGlassStyle.satin(accent: _colors(b).accent), reason: '$b $tone');
        }
      }
    });

    test('success, warning and neutral have no fill of their own: they assert', () {
      for (final tone in [SheenTone.success, SheenTone.warning, SheenTone.neutral]) {
        expect(
          () => SheenPrimaryButton(label: 'Continue', tone: tone, onPressed: null),
          throwsAssertionError,
          reason: '$tone',
        );
      }
    });
  });

  group('confirm sheet primaryTone', () {
    testWidgets('SheenConfirmSheetBody: danger fills the primary in the deal red, the secondary stays tonal', (
      t,
    ) async {
      for (final b in Brightness.values) {
        await t.pumpWidget(
          host(
            SizedBox(
              width: 390,
              child: SheenConfirmSheetBody(
                title: 'Cancel this visit?',
                message: 'The team is told at once.',
                primaryLabel: 'Cancel visit',
                onPrimary: () {},
                secondaryLabel: 'Not now',
                onSecondary: () {},
                primaryTone: SheenTone.danger,
              ),
            ),
            brightness: b,
          ),
        );
        final red = b == Brightness.light ? _dealLight : _dealDark;
        expect(t.widget<SheenPrimaryButton>(find.byType(SheenPrimaryButton)).tone, SheenTone.danger);
        expect(_glassOf(t).style!.tint, red, reason: '$b');
        expect(_labelColor(t, 'Cancel visit'), _white, reason: '$b');
        expect(_labelColor(t, 'Not now'), _colors(b).text, reason: '$b');
      }
    });

    testWidgets('showSheenConfirmSheet hands primaryTone to the sheet; the primary still answers true', (t) async {
      final answers = <bool?>[];
      t.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        host(
          Builder(
            builder: (c) => GestureDetector(
              onTap: () async => answers.add(
                await showSheenConfirmSheet(
                  context: c,
                  title: 'Cancel this visit?',
                  primaryLabel: 'Cancel visit',
                  secondaryLabel: 'Not now',
                  primaryTone: SheenTone.danger,
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await t.tap(find.text('open'));
      await t.pumpAndSettle();
      expect(t.widget<SheenConfirmSheetBody>(find.byType(SheenConfirmSheetBody)).primaryTone, SheenTone.danger);
      expect(_glassOf(t).style!.tint, _dealLight);
      await t.tap(find.text('Cancel visit'));
      await t.pumpAndSettle();
      expect(answers, [true]);
    });

    testWidgets('null, the default, keeps the accent primary', (t) async {
      await t.pumpWidget(
        host(
          SizedBox(
            width: 390,
            child: SheenConfirmSheetBody(
              title: 'Publish this post?',
              primaryLabel: 'Publish',
              onPrimary: () {},
              secondaryLabel: 'Not now',
              onSecondary: () {},
            ),
          ),
        ),
      );
      expect(t.widget<SheenConfirmSheetBody>(find.byType(SheenConfirmSheetBody)).primaryTone, isNull);
      expect(_glassOf(t).style, isNull);
      expect(_labelColor(t, 'Publish'), SheenColors.light().onAccent);
    });
  });
}
