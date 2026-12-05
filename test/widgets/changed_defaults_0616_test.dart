import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// The fill of the tab badge that shows [badge].
Color badgeFill(WidgetTester t, String badge) =>
    (t.widget<Container>(find.ancestor(of: find.text(badge).first, matching: find.byType(Container)).first).decoration!
            as ShapeDecoration)
        .color!;

void main() {
  test('SheenColors.badge holds white figures at 4.5:1: danger in light, #D93036 in dark and for a light danger', () {
    expect(SheenColors.light().badge, SheenColors.light().danger);
    expect(SheenColors.dark().badge, const Color(0xFFD93036));
    final pale = SheenColors.light().copyWith(danger: const Color(0xFFFF9999));
    expect(pale.badge, const Color(0xFFD93036));
    for (final c in [SheenColors.light(), SheenColors.dark(), pale]) {
      expect(SheenColors.contrastOf(c.badge, SheenOnPhoto.text), greaterThanOrEqualTo(4.5));
    }
  });

  testWidgets('a tab badge reads white on red in both themes: danger in light, a deeper red in dark', (t) async {
    for (final b in Brightness.values) {
      await t.pumpWidget(
        host(
          SizedBox(
            width: 390,
            child: SheenTabBar(
              items: const [
                SheenTabItem(icon: SheenIcons.home, label: 'Home'),
                SheenTabItem(icon: SheenIcons.calendar, label: 'Bookings', badge: '1'),
              ],
              index: 0,
              onSelect: (_) {},
              onSearch: () {},
            ),
          ),
          brightness: b,
        ),
      );
      final fill = badgeFill(t, '1');
      final text = t.widget<Text>(find.text('1').first).style!.color!;
      expect(text, const Color(0xFFFFFFFF), reason: '$b');
      expect(fill, b == Brightness.light ? SheenColors.light().danger : const Color(0xFFD93036), reason: '$b');
      expect(SheenColors.contrastOf(fill, text), greaterThanOrEqualTo(4.5), reason: '$b');
    }
  });

  testWidgets('a tab badge takes its figures from its fill: white on both reds, whatever the accent', (t) async {
    // 0.6.15 drew the figures in onAccent. Deep orange accents, whose onAccent is white, keep those figures; a light
    // yellow accent, whose onAccent is near-black, now gets white figures too.
    const white = Color(0xFFFFFFFF), nearBlack = Color(0xFF101318);
    // (theme, accent, the onAccent 0.6.15 drew the figures in)
    const cases = [
      (Brightness.light, Color(0xFFB8520F), white),
      (Brightness.light, Color(0xFFFFD60A), nearBlack),
      (Brightness.dark, Color(0xFFC2570C), white),
      (Brightness.dark, Color(0xFFFFD60A), nearBlack),
    ];
    for (final (b, accent, before) in cases) {
      final theme = b == Brightness.light ? SheenThemeData.light(accent: accent) : SheenThemeData.dark(accent: accent);
      await t.pumpWidget(
        host(
          SizedBox(
            width: 390,
            child: SheenTabBar(
              items: const [
                SheenTabItem(icon: SheenIcons.home, label: 'Home'),
                SheenTabItem(icon: SheenIcons.calendar, label: 'Bookings', badge: '3'),
              ],
              index: 0,
              onSelect: (_) {},
              onSearch: () {},
            ),
          ),
          brightness: b,
          theme: theme,
        ),
      );
      final fill = badgeFill(t, '3');
      final text = t.widget<Text>(find.text('3').first).style!.color!;
      final why = '$b, $accent';
      expect(theme.colors.onAccent, before, reason: why);
      expect(fill, b == Brightness.light ? theme.colors.danger : const Color(0xFFD93036), reason: why);
      expect(text, SheenColors.onColorFor(fill), reason: why);
      expect(text, white, reason: why);
      if (before == white) expect(text, theme.colors.onAccent, reason: '$why: the same figures as 0.6.15');
    }
  });

  testWidgets('a disabled switch and check dim to SheenOpacity.disabled, as every other control', (t) async {
    await t.pumpWidget(
      host(
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SheenSwitch(value: true, onChanged: null, semanticLabel: 'Notifications'),
            SizedBox(width: 300, child: SheenCheck(value: true, onChanged: null, label: 'Help improve the app')),
          ],
        ),
      ),
    );
    for (final control in [find.byType(SheenSwitch), find.byType(SheenCheck)]) {
      final dim = t.widget<Opacity>(find.descendant(of: control, matching: find.byType(Opacity)).first);
      expect(dim.opacity, SheenOpacity.disabled);
    }
  });

  testWidgets('an enabled switch and check do not dim', (t) async {
    await t.pumpWidget(
      host(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SheenSwitch(value: true, onChanged: (_) {}, semanticLabel: 'Notifications'),
            SizedBox(
              width: 300,
              child: SheenCheck(value: true, onChanged: (_) {}, label: 'Help improve the app'),
            ),
          ],
        ),
      ),
    );
    for (final control in [find.byType(SheenSwitch), find.byType(SheenCheck)]) {
      expect(t.widget<Opacity>(find.descendant(of: control, matching: find.byType(Opacity)).first).opacity, 1);
    }
  });

  testWidgets('a tinted note sets its title and message at a 1.5 line height; the other fills keep theirs', (t) async {
    Widget note(SheenBannerFill fill) => SizedBox(
      width: 339,
      child: SheenActionBanner(
        icon: SheenIcons.wifi,
        iconStyle: SheenBannerIcon.flat,
        fill: fill,
        tone: SheenTone.warning,
        title: 'You are offline',
        message: 'Saved 09:40.',
      ),
    );
    await t.pumpWidget(host(note(SheenBannerFill.tinted)));
    expect(t.widget<Text>(find.text('You are offline')).style!.height, 1.5);
    expect(t.widget<Text>(find.text('Saved 09:40.')).style!.height, 1.5);
    expect(t.getSize(find.text('Saved 09:40.')).height, moreOrLessEquals(12.5 * 1.5, epsilon: .5));
    await t.pumpWidget(host(note(SheenBannerFill.muted)));
    expect(t.widget<Text>(find.text('You are offline')).style!.height, 1.3);
  });
}
