import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// The opacity right above the widget's pressable.
double dim(WidgetTester t, Finder of) => t
    .widget<Opacity>(
      find
          .ancestor(
            of: find.descendant(of: of, matching: find.byType(SheenPressable)),
            matching: find.byType(Opacity),
          )
          .first,
    )
    .opacity;

void main() {
  testWidgets('a disabled pressable offers a screen reader no tap; an enabled one does', (t) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(host(const SheenPressable(onTap: null, semanticLabel: 'Send', child: Text('Send'))));
    var node = t.getSemantics(find.byType(SheenPressable)).getSemanticsData();
    expect(node.hasAction(SemanticsAction.tap), isFalse);
    await t.pumpWidget(host(SheenPressable(onTap: () {}, semanticLabel: 'Send', child: const Text('Send'))));
    node = t.getSemantics(find.byType(SheenPressable)).getSemanticsData();
    expect(node.hasAction(SemanticsAction.tap), isTrue);
    handle.dispose();
  });

  testWidgets('a disabled capsule in a tappable banner still takes its tap, so the banner does not run', (t) async {
    var banner = 0;
    Future<void> pump(VoidCallback? onAction) => t.pumpWidget(
      host(
        SizedBox(
          width: 360,
          child: SheenActionBanner(
            icon: SheenIcons.info,
            title: 'Notes',
            action: SheenBannerAction.button,
            actionLabel: 'Call',
            onAction: onAction,
            onTap: () => banner++,
          ),
        ),
      ),
    );
    await pump(null);
    await t.tap(find.text('Call'));
    await t.pumpAndSettle();
    expect(banner, 0);
    await t.tap(find.text('Notes'));
    await t.pumpAndSettle();
    expect(banner, 1);
    var called = 0;
    await pump(() => called++);
    await t.tap(find.text('Call'));
    await t.pumpAndSettle();
    expect((called, banner), (1, 1));
  });

  testWidgets('a disabled floating button and text link dim to SheenOpacity.disabled; enabled they do not', (t) async {
    await t.pumpWidget(
      host(
        const Column(
          children: [
            SheenFloatingButton(label: 'Map', onPressed: null),
            SheenTextLink(label: 'See all', onPressed: null),
          ],
        ),
      ),
    );
    expect(dim(t, find.byType(SheenFloatingButton)), SheenOpacity.disabled);
    expect(dim(t, find.byType(SheenTextLink)), SheenOpacity.disabled);
    await t.pumpWidget(
      host(
        Column(
          children: [
            SheenFloatingButton(label: 'Map', onPressed: () {}),
            SheenTextLink(label: 'See all', onPressed: () {}),
          ],
        ),
      ),
    );
    expect(dim(t, find.byType(SheenFloatingButton)), 1);
    expect(dim(t, find.byType(SheenTextLink)), 1);
  });

  testWidgets('a text link takes a weight and a padding inside its tap area', (t) async {
    await t.pumpWidget(
      host(
        SheenTextLink(
          label: 'See all',
          onPressed: () {},
          size: 13,
          weight: SheenWeight.regular,
          padding: const EdgeInsets.all(SheenSpace.l),
        ),
      ),
    );
    expect(t.widget<Text>(find.text('See all')).style!.fontWeight, SheenWeight.regular);
    final area = t.getRect(find.byType(SheenPressable));
    final text = t.getRect(find.text('See all'));
    expect(text.left - area.left, SheenSpace.l);
    expect(area.height, text.height + 2 * SheenSpace.l);
  });
}
