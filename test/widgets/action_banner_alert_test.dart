import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';
import 'package:sheen/src/widgets/capsule_action.dart';

import '../helpers.dart';

const _title = 'Code not valid';

const _message = 'It expired on 29 Sep.';

Widget _banner({
  SheenBannerFill fill = SheenBannerFill.alert,
  SheenTone tone = SheenTone.danger,
  SheenBannerIcon iconStyle = SheenBannerIcon.flat,
  SheenBannerIconColor iconColor = SheenBannerIconColor.tone,
  String? action,
}) => SizedBox(
  width: 339,
  child: SheenActionBanner(
    icon: SheenIcons.warning,
    iconStyle: iconStyle,
    iconColor: iconColor,
    fill: fill,
    tone: tone,
    title: _title,
    message: _message,
    action: SheenBannerAction.button,
    actionLabel: action,
    onAction: action == null ? null : () {},
  ),
);

Finder get _box => find.descendant(of: find.byType(SheenActionBanner), matching: find.byType(Container)).first;

BoxDecoration _ground(WidgetTester t) => t.widget<Container>(_box).decoration! as BoxDecoration;

Color? _glyph(WidgetTester t) => t.widget<SheenIcon>(find.byType(SheenIcon)).color;

void main() {
  group('SheenBannerFill.alert', () {
    testWidgets('lays the tone at 12 % over the surface, opaque and flat, in light and dark', (t) async {
      for (final b in Brightness.values) {
        final c = b == Brightness.light ? SheenColors.light() : SheenColors.dark();
        for (final (tone, color) in [(SheenTone.danger, c.danger), (SheenTone.warning, c.warning)]) {
          await t.pumpWidget(host(_banner(tone: tone), brightness: b));
          final box = _ground(t);
          expect(box.color, Color.alphaBlend(color.withValues(alpha: .12), c.surface), reason: '$b $tone');
          expect(box.color!.a, 1, reason: '$b $tone');
          expect(box.boxShadow, isNull, reason: '$b $tone');
        }
      }
    });

    testWidgets('keeps the size, corners and type of a muted note, in both directions, at the largest text too', (
      t,
    ) async {
      for (final (direction, action, scale) in [
        for (final direction in TextDirection.values)
          for (final action in [null, 'See offers'])
            for (final scale in [1.0, largestTextScale]) (direction, action, scale),
      ]) {
        await t.pumpWidget(
          host(
            _banner(fill: SheenBannerFill.muted, action: action),
            direction: direction,
            textScale: scale,
          ),
        );
        final note = t.getRect(_box);
        final corners = _ground(t).borderRadius;
        final title = t.getRect(find.text(_title));
        final message = t.getRect(find.text(_message));
        final type = t.widget<Text>(find.text(_title)).style;

        await t.pumpWidget(
          host(
            _banner(action: action),
            direction: direction,
            textScale: scale,
          ),
        );
        final reason = '$direction $action at $scale';
        expect(t.getRect(_box), note, reason: reason);
        expect(_ground(t).borderRadius, corners, reason: reason);
        expect(t.getRect(find.text(_title)), title, reason: reason);
        expect(t.getRect(find.text(_message)), message, reason: reason);
        expect(t.widget<Text>(find.text(_title)).style, type, reason: reason);
      }
    });

    testWidgets('sets its capsule in the fill of a muted ground', (t) async {
      await t.pumpWidget(host(_banner(action: 'See offers')));
      expect(t.widget<SheenCapsuleAction>(find.byType(SheenCapsuleAction)).fill, SheenColors.light().fillTonalOnMuted);
    });
  });

  group('SheenActionBanner.iconColor', () {
    testWidgets('is the tone by default, on every fill', (t) async {
      expect(const SheenActionBanner(icon: SheenIcons.info, title: _title).iconColor, SheenBannerIconColor.tone);
      for (final fill in SheenBannerFill.values) {
        await t.pumpWidget(host(_banner(fill: fill)));
        expect(_glyph(t), SheenColors.light().danger, reason: '$fill');
      }
    });

    testWidgets('text draws the glyph in the text colour and leaves the ground in the tone', (t) async {
      for (final b in Brightness.values) {
        final c = b == Brightness.light ? SheenColors.light() : SheenColors.dark();
        await t.pumpWidget(host(_banner(iconColor: SheenBannerIconColor.text), brightness: b));
        expect(_glyph(t), c.text, reason: '$b');
        expect(_ground(t).color, Color.alphaBlend(c.danger.withValues(alpha: .12), c.surface), reason: '$b');
      }
    });

    testWidgets('text takes the circle of a circled glyph along', (t) async {
      await t.pumpWidget(
        host(
          _banner(fill: SheenBannerFill.muted, iconStyle: SheenBannerIcon.circle, iconColor: SheenBannerIconColor.text),
        ),
      );
      final text = SheenColors.light().text;
      expect(_glyph(t), text);
      final circle = find.ancestor(of: find.byType(SheenIcon), matching: find.byType(Container)).first;
      expect((t.widget<Container>(circle).decoration! as BoxDecoration).color, text.withValues(alpha: .14));
    });
  });
}
