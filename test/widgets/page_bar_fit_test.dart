import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

void main() {
  // a phone 390 wide: the side inset is 16, the buttons take 44 at each side
  void phone(WidgetTester t) {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
  }

  Widget page({SheenBarTitleFit fit = SheenBarTitleFit.text}) => SheenPage(
    barTitle: 'Today',
    barDetail: '9:00 to 12:00',
    barTitleFit: fit,
    onBack: () {},
    trailing: SheenIconButton(icon: SheenIcons.chat, semanticLabel: 'Chat', onTap: () {}),
    children: const [SizedBox(height: 20)],
  );

  Finder button(String icon) => find.byWidgetPredicate((w) => w is SheenIconButton && w.icon == icon);

  Rect capsule(WidgetTester t) => t.getRect(find.ancestor(of: find.text('Today'), matching: find.byType(SheenGlass)));

  testWidgets('barTitleFit fill fills the bar between the buttons, 10 from each and 44 high', (t) async {
    phone(t);
    await t.pumpWidget(host(page(fit: SheenBarTitleFit.fill)));
    final back = t.getRect(button(SheenIcons.back));
    final chat = t.getRect(button(SheenIcons.chat));
    final bar = capsule(t);
    expect(bar.height, 44);
    expect(bar.left - back.right, 10);
    expect(chat.left - bar.right, 10);
    expect(bar.top, back.top);
    expect(bar.width, 390 - 2 * (16 + 44 + 10));
    // the title and its detail stay centred in it
    expect(t.getCenter(find.text('Today')).dx, closeTo(bar.center.dx, .01));
    expect(t.getCenter(find.text('9:00 to 12:00')).dx, closeTo(bar.center.dx, .01));
  });

  testWidgets('barTitleFit fill keeps its place right to left', (t) async {
    phone(t);
    await t.pumpWidget(host(page(fit: SheenBarTitleFit.fill), direction: TextDirection.rtl));
    final back = t.getRect(button(SheenIcons.back));
    final bar = capsule(t);
    expect(back.left - bar.right, 10, reason: 'back sits at the right in Arabic');
    expect(bar.width, 390 - 2 * (16 + 44 + 10));
  });

  testWidgets('by default the capsule keeps to its text, centred and shorter than the bar', (t) async {
    phone(t);
    await t.pumpWidget(host(page()));
    final bar = capsule(t);
    expect(bar.width, lessThan(390 - 2 * (16 + 44 + 10)));
    expect(bar.height, lessThan(44));
    expect(bar.center.dx, closeTo(195, .01));
  });

  testWidgets('without barTitle the fit changes nothing: the large title still fades into the bar', (t) async {
    await t.pumpWidget(
      host(const SheenPage(title: 'Trips', barTitleFit: SheenBarTitleFit.fill, children: [SizedBox(height: 20)])),
    );
    expect(find.byKey(const ValueKey('sheen-page-title')), findsOneWidget);
  });

  testWidgets('aboveTitle sits over the large title, SheenSpace.l above it, and scrolls with the page', (t) async {
    phone(t);
    await t.pumpWidget(
      host(
        const SheenPage(
          title: 'Ask for the code',
          subtitle: 'It is on their booking',
          aboveTitle: SizedBox(key: ValueKey('alert'), height: 60),
          children: [SizedBox(height: 2000)],
        ),
      ),
    );
    final alert = t.getRect(find.byKey(const ValueKey('alert')));
    final title = t.getRect(find.text('Ask for the code').first);
    expect(title.top - alert.bottom, SheenSpace.l);
    await t.drag(find.byType(Scrollable).first, const Offset(0, -100));
    await t.pump();
    expect(t.getRect(find.byKey(const ValueKey('alert'))).top, closeTo(alert.top - 100, .5));
  });

  testWidgets('aboveTitle without a title is the first child, with no gap of its own', (t) async {
    await t.pumpWidget(
      host(
        const SheenPage(
          aboveTitle: SizedBox(key: ValueKey('alert'), height: 60),
          children: [SizedBox(key: ValueKey('first'), height: 20)],
        ),
      ),
    );
    expect(t.getRect(find.byKey(const ValueKey('first'))).top, t.getRect(find.byKey(const ValueKey('alert'))).bottom);
  });

  testWidgets('a page without aboveTitle starts with its title as before', (t) async {
    await t.pumpWidget(
      host(
        const SheenPage(
          title: 'Trips',
          children: [SizedBox(key: ValueKey('first'), height: 20)],
        ),
      ),
    );
    final title = t.getRect(find.text('Trips').first);
    // the title block keeps 16 under it
    expect(t.getRect(find.byKey(const ValueKey('first'))).top - title.bottom, 16);
  });

  testWidgets('with aboveTitle the small title shows once the large title has scrolled 44 past its own top', (t) async {
    phone(t);
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    Widget page(Widget? above) => SheenPage(
      title: 'Ask for the code',
      controller: scroll,
      aboveTitle: above,
      children: const [SizedBox(height: 3000)],
    );
    double small() => t.widget<AnimatedOpacity>(find.byKey(const ValueKey('sheen-page-title'))).opacity;
    Future<void> to(double offset) async {
      scroll.jumpTo(offset);
      await t.pumpAndSettle();
    }

    await t.pumpWidget(host(page(const SizedBox(height: 100))));
    // the large title starts under the 100-point block and SheenSpace.l: 116 down
    await to(60);
    expect(small(), 0, reason: 'the block scrolled away, the large title still shows');
    await to(116 + 40);
    expect(small(), 0);
    await to(116 + 50);
    expect(small(), 1);
    await to(0);
    expect(small(), 0);
    // the block goes while the page is scrolled: the small title follows without a scroll
    await to(80);
    expect(small(), 0);
    await t.pumpWidget(host(page(null)));
    await t.pumpAndSettle();
    expect(small(), 1);
  });
}
