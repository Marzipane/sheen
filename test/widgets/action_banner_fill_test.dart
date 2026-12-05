import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';
import 'package:sheen/src/widgets/capsule_action.dart';

import '../helpers.dart';

const _message = 'Keep the balcony door closed. The cat stays inside.';

Widget banner({
  SheenBannerFill fill = SheenBannerFill.card,
  SheenBannerIcon iconStyle = SheenBannerIcon.flat,
  SheenBannerAction action = SheenBannerAction.link,
  FontWeight? titleWeight,
  String? actionLabel,
  VoidCallback? onAction,
}) => SizedBox(
  width: 360,
  child: SheenActionBanner(
    icon: SheenIcons.info,
    iconStyle: iconStyle,
    fill: fill,
    titleWeight: titleWeight,
    title: 'Notes',
    message: _message,
    action: action,
    actionLabel: actionLabel,
    onAction: onAction,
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

void main() {
  testWidgets('fill muted: flat surfaceMuted, no shadow, radius 18, in light and dark', (t) async {
    for (final b in Brightness.values) {
      await t.pumpWidget(host(banner(fill: SheenBannerFill.muted), brightness: b));
      expect(find.byType(SheenCard), findsNothing);
      final box = ground(t);
      final colors = b == Brightness.light ? SheenColors.light() : SheenColors.dark();
      expect(box.color, colors.surfaceMuted, reason: '$b');
      expect(box.boxShadow, isNull, reason: '$b');
      expect(box.borderRadius, const BorderRadius.all(Radius.circular(18)), reason: '$b');
    }
  });

  testWidgets('fill muted keeps SheenSpace.l at the sides and SheenSpace.ml above and below', (t) async {
    await t.pumpWidget(host(banner(fill: SheenBannerFill.muted)));
    final card = t.getRect(find.descendant(of: find.byType(SheenActionBanner), matching: find.byType(Container)).first);
    final glyph = t.getRect(find.byType(SheenIcon));
    expect(glyph.topLeft - card.topLeft, const Offset(SheenSpace.l, SheenSpace.ml));
    final text = t.getRect(find.text(_message));
    expect(card.bottom - text.bottom, SheenSpace.ml);
  });

  testWidgets('fill muted takes a padding of its own when given', (t) async {
    await t.pumpWidget(
      host(
        const SizedBox(
          width: 360,
          child: SheenActionBanner(
            icon: SheenIcons.info,
            iconStyle: SheenBannerIcon.flat,
            fill: SheenBannerFill.muted,
            title: 'Notes',
            padding: EdgeInsets.all(SheenSpace.s),
          ),
        ),
      ),
    );
    final card = t.getRect(find.descendant(of: find.byType(SheenActionBanner), matching: find.byType(Container)).first);
    expect(t.getRect(find.byType(SheenIcon)).topLeft - card.topLeft, const Offset(SheenSpace.s, SheenSpace.s));
  });

  testWidgets('by default the banner stays a card with the light shadow', (t) async {
    await t.pumpWidget(host(banner()));
    expect(find.byType(SheenCard), findsOneWidget);
    final box = ground(t);
    expect(box.color, SheenColors.light().surface);
    expect(box.boxShadow, SheenCard.lightShadow);
  });

  testWidgets('titleWeight sets the title weight; semibold when null', (t) async {
    await t.pumpWidget(host(banner(titleWeight: SheenWeight.bold)));
    expect(t.widget<Text>(find.text('Notes')).style!.fontWeight, FontWeight.w700);
    await t.pumpWidget(host(banner()));
    expect(t.widget<Text>(find.text('Notes')).style!.fontWeight, FontWeight.w600);
  });

  testWidgets('action button: a 40 high tonal capsule under the text, 8 below it, at the start', (t) async {
    var acted = 0;
    for (final dir in TextDirection.values) {
      await t.pumpWidget(
        host(
          banner(
            fill: SheenBannerFill.muted,
            action: SheenBannerAction.button,
            actionLabel: 'Call',
            onAction: () => acted++,
          ),
          direction: dir,
        ),
      );
      expect(find.byType(SheenTextLink), findsNothing);
      final capsule = t.getRect(
        find.descendant(of: find.byType(SheenCapsuleAction), matching: find.byType(DecoratedBox)).first,
      );
      final message = t.getRect(find.text(_message));
      final title = t.getRect(find.text('Notes'));
      expect(capsule.height, SheenCapsuleAction.height);
      expect(capsule.top - message.bottom, closeTo(SheenSpace.s, .01), reason: '$dir');
      if (dir == TextDirection.ltr) {
        expect(capsule.left, closeTo(title.left, .01));
      } else {
        expect(capsule.right, closeTo(title.right, .01));
      }
      final box = t.widget<DecoratedBox>(
        find.descendant(of: find.byType(SheenCapsuleAction), matching: find.byType(DecoratedBox)).first,
      );
      final fill = (box.decoration as ShapeDecoration).color!;
      expect(fill, SheenColors.light().fillTonalOnMuted);
      expect(Color.alphaBlend(fill, SheenColors.light().surfaceMuted), isNot(SheenColors.light().surfaceMuted));
      // the label is the capsule's own: the toast's action style
      final label = t.widget<Text>(find.text('Call')).style!;
      expect(label.fontSize, 14.5);
      expect(label.fontWeight, FontWeight.w600);
      expect(label.color, SheenColors.light().text);
      await t.tap(find.text('Call'));
      await t.pump();
    }
    expect(acted, 2);
  });

  Color capsuleFill(WidgetTester t) =>
      (t
                  .widget<DecoratedBox>(
                    find.descendant(of: find.byType(SheenCapsuleAction), matching: find.byType(DecoratedBox)).first,
                  )
                  .decoration
              as ShapeDecoration)
          .color!;

  testWidgets('on a muted note the capsule shows: its fill stands off the note in light and dark', (t) async {
    for (final b in Brightness.values) {
      final colors = b == Brightness.light ? SheenColors.light() : SheenColors.dark();
      await t.pumpWidget(
        host(
          banner(fill: SheenBannerFill.muted, action: SheenBannerAction.button, actionLabel: 'Call', onAction: () {}),
          brightness: b,
        ),
      );
      final fill = capsuleFill(t);
      expect(fill, colors.fillTonalOnMuted, reason: '$b');
      // what the eye sees: the capsule over the note is not the note's own colour
      expect(Color.alphaBlend(fill, colors.surfaceMuted), isNot(colors.surfaceMuted), reason: '$b');
    }
    // the mockup's pill: sheen-web's tonal fill, text at 5 % in light, white at 8 % in dark
    expect(SheenColors.light().fillTonalOnMuted, const Color.fromRGBO(16, 19, 24, .05));
    expect(SheenColors.dark().fillTonalOnMuted, const Color.fromRGBO(255, 255, 255, .08));
  });

  testWidgets('on a card the capsule keeps the tonal fill; on a card in a sheet it takes the muted one', (t) async {
    Widget button() => banner(action: SheenBannerAction.button, actionLabel: 'Call', onAction: () {});
    await t.pumpWidget(host(button()));
    expect(capsuleFill(t), SheenColors.light().fillTonal);
    expect(Color.alphaBlend(capsuleFill(t), SheenColors.light().surface), isNot(SheenColors.light().surface));
    await t.pumpWidget(host(SheenNested(child: button())));
    expect(capsuleFill(t), SheenColors.light().fillTonalOnMuted);
  });

  testWidgets('action button centres the glyph on the text and the capsule, flat or circled', (t) async {
    for (final style in SheenBannerIcon.values) {
      await t.pumpWidget(
        host(banner(iconStyle: style, action: SheenBannerAction.button, actionLabel: 'Call', onAction: () {})),
      );
      final row = t.getRect(find.descendant(of: find.byType(SheenActionBanner), matching: find.byType(Row)).first);
      expect(t.getCenter(find.byType(SheenIcon)).dy, closeTo(row.center.dy, .5), reason: '$style');
    }
  });

  testWidgets('action button without onAction dims, and the banner is a link banner without a label', (t) async {
    await t.pumpWidget(host(banner(action: SheenBannerAction.button, actionLabel: 'Call')));
    final dim = t.widget<Opacity>(
      find.descendant(of: find.byType(SheenCapsuleAction), matching: find.byType(Opacity)).first,
    );
    expect(dim.opacity, SheenOpacity.disabled);
    await t.pumpWidget(host(banner(action: SheenBannerAction.button)));
    expect(find.byType(SheenCapsuleAction), findsNothing);
    // a flat glyph without an action stays at the top
    expect(t.getRect(find.byType(SheenIcon)).top, t.getRect(find.text('Notes')).top);
  });

  testWidgets('a screen reader hears the capsule as a button with its label', (t) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(host(banner(action: SheenBannerAction.button, actionLabel: 'Call', onAction: () {})));
    expect(
      t.getSemantics(find.descendant(of: find.byType(SheenCapsuleAction), matching: find.byType(SheenPressable))),
      matchesSemantics(label: 'Call', isButton: true, hasEnabledState: true, isEnabled: true, hasTapAction: true),
    );
    handle.dispose();
  });

  testWidgets('by default the action is a text link at the end', (t) async {
    await t.pumpWidget(host(banner(actionLabel: 'Edit', onAction: () {})));
    expect(find.byType(SheenTextLink), findsOneWidget);
    expect(find.byType(SheenCapsuleAction), findsNothing);
    expect(t.getRect(find.text('Edit')).left, greaterThan(t.getRect(find.text('Notes')).right));
  });
}
