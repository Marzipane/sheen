import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _title = 'Payment failed';

const _message = 'Your card was declined. Try another card.';

/// The text colour of sheen's web pages (`--sheen-text`), which their alert's body under a title takes.
const _textLight = Color(0xFF101318), _textDark = Color(0xFFF5F6F8);

/// The secondary text colour of sheen's web pages (`--sheen-text-secondary`).
const _secondaryLight = Color(0xFF555B66), _secondaryDark = Color(0xFFA9B0BD);

Color? _colorOf(WidgetTester t, String text) => t.widget<Text>(find.text(text)).style!.color;

Widget _banner({String? title = _title, SheenBannerMessageColor? color, SheenBannerFill fill = SheenBannerFill.card}) =>
    SizedBox(
      width: 360,
      child: color == null
          ? SheenActionBanner(
              icon: SheenIcons.info,
              tone: SheenTone.danger,
              title: title,
              message: _message,
              fill: fill,
            )
          : SheenActionBanner(
              icon: SheenIcons.info,
              tone: SheenTone.danger,
              title: title,
              message: _message,
              fill: fill,
              messageColor: color,
            ),
    );

void main() {
  group('SheenActionBanner.messageColor', () {
    testWidgets('defaults to the secondary text colour under a title, as before, on every fill', (t) async {
      expect(
        const SheenActionBanner(icon: SheenIcons.info, title: _title).messageColor,
        SheenBannerMessageColor.secondary,
      );
      for (final fill in SheenBannerFill.values) {
        for (final (brightness, secondary) in [
          (Brightness.light, _secondaryLight),
          (Brightness.dark, _secondaryDark),
        ]) {
          await t.pumpWidget(host(_banner(fill: fill), brightness: brightness));
          expect(_colorOf(t, _message), secondary, reason: '$fill $brightness');
        }
      }
    });

    testWidgets('text sets the message under a title in the text colour, near-black in light and near-white in dark', (
      t,
    ) async {
      for (final fill in SheenBannerFill.values) {
        for (final (brightness, text) in [(Brightness.light, _textLight), (Brightness.dark, _textDark)]) {
          await t.pumpWidget(
            host(
              _banner(fill: fill, color: SheenBannerMessageColor.text),
              brightness: brightness,
            ),
          );
          expect(_colorOf(t, _message), text, reason: '$fill $brightness');
          expect(_colorOf(t, _title), text, reason: 'the title keeps the text colour too');
        }
      }
    });

    testWidgets('only the colour changes: the sizes, the weight and the layout stay', (t) async {
      Future<(TextStyle, Rect, Size)> measure(SheenBannerMessageColor color) async {
        await t.pumpWidget(
          host(
            _banner(color: color, fill: SheenBannerFill.tinted),
            direction: TextDirection.rtl,
            textScale: 1.3,
          ),
        );
        return (
          t.widget<Text>(find.text(_message)).style!,
          t.getRect(find.text(_message)),
          t.getSize(find.byType(SheenActionBanner)),
        );
      }

      final secondary = await measure(SheenBannerMessageColor.secondary);
      final text = await measure(SheenBannerMessageColor.text);
      expect(text.$1.copyWith(color: secondary.$1.color), secondary.$1);
      expect(text.$2, secondary.$2);
      expect(text.$3, secondary.$3);
    });

    testWidgets('a message alone keeps the text colour whatever messageColor says', (t) async {
      for (final color in SheenBannerMessageColor.values) {
        await t.pumpWidget(host(_banner(title: null, color: color)));
        expect(_colorOf(t, _message), _textLight, reason: '$color');
      }
    });
  });
}
