import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

Widget screen({
  SheenStatusHero hero = SheenStatusHero.circle,
  SheenTone tone = SheenTone.info,
  SheenPrimaryPlacement placement = SheenPrimaryPlacement.content,
  SheenPrimaryVariant primaryVariant = SheenPrimaryVariant.glass,
  Widget? aboveIcon,
  VoidCallback? onPrimary,
  bool loading = false,
  String? secondaryLabel,
}) => SizedBox(
  width: 390,
  height: 600,
  child: SheenStatusScreen(
    icon: SheenIcons.download,
    title: 'Please update',
    message: 'This version stopped working.',
    tone: tone,
    hero: hero,
    aboveIcon: aboveIcon,
    primaryLabel: 'Update now',
    onPrimary: onPrimary ?? () {},
    primaryLoading: loading,
    primaryPlacement: placement,
    primaryVariant: primaryVariant,
    secondaryLabel: secondaryLabel,
    onSecondary: () {},
  ),
);

final _hero = find.byWidgetPredicate((w) => w is SheenIcon && w.name == SheenIcons.download);

/// The box that holds the glyph: the nearest Container above it.
Rect glyphBox(WidgetTester t) => t.getRect(find.ancestor(of: _hero, matching: find.byType(Container)).first);

BoxDecoration glyphDecoration(WidgetTester t) =>
    t.widget<Container>(find.ancestor(of: _hero, matching: find.byType(Container)).first).decoration! as BoxDecoration;

