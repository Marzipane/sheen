import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';
import 'package:sheen/src/widgets/capsule_action.dart';

import '../helpers.dart';

const _title = 'Confirm the new item';
const _message = 'The list changed. Confirm it once so it can be used.';

Widget _banner({SheenBannerAlign? align, bool button = true}) => SizedBox(
  width: 340,
  child: SheenActionBanner(
    icon: SheenIcons.shield,
    iconStyle: SheenBannerIcon.flat,
    tone: SheenTone.warning,
    title: _title,
    message: _message,
    actionLabel: button ? 'Confirm' : null,
    action: SheenBannerAction.button,
    onAction: () {},
    align: align,
  ),
);

Rect _glyph(WidgetTester t) =>
    t.getRect(find.descendant(of: find.byType(SheenActionBanner), matching: find.byType(SheenIcon)).first);

/// The height of the title's first line: the full line box of its first letter.
double _firstLine(WidgetTester t) => t
    .renderObject<RenderParagraph>(find.text(_title))
    .getBoxesForSelection(const TextSelection(baseOffset: 0, extentOffset: 1), boxHeightStyle: ui.BoxHeightStyle.max)
    .first
    .bottom;

void main() {
  for (final dir in TextDirection.values) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('by default a flat glyph centres on the text and the capsule under it ($dir, text scale $scale)', (
        t,
      ) async {
        await t.pumpWidget(host(_banner(), direction: dir, textScale: scale));
        final glyph = _glyph(t);
        final title = t.getRect(find.text(_title));
        final capsule = t.getRect(find.byType(SheenCapsuleAction));
        expect(glyph.center.dy, closeTo((title.top + capsule.bottom) / 2, .5));
        expect(glyph.top, greaterThan(title.top + _firstLine(t)), reason: 'it sits below the first line');
        if (dir == TextDirection.ltr) {
          expect(glyph.right, lessThanOrEqualTo(title.left));
        } else {
          expect(glyph.left, greaterThanOrEqualTo(title.right));
        }
      });

      testWidgets('align top keeps the glyph level with the title\'s first line, with or without the capsule '
          '($dir, text scale $scale)', (t) async {
        for (final (align, button) in [(SheenBannerAlign.top, true), (SheenBannerAlign.top, false), (null, false)]) {
          final reason = 'align $align, button $button';
          await t.pumpWidget(
            host(
              _banner(align: align, button: button),
              direction: dir,
              textScale: scale,
            ),
          );
          final glyph = _glyph(t);
          final title = t.getRect(find.text(_title));
          expect(glyph.top, closeTo(title.top, .01), reason: reason);
          expect(glyph.bottom, lessThanOrEqualTo(title.top + _firstLine(t)), reason: reason);
          if (dir == TextDirection.ltr) {
            expect(glyph.right, lessThanOrEqualTo(title.left), reason: reason);
          } else {
            expect(glyph.left, greaterThanOrEqualTo(title.right), reason: reason);
          }
          if (button) {
            final message = t.getRect(find.text(_message));
            final capsule = t.getRect(find.byType(SheenCapsuleAction));
            expect(capsule.top, greaterThan(message.bottom), reason: 'the capsule stays under the text ($reason)');
          }
        }
      });
    }
  }
}
