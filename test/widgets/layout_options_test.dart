import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// A 390 × 844 phone with a 47-point top and a 34-point bottom inset.
void phone(WidgetTester t, {double bottom = 34}) {
  t.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1
    ..padding = FakeViewPadding(top: 47, bottom: bottom);
  addTearDown(t.view.reset);
}

void main() {
  group('SheenButtonSize.small', () {
    testWidgets('the default sizes stay: a primary as tall as its height, a secondary 48', (t) async {
      await t.pumpWidget(
        host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SheenPrimaryButton(label: 'Retry', onPressed: () {}),
              SheenSecondaryButton(label: 'Clear filters', onPressed: () {}),
            ],
          ),
        ),
      );
      expect(t.getSize(find.byType(SheenPrimaryButton)).height, 50);
      expect(t.getSize(find.byType(SheenSecondaryButton)).height, SheenControlSize.button);
      expect(t.widget<Text>(find.text('Retry')).style!.fontSize, 17);
    });

    testWidgets('small: 40 high, 16 at the sides, a 14.5-point label, primary and secondary', (t) async {
      await t.pumpWidget(
        host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SheenPrimaryButton(label: 'Retry', size: SheenButtonSize.small, height: 60, onPressed: () {}),
              SheenSecondaryButton(label: 'Clear filters', size: SheenButtonSize.small, onPressed: () {}),
            ],
          ),
        ),
      );
      for (final (button, label) in [
        (find.byType(SheenPrimaryButton), 'Retry'),
        (find.byType(SheenSecondaryButton), 'Clear filters'),
      ]) {
        final box = t.getRect(button);
        expect(box.height, SheenControlSize.buttonSmall, reason: label);
        expect(t.getRect(find.text(label)).left - box.left, 16, reason: label);
        expect(t.widget<Text>(find.text(label)).style!.fontSize, 14.5, reason: label);
      }
    });

    testWidgets('a small button grows with a large text size instead of clipping its label', (t) async {
      await t.pumpWidget(
        host(SheenSecondaryButton(label: 'Clear filters', size: SheenButtonSize.small, onPressed: () {}), textScale: 2),
      );
      expect(t.getSize(find.byType(SheenSecondaryButton)).height, greaterThan(SheenControlSize.buttonSmall));
      expect(t.takeException(), isNull);
    });
  });

  group('SheenPage.centered', () {
    Widget page({Widget? centered, List<Widget> children = const [SizedBox(key: ValueKey('tabs'), height: 48)]}) =>
        host(SheenPage(title: 'Bookings', centered: centered, children: children));

    const block = SizedBox(key: ValueKey('state'), width: 200, height: 160);

    testWidgets('without it the page is a plain list, as before', (t) async {
      phone(t);
      await t.pumpWidget(page());
      expect(find.byType(ListView), findsOneWidget);
      expect(find.byType(SliverFillRemaining), findsNothing);
    });

    testWidgets('the block is centred in the height the children leave above the page end', (t) async {
      phone(t);
      await t.pumpWidget(page(centered: block));
      final tabs = t.getRect(find.byKey(const ValueKey('tabs')));
      final state = t.getRect(find.byKey(const ValueKey('state')));
      // the page's end keeps the bottom inset and 32 under the content
      const end = 844 - 34 - 32.0;
      expect(state.top - tabs.bottom, moreOrLessEquals(end - state.bottom, epsilon: .01));
      expect(state.center.dx, moreOrLessEquals(195, epsilon: .01));
      // a short page does not scroll
      expect(t.widget<CustomScrollView>(find.byType(CustomScrollView)).controller!.position.maxScrollExtent, 0);
    });

    testWidgets('a block taller than the room follows the children and scrolls with them', (t) async {
      phone(t);
      await t.pumpWidget(page(centered: const SizedBox(key: ValueKey('state'), height: 900)));
      final tabs = t.getRect(find.byKey(const ValueKey('tabs')));
      expect(t.getRect(find.byKey(const ValueKey('state'))).top, tabs.bottom);
      expect(
        t.widget<CustomScrollView>(find.byType(CustomScrollView)).controller!.position.maxScrollExtent,
        greaterThan(0),
      );
    });

    testWidgets('an empty state with its action centres too', (t) async {
      phone(t);
      await t.pumpWidget(
        page(
          centered: SheenEmptyState(
            icon: SheenIcons.calendar,
            title: 'No visits yet',
            message: 'Book a clean and it shows here.',
            tone: SheenTone.info,
            action: SheenPrimaryButton(label: 'Book a clean', expand: true, onPressed: () {}),
          ),
        ),
      );
      expect(t.takeException(), isNull);
      final tabs = t.getRect(find.byKey(const ValueKey('tabs')));
      final state = t.getRect(find.byType(SheenEmptyState));
      expect(state.top - tabs.bottom, moreOrLessEquals(844 - 34 - 32 - state.bottom, epsilon: .01));
    });
  });

  group('SheenStatusScreen placement and details gap', () {
    Widget screen({
      SheenStatusPlacement placement = SheenStatusPlacement.centered,
      Widget? above,
      double? detailsGap,
    }) => host(
      SizedBox.expand(
        child: SheenStatusScreen(
          icon: SheenIcons.download,
          hero: SheenStatusHero.tile,
          placement: placement,
          aboveIcon: above,
          title: 'Please update',
          message: 'This version stopped working.',
          details: const [Text('Your bookings are safe.')],
          detailsGap: detailsGap ?? 18,
          primaryLabel: 'Update now',
          onPrimary: () {},
        ),
      ),
    );

    Rect tile(WidgetTester t) => t.getRect(
      find.byWidgetPredicate(
        (w) => w is Container && w.constraints == const BoxConstraints.tightFor(width: 96, height: 96),
      ),
    );

    testWidgets('centered, the default, keeps the content a little above the middle', (t) async {
      phone(t);
      await t.pumpWidget(screen());
      expect(tile(t).top, greaterThan(47 + 24 + 24 + 50));
    });

    testWidgets('top sets the tile 24 under the screen\'s 24-point top padding, 48 under the top inset', (t) async {
      phone(t);
      await t.pumpWidget(screen(placement: SheenStatusPlacement.top));
      expect(tile(t).top, 47 + 24 + SheenSpace.xxl);
      // the action stays at the bottom
      expect(t.getRect(find.byType(SheenPrimaryButton)).bottom, 844 - 34 - SheenSpace.l);
    });

    testWidgets('top with content above the glyph sets the tile 24 under the 16-point gap after it, 40 under it', (
      t,
    ) async {
      phone(t);
      await t.pumpWidget(
        screen(
          placement: SheenStatusPlacement.top,
          above: const SizedBox(key: ValueKey('offline'), height: 52),
        ),
      );
      final offline = t.getRect(find.byKey(const ValueKey('offline')));
      expect(tile(t).top - offline.bottom, SheenSpace.l + SheenSpace.xxl);
    });

    testWidgets('detailsGap sets the space between the message and the details; 18 by default', (t) async {
      phone(t);
      await t.pumpWidget(screen());
      final message = t.getRect(find.text('This version stopped working.'));
      expect(t.getRect(find.text('Your bookings are safe.')).top - message.bottom, 18);
      await t.pumpWidget(screen(detailsGap: SheenSpace.xxl));
      final moved = t.getRect(find.text('This version stopped working.'));
      expect(t.getRect(find.text('Your bookings are safe.')).top - moved.bottom, SheenSpace.xxl);
    });
  });

  group('SheenTabShell', () {
    testWidgets('the page finds the bar\'s room in its bottom padding; the bar floats 8 above the inset', (t) async {
      phone(t);
      late EdgeInsets seen;
      await t.pumpWidget(
        host(
          SizedBox.expand(
            child: SheenTabShell(
              bar: const SizedBox(key: ValueKey('bar'), height: SheenTabBar.height),
              child: Builder(
                builder: (c) {
                  seen = MediaQuery.paddingOf(c);
                  return const SizedBox.expand();
                },
              ),
            ),
          ),
        ),
      );
      expect(seen.bottom, 34 + SheenTabBar.height + SheenSpace.s);
      expect(SheenTabShell.inset, SheenTabBar.height + SheenSpace.s);
      final bar = t.getRect(find.byKey(const ValueKey('bar')));
      expect(bar.bottom, 844 - 34 - SheenSpace.s);
      expect(bar.left, SheenSpace.l);
      expect(bar.right, 390 - SheenSpace.l);
    });

    testWidgets('a SheenPage under it ends its list and its bottom bar above the tab bar', (t) async {
      phone(t);
      await t.pumpWidget(
        host(
          SizedBox.expand(
            child: SheenTabShell(
              bar: const SizedBox(key: ValueKey('bar'), height: SheenTabBar.height),
              child: SheenPage(
                title: 'Bookings',
                bottom: SheenPrimaryButton(label: 'Book', expand: true, onPressed: () {}),
                children: const [
                  SizedBox(height: 1200),
                  SizedBox(key: ValueKey('last'), height: 40),
                ],
              ),
            ),
          ),
        ),
      );
      final bar = t.getRect(find.byKey(const ValueKey('bar')));
      expect(t.getRect(find.byType(SheenPrimaryButton)).bottom, lessThan(bar.top));
      await t.drag(find.byType(ListView), const Offset(0, -3000));
      await t.pumpAndSettle();
      expect(t.getRect(find.byKey(const ValueKey('last'))).bottom, lessThan(bar.top));
    });
  });
}