/// A phone window the size of the screen, so the page inset is a phone's 16.
void phone(WidgetTester t) {
  t.view
    ..physicalSize = const Size(390, 600)
    ..devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

void main() {
  testWidgets('hero tile: 96 across, 30-point corners, a 44-point glyph, the accent at 12 % in light and dark', (
    t,
  ) async {
    for (final b in Brightness.values) {
      await t.pumpWidget(host(screen(hero: SheenStatusHero.tile), brightness: b));
      final colors = b == Brightness.light ? SheenColors.light() : SheenColors.dark();
      expect(glyphBox(t).size, const Size(96, 96), reason: '$b');
      final box = glyphDecoration(t);
      expect(box.borderRadius, const BorderRadius.all(Radius.circular(30)), reason: '$b');
      expect(box.color, colors.accent.withValues(alpha: .12), reason: '$b');
      final glyph = t.widget<SheenIcon>(_hero);
      expect((glyph.size, glyph.color), (44, colors.accentText), reason: '$b');
    }
  });

  testWidgets('a tile of another tone takes that tone', (t) async {
    await t.pumpWidget(host(screen(hero: SheenStatusHero.tile, tone: SheenTone.warning)));
    expect(glyphDecoration(t).color, SheenColors.light().warning.withValues(alpha: .12));
    expect(t.widget<SheenIcon>(_hero).color, SheenColors.light().warning);
  });

  testWidgets('hero tile: 12 between the tile, the title and the message', (t) async {
    await t.pumpWidget(host(screen(hero: SheenStatusHero.tile)));
    final title = t.getRect(find.text('Please update'));
    expect(title.top - glyphBox(t).bottom, SheenSpace.m);
    expect(t.getRect(find.text('This version stopped working.')).top - title.bottom, SheenSpace.m);
  });

  testWidgets('by default the glyph stays a 72 circle, 20 over the title', (t) async {
    await t.pumpWidget(host(screen()));
    expect(glyphBox(t).size, const Size(72, 72));
    expect(glyphDecoration(t).shape, BoxShape.circle);
    expect(t.getRect(find.text('Please update')).top - glyphBox(t).bottom, 20);
    expect(find.byType(SheenActionBar), findsNothing);
  });

  testWidgets('aboveIcon sits at the top across the page inset, at least 16 over the glyph', (t) async {
    phone(t);
    await t.pumpWidget(
      host(
        screen(
          hero: SheenStatusHero.tile,
          aboveIcon: const SheenActionBanner(
            icon: SheenIcons.wifi,
            iconStyle: SheenBannerIcon.flat,
            fill: SheenBannerFill.tinted,
            tone: SheenTone.warning,
            title: 'You are offline',
          ),
        ),
      ),
    );
    final banner = t.getRect(find.byType(SheenActionBanner));
    expect((banner.left, banner.right, banner.top), (16, 390 - 16, 24));
    expect(glyphBox(t).top - banner.bottom, greaterThanOrEqualTo(SheenSpace.l));
    // the glyph, text and actions keep their 20-point inset
    expect(t.getRect(find.byType(SheenPrimaryButton)).left, 20);
  });

  testWidgets('action bar: the primary floats in a SheenActionBar at the bottom, 16 in from each side', (t) async {
    phone(t);
    var updates = 0;
    await t.pumpWidget(
      host(
        screen(
          placement: SheenPrimaryPlacement.bar,
          primaryVariant: SheenPrimaryVariant.satin,
          onPrimary: () => updates++,
        ),
      ),
    );
    final bar = t.widget<SheenActionBar>(find.byType(SheenActionBar));
    expect((bar.actionLabel, bar.variant, bar.value), ('Update now', SheenPrimaryVariant.satin, null));
    final box = t.getRect(find.byType(SheenActionBar));
    expect((box.left, box.right, box.bottom), (16, 390 - 16, 600 - 16));
    expect(find.byType(SheenPrimaryButton), findsOneWidget, reason: 'only the one in the bar');
    await t.tap(find.text('Update now'));
    expect(updates, 1);
  });

  testWidgets('action bar: the content ends clear of the bar and the secondary action stays in it', (t) async {
    await t.pumpWidget(host(screen(placement: SheenPrimaryPlacement.bar, secondaryLabel: 'Contact us')));
    final secondary = t.getRect(find.byType(SheenSecondaryButton));
    expect(secondary.bottom, lessThanOrEqualTo(t.getRect(find.byType(SheenActionBar)).top));
    expect(find.byType(SheenScrollEdge), findsOneWidget);
  });

  testWidgets('action bar: loading shows the spinner and ignores taps, as the button does', (t) async {
    var updates = 0;
    await t.pumpWidget(host(screen(placement: SheenPrimaryPlacement.bar, loading: true, onPrimary: () => updates++)));
    expect(find.byType(SheenSpinner), findsOneWidget);
    await t.tap(find.text('Update now'), warnIfMissed: false);
    expect(updates, 0);
  });

  testWidgets('the satin variant reaches the button too', (t) async {
    await t.pumpWidget(host(screen(primaryVariant: SheenPrimaryVariant.satin)));
    expect(t.widget<SheenPrimaryButton>(find.byType(SheenPrimaryButton)).variant, SheenPrimaryVariant.satin);
  });

  for (final size in [const Size(390, 600), const Size(1024, 768)]) {
    for (final dir in TextDirection.values) {
      testWidgets('with the bar and one-line texts the glyph and text stay centred (${size.width}, ${dir.name})', (
        t,
      ) async {
        t.view
          ..physicalSize = size
          ..devicePixelRatio = 1;
        addTearDown(t.view.reset);
        for (final hero in SheenStatusHero.values) {
          await t.pumpWidget(
            host(
              SizedBox.fromSize(
                size: size,
                child: SheenStatusScreen(
                  icon: SheenIcons.download,
                  hero: hero,
                  title: 'Update',
                  message: 'Please update.',
                  primaryLabel: 'Update now',
                  onPrimary: () {},
                  primaryPlacement: SheenPrimaryPlacement.bar,
                ),
              ),
              direction: dir,
            ),
          );
          final centre = size.width / 2;
          expect(glyphBox(t).center.dx, moreOrLessEquals(centre), reason: '$hero');
          expect(t.getRect(find.text('Update')).center.dx, moreOrLessEquals(centre), reason: '$hero');
          expect(t.getRect(find.text('Please update.')).center.dx, moreOrLessEquals(centre), reason: '$hero');
          expect(t.getRect(find.byType(SingleChildScrollView)).width, size.width, reason: '$hero');
        }
      });
    }
  }

  testWidgets('the message sets in subhead: 15 points at a 1.3 line height, centred, in the secondary colour', (
    t,
  ) async {
    for (final hero in SheenStatusHero.values) {
      await t.pumpWidget(host(screen(hero: hero)));
      final message = t.widget<Text>(find.text('This version stopped working.'));
      expect(
        (message.style!.fontSize, message.style!.height, message.style!.color, message.textAlign),
        (15, 1.3, SheenColors.light().textSecondary, TextAlign.center),
        reason: '$hero',
      );
      expect(find.byType(SheenStatusHeader), findsOneWidget, reason: '$hero');
    }
  });

  testWidgets('on a wide screen the message keeps to 30 widths of its figure zero', (t) async {
    t.view
      ..physicalSize = const Size(1024, 768)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    const long =
        'This version stopped working. Update the app to keep booking; your bookings and your account stay as they '
        'are.';
    await t.pumpWidget(
      host(
        const SizedBox(
          width: 1024,
          height: 768,
          child: SheenStatusScreen(icon: SheenIcons.download, title: 'Please update', message: long),
        ),
      ),
    );
    // the test font sets every glyph as a square of its size: a zero of the 15-point message is 15 wide
    expect(t.getRect(find.text(long)).width, moreOrLessEquals(30 * 15));
  });

  testWidgets('the primary in the foot is 48 high; the secondary spans the screen under it, 12 below', (t) async {
    phone(t);
    await t.pumpWidget(host(screen(secondaryLabel: 'Contact us')));
    final primary = t.getRect(find.byType(SheenPrimaryButton));
    final secondary = t.getRect(find.byType(SheenSecondaryButton));
    expect(primary.height, SheenControlSize.button);
    expect(secondary.height, SheenControlSize.button);
    expect((secondary.left, secondary.right), (primary.left, primary.right));
    expect((primary.left, primary.right), (20, 390 - 20));
    expect(secondary.top - primary.bottom, SheenSpace.m);
  });

  testWidgets('a tile and a bar at 200 % text do not overflow', (t) async {
    await t.pumpWidget(
      host(
        screen(hero: SheenStatusHero.tile, placement: SheenPrimaryPlacement.bar, secondaryLabel: 'Contact us'),
        textScale: 2,
      ),
    );
    expect(t.takeException(), isNull);
  });
}
