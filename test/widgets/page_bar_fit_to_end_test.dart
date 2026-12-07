import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

void main() {
  // a phone 390 wide: the side inset is 16, the back button takes 44 at the start and the capsule keeps 10 from it
  const width = 390.0, inset = 16.0, gap = 10.0;
  const fillWidth = width - 2 * (inset + SheenSpace.hit + gap);
  const toEndWidth = width - 2 * inset - SheenSpace.hit - gap;

  void phone(WidgetTester t) {
    t.view.physicalSize = const Size(width, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
  }

  Widget chat() => SheenIconButton(icon: SheenIcons.chat, semanticLabel: 'Chat', onTap: () {});

  Widget page(SheenBarTitleFit fit, {Widget? trailing}) => SheenPage(
    barTitle: 'Today',
    barDetail: '9:00 to 12:00',
    barTitleFit: fit,
    onBack: () {},
    trailing: trailing,
    children: const [SizedBox(height: 20)],
  );

  Finder button(String icon) => find.byWidgetPredicate((w) => w is SheenIconButton && w.icon == icon);

  Rect capsule(WidgetTester t) => t.getRect(find.ancestor(of: find.text('Today'), matching: find.byType(SheenGlass)));

  testWidgets('fillToEnd without a trailing control runs the capsule from the back button to the end inset', (t) async {
    phone(t);
    await t.pumpWidget(host(page(SheenBarTitleFit.fillToEnd)));
    final back = t.getRect(button(SheenIcons.back));
    final bar = capsule(t);
    expect(bar.left - back.right, gap);
    expect(bar.right, width - inset);
    expect(bar.width, toEndWidth);
    expect(bar.height, SheenSpace.hit);
    expect(bar.top, back.top);
    // the title and its detail stay centred in it
    expect(t.getCenter(find.text('Today')).dx, closeTo(bar.center.dx, .01));
    expect(t.getCenter(find.text('9:00 to 12:00')).dx, closeTo(bar.center.dx, .01));
  });

  testWidgets('fillToEnd without a trailing control runs to the left inset right to left', (t) async {
    phone(t);
    await t.pumpWidget(host(page(SheenBarTitleFit.fillToEnd), direction: TextDirection.rtl));
    final back = t.getRect(button(SheenIcons.back));
    final bar = capsule(t);
    expect(back.left - bar.right, gap, reason: 'back sits at the right in Arabic');
    expect(bar.left, inset);
    expect(bar.width, toEndWidth);
    expect(bar.height, SheenSpace.hit);
  });

  for (final direction in TextDirection.values) {
    testWidgets('fillToEnd with a trailing control is fill (${direction.name})', (t) async {
      phone(t);
      await t.pumpWidget(host(page(SheenBarTitleFit.fill, trailing: chat()), direction: direction));
      final fill = capsule(t);
      await t.pumpWidget(host(page(SheenBarTitleFit.fillToEnd, trailing: chat()), direction: direction));
      final toEnd = capsule(t);
      expect(toEnd, fill);
      expect(toEnd.width, fillWidth);
      final chatRect = t.getRect(button(SheenIcons.chat));
      final gapToChat = direction == TextDirection.ltr ? chatRect.left - toEnd.right : toEnd.left - chatRect.right;
      expect(gapToChat, gap);
    });
  }

  testWidgets('fill still keeps a button\'s room at the end without a trailing control', (t) async {
    phone(t);
    await t.pumpWidget(host(page(SheenBarTitleFit.fill)));
    final bar = capsule(t);
    expect(bar.right, width - inset - SheenSpace.hit - gap);
    expect(bar.width, fillWidth);
  });

  testWidgets('text still keeps to its text and centres it, with or without a trailing control', (t) async {
    phone(t);
    for (final trailing in [null, chat()]) {
      await t.pumpWidget(host(page(SheenBarTitleFit.text, trailing: trailing)));
      final bar = capsule(t);
      expect(bar.width, lessThan(fillWidth));
      expect(bar.height, lessThan(SheenSpace.hit));
      expect(bar.center.dx, closeTo(width / 2, .01));
    }
  });

  testWidgets('without barTitle fillToEnd changes nothing: the small title stays centred in the bar', (t) async {
    phone(t);
    await t.pumpWidget(
      host(const SheenPage(title: 'Trips', barTitleFit: SheenBarTitleFit.fillToEnd, children: [SizedBox(height: 20)])),
    );
    final small = find.byKey(const ValueKey('sheen-page-title'));
    expect(small, findsOneWidget);
    expect(t.getCenter(small).dx, closeTo(width / 2, .01));
  });
}
