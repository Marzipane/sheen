import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';
import 'package:sheen/src/widgets/capsule_action.dart';

import '../helpers.dart';

const _message = 'Showing what was saved at 09:40.';

Widget banner({
  SheenBannerFill fill = SheenBannerFill.tinted,
  SheenBannerIcon iconStyle = SheenBannerIcon.flat,
  SheenBannerAlign? align,
  String? message = _message,
  SheenTone tone = SheenTone.warning,
}) => SizedBox(
  width: 339,
  child: SheenActionBanner(
    icon: SheenIcons.wifi,
    iconStyle: iconStyle,
    align: align,
    fill: fill,
    tone: tone,
    titleWeight: SheenWeight.bold,
    title: 'You are offline',
    message: message,
  ),
);

/// The decoration of the banner's own box: the outermost Container under the banner.
BoxDecoration ground(WidgetTester t) =>
    t
            .widget<Container>(
              find.descendant(of: find.byType(SheenActionBanner), matching: find.byType(Container)).first,
            )
            .decoration!
        as BoxDecoration;

Rect card(WidgetTester t) =>
    t.getRect(find.descendant(of: find.byType(SheenActionBanner), matching: find.byType(Container)).first);

void main() {
  testWidgets('tinted: the tone at 16 % over the surface, opaque, flat, 16-point corners, in light and dark', (
    t,
  ) async {
    for (final b in Brightness.values) {
      await t.pumpWidget(host(banner(), brightness: b));
      final c = b == Brightness.light ? SheenColors.light() : SheenColors.dark();
      final box = ground(t);
      expect(box.color, Color.alphaBlend(c.warning.withValues(alpha: .16), c.surface), reason: '$b');
      expect(box.color!.a, 1, reason: '$b');
      expect(box.boxShadow, isNull, reason: '$b');
      expect(box.borderRadius, const BorderRadius.all(Radius.circular(16)), reason: '$b');
      expect(find.byType(SheenCard), findsNothing, reason: '$b');
    }
  });

  testWidgets('tinted: 14 at the sides, 10 above and below, the glyph 10 from the text, bare in the tone', (t) async {
    await t.pumpWidget(host(banner()));
    final box = card(t);
    final glyph = t.getRect(find.byType(SheenIcon));
    expect(glyph.topLeft - box.topLeft, const Offset(SheenSpace.ml, 10));
    expect(t.getRect(find.text('You are offline')).left - glyph.right, 10);
    expect(box.bottom - t.getRect(find.text(_message)).bottom, 10);
    final icon = t.widget<SheenIcon>(find.byType(SheenIcon));
    expect((icon.size, icon.color), (18, SheenColors.light().warning));
  });

  testWidgets('tinted: a 14-point title over a 12.5-point message', (t) async {
    await t.pumpWidget(host(banner()));
    final title = t.widget<Text>(find.text('You are offline')).style!;
    final message = t.widget<Text>(find.text(_message)).style!;
    expect((title.fontSize, title.fontWeight), (14, SheenWeight.bold));
    expect((message.fontSize, message.color), (12.5, SheenColors.light().textSecondary));
  });

  testWidgets('tinted takes a padding of its own when given', (t) async {
    await t.pumpWidget(
      host(
        const SizedBox(
          width: 339,
          child: SheenActionBanner(
            icon: SheenIcons.wifi,
            iconStyle: SheenBannerIcon.flat,
            fill: SheenBannerFill.tinted,
            title: 'You are offline',
            padding: EdgeInsets.all(SheenSpace.s),
          ),
        ),
      ),
    );
    expect(t.getRect(find.byType(SheenIcon)).topLeft - card(t).topLeft, const Offset(SheenSpace.s, SheenSpace.s));
  });

  testWidgets('align center centres a flat glyph on the text', (t) async {
    await t.pumpWidget(host(banner(fill: SheenBannerFill.muted, align: SheenBannerAlign.center)));
    final text = t.getRect(find.text('You are offline')).top;
    final bottom = t.getRect(find.text(_message)).bottom;
    expect(t.getRect(find.byType(SheenIcon)).center.dy, moreOrLessEquals((text + bottom) / 2));
  });

  testWidgets('align null keeps a flat glyph at the top, a circled one centred', (t) async {
    await t.pumpWidget(host(banner(fill: SheenBannerFill.muted)));
    expect(t.getRect(find.byType(SheenIcon)).top, t.getRect(find.text('You are offline')).top);
    await t.pumpWidget(host(banner(fill: SheenBannerFill.card, iconStyle: SheenBannerIcon.circle)));
    final circle = t.getRect(find.ancestor(of: find.byType(SheenIcon), matching: find.byType(Container)).first);
    final top = t.getRect(find.text('You are offline')).top;
    final bottom = t.getRect(find.text(_message)).bottom;
    expect(circle.center.dy, moreOrLessEquals((top + bottom) / 2));
  });

  testWidgets('align top sets a circled glyph level with the title', (t) async {
    await t.pumpWidget(
      host(banner(fill: SheenBannerFill.card, iconStyle: SheenBannerIcon.circle, align: SheenBannerAlign.top)),
    );
    final circle = t.getRect(find.ancestor(of: find.byType(SheenIcon), matching: find.byType(Container)).first);
    expect(circle.top, t.getRect(find.text('You are offline')).top);
  });

  testWidgets('the card and muted fills keep their text sizes and the 12-point gap', (t) async {
    await t.pumpWidget(host(banner(fill: SheenBannerFill.muted)));
    expect(t.widget<Text>(find.text('You are offline')).style!.fontSize, 15);
    expect(t.widget<Text>(find.text(_message)).style!.fontSize, 13);
    expect(t.getRect(find.text('You are offline')).left - t.getRect(find.byType(SheenIcon)).right, SheenSpace.m);
  });

  testWidgets('a capsule action on a tinted note takes the fill that shows on a muted ground', (t) async {
    await t.pumpWidget(
      host(
        SizedBox(
          width: 339,
          child: SheenActionBanner(
            icon: SheenIcons.wifi,
            iconStyle: SheenBannerIcon.flat,
            fill: SheenBannerFill.tinted,
            tone: SheenTone.warning,
            title: 'You are offline',
            action: SheenBannerAction.button,
            actionLabel: 'Retry',
            onAction: () {},
          ),
        ),
      ),
    );
    final capsule = find.descendant(of: find.byType(SheenCapsuleAction), matching: find.byType(DecoratedBox)).first;
    final fill = t.widget<DecoratedBox>(capsule).decoration as ShapeDecoration;
    expect(fill.color, SheenColors.light().fillTonalOnMuted);
  });
}
