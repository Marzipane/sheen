import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';
import 'package:sheen/src/widgets/capsule_action.dart';

import '../helpers.dart';

const _title = 'Code applied';
const _message = 'You save 20 on this order.';
const _note = 'The card was declined.';
const _shot = ValueKey('shot');
const _block = ValueKey('sheen-skeleton-block');

/// The space a muted note keeps at its sides.
const _side = SheenSpace.l;

/// A muted note with a flat glyph and a capsule action, [width] wide.
Widget _banner({
  SheenBannerActionPlacement? placement,
  SheenBannerAction action = SheenBannerAction.button,
  SheenBannerAlign? align,
  String? title = _title,
  String message = _message,
  VoidCallback? onAction,
  double width = 358,
}) => SizedBox(
  width: width,
  child: placement == null
      ? SheenActionBanner(
          icon: SheenIcons.check,
          iconStyle: SheenBannerIcon.flat,
          tone: SheenTone.success,
          fill: SheenBannerFill.muted,
          title: title,
          message: message,
          actionLabel: 'Remove',
          onAction: onAction,
          action: action,
          align: align,
        )
      : SheenActionBanner(
          icon: SheenIcons.check,
          iconStyle: SheenBannerIcon.flat,
          tone: SheenTone.success,
          fill: SheenBannerFill.muted,
          title: title,
          message: message,
          actionLabel: 'Remove',
          onAction: onAction,
          action: action,
          actionPlacement: placement,
          align: align,
        ),
);

Rect _capsule(WidgetTester t) => t.getRect(find.byType(SheenCapsuleAction));

Rect _bannerRect(WidgetTester t) => t.getRect(find.byType(SheenActionBanner));

/// The text's box: the title over the message, or the message alone.
Rect _text(WidgetTester t, {bool title = true}) {
  final message = t.getRect(find.text(title ? _message : _note));
  return title ? t.getRect(find.text(_title)).expandToInclude(message) : message;
}

void main() {
  group('SheenActionBanner.actionPlacement end', () {
    for (final dir in TextDirection.values) {
      testWidgets('the capsule sits at the end, beside the text and centred on it, 16 from the note\'s end ($dir)', (
        t,
      ) async {
        await t.pumpWidget(
          host(
            _banner(placement: SheenBannerActionPlacement.end, onAction: () {}),
            direction: dir,
          ),
        );
        final banner = _bannerRect(t), capsule = _capsule(t), text = _text(t);
        expect(capsule.center.dy, moreOrLessEquals(text.center.dy, epsilon: .5));
        expect(t.getSize(find.byType(SheenCapsuleAction)).height, SheenSpace.hit, reason: 'the 40 capsule in its 44');
        final glyph = t.getRect(
          find.descendant(of: find.byType(SheenActionBanner), matching: find.byType(SheenIcon)).first,
        );
        if (dir == TextDirection.ltr) {
          expect(capsule.right, banner.right - _side);
          expect(capsule.left, greaterThanOrEqualTo(text.right + SheenSpace.m));
          // the text starts after the glyph and its gap, and takes the room the capsule leaves
          expect(text.left, glyph.right + SheenSpace.m);
        } else {
          expect(capsule.left, banner.left + _side);
          expect(capsule.right, lessThanOrEqualTo(text.left - SheenSpace.m));
          expect(text.right, glyph.left - SheenSpace.m);
        }
        // one row: the note is as tall as the taller of the text and the capsule's tap area, with its padding
        expect(banner.height, moreOrLessEquals(2 * SheenSpace.ml + math.max(text.height, SheenSpace.hit), epsilon: .5));
      });

      testWidgets('a one-line note stands level with its capsule ($dir)', (t) async {
        await t.pumpWidget(
          host(
            _banner(placement: SheenBannerActionPlacement.end, title: null, message: _note, onAction: () {}),
            direction: dir,
          ),
        );
        final capsule = _capsule(t), note = _text(t, title: false);
        expect(capsule.center.dy, moreOrLessEquals(note.center.dy, epsilon: .5));
        final glyph = t.getRect(
          find.descendant(of: find.byType(SheenActionBanner), matching: find.byType(SheenIcon)).first,
        );
        expect(glyph.center.dy, moreOrLessEquals(note.center.dy, epsilon: .5));
      });

      testWidgets('at the largest text size the capsule moves under the text, at the end ($dir)', (t) async {
        await t.pumpWidget(
          host(
            _banner(placement: SheenBannerActionPlacement.end, onAction: () {}),
            direction: dir,
            textScale: 3.1,
          ),
        );
        expect(t.takeException(), isNull);
        final banner = _bannerRect(t), capsule = _capsule(t), text = _text(t);
        // the capsule's tap area reaches 2 past its 40, so the capsule itself starts SheenSpace.s under the text
        expect(capsule.top, moreOrLessEquals(text.bottom + SheenSpace.s - 2, epsilon: .5));
        if (dir == TextDirection.ltr) {
          expect(capsule.right, banner.right - _side);
        } else {
          expect(capsule.left, banner.left + _side);
        }
        expect(find.text('Remove'), findsOneWidget);
      });

      testWidgets('align top lines the capsule\'s top up with the text\'s ($dir)', (t) async {
        await t.pumpWidget(
          host(
            _banner(placement: SheenBannerActionPlacement.end, align: SheenBannerAlign.top, onAction: () {}),
            direction: dir,
          ),
        );
        expect(_capsule(t).top, moreOrLessEquals(_text(t).top, epsilon: .5));
      });
    }

    testWidgets('the capsule stays beside the text while it takes at most half of what the two share', (t) async {
      await t.pumpWidget(host(_banner(placement: SheenBannerActionPlacement.end, onAction: () {})));
      final capsule = t.getSize(find.byType(SheenCapsuleAction)).width;
      // the note less its sides, the 18-point glyph and its gap leaves the text, the gap and the capsule
      double noteFor(double shared) => shared + SheenSpace.m + 2 * _side + 18 + SheenSpace.m;
      await t.pumpWidget(
        host(_banner(placement: SheenBannerActionPlacement.end, width: noteFor(2 * capsule), onAction: () {})),
      );
      expect(_capsule(t).center.dy, moreOrLessEquals(_text(t).center.dy, epsilon: .5), reason: 'half: beside');
      await t.pumpWidget(
        host(_banner(placement: SheenBannerActionPlacement.end, width: noteFor(2 * capsule) - 1, onAction: () {})),
      );
      expect(_capsule(t).top, greaterThan(_text(t).bottom), reason: 'more than half: under');
    });

    testWidgets('the capsule takes its tap and says its label', (t) async {
      final h = t.ensureSemantics();
      var taps = 0;
      await t.pumpWidget(host(_banner(placement: SheenBannerActionPlacement.end, onAction: () => taps++)));
      await t.tap(find.text('Remove'));
      expect(taps, 1);
      expect(find.semantics.byLabel('Remove'), findsOneWidget);
      h.dispose();
    });

    testWidgets('an IntrinsicHeight around the note gets its height', (t) async {
      await t.pumpWidget(
        host(
          IntrinsicHeight(
            child: _banner(placement: SheenBannerActionPlacement.end, onAction: () {}),
          ),
        ),
      );
      expect(t.takeException(), isNull);
      expect(_capsule(t).center.dy, moreOrLessEquals(_text(t).center.dy, epsilon: .5));
    });

    testWidgets('a link action ignores it: the link stays where it was', (t) async {
      await t.pumpWidget(host(_banner(action: SheenBannerAction.link, onAction: () {})));
      final before = t.getRect(find.byType(SheenTextLink));
      await t.pumpWidget(
        host(_banner(action: SheenBannerAction.link, placement: SheenBannerActionPlacement.end, onAction: () {})),
      );
      expect(t.getRect(find.byType(SheenTextLink)), before);
    });
  });

  group('SheenActionBanner.actionPlacement under, the default', () {
    for (final dir in TextDirection.values) {
      testWidgets('the capsule sits under the text, at the start ($dir)', (t) async {
        for (final placement in [null, SheenBannerActionPlacement.under]) {
          await t.pumpWidget(
            host(
              _banner(placement: placement, onAction: () {}),
              direction: dir,
            ),
          );
          final capsule = _capsule(t), text = _text(t);
          expect(capsule.top, moreOrLessEquals(text.bottom + SheenSpace.s - 2, epsilon: .5), reason: '$placement');
          if (dir == TextDirection.ltr) {
            expect(capsule.left, text.left, reason: '$placement');
          } else {
            expect(capsule.right, text.right, reason: '$placement');
          }
        }
      });
    }
  });

  group('SheenActionBanner in a SheenSkeletonScope', () {
    for (final placement in SheenBannerActionPlacement.values) {
      testWidgets('on a muted note the title and message bars stand apart, the note showing between ($placement)', (
        t,
      ) async {
        await t.pumpWidget(
          host(
            RepaintBoundary(
              key: _shot,
              child: SheenSkeletonScope(
                label: 'Loading',
                child: _banner(placement: placement),
              ),
            ),
          ),
        );
        final origin = t.getTopLeft(find.byKey(_shot));
        final title = t.getRect(find.text(_title)).shift(-origin);
        final message = t.getRect(find.text(_message)).shift(-origin);
        expect(title.bottom, message.top, reason: 'the two lines stack with no space between them');
        final x = title.left + 4;
        final capture = t.renderObject<RenderRepaintBoundary>(find.byKey(_shot)).toImage();
        final colours = (await t.runAsync(() async {
          final image = await capture;
          final data = await image.toByteData();
          Color at(double dx, double dy) {
            final v = data!.getUint32((dy.floor() * image.width + dx.floor()) * 4);
            return Color((v & 0xFF) << 24 | v >> 8);
          }

          final out = [at(x, title.center.dy), at(x, title.bottom), at(x, message.center.dy)];
          image.dispose();
          return out;
        }))!;
        final light = SheenColors.light();
        expect(colours[0], light.track, reason: 'the title bar');
        expect(colours[1], light.surfaceMuted, reason: 'between the bars, the note');
        expect(colours[2], light.track, reason: 'the message bar');
      });
    }

    testWidgets('a capsule with no action yet is a block at the skeleton\'s full strength, not dimmed', (t) async {
      await t.pumpWidget(
        host(
          SheenSkeletonScope(
            label: 'Loading',
            child: _banner(placement: SheenBannerActionPlacement.end),
          ),
        ),
      );
      final capsuleBlock = find.descendant(of: find.byType(SheenCapsuleAction), matching: find.byKey(_block));
      expect(capsuleBlock, findsOneWidget);
      final dims = t
          .widgetList<Opacity>(find.ancestor(of: capsuleBlock, matching: find.byType(Opacity)))
          .where((o) => o.opacity < 1);
      expect(dims, isEmpty);
    });

    testWidgets('outside a skeleton a capsule with no action still dims', (t) async {
      await t.pumpWidget(host(_banner(placement: SheenBannerActionPlacement.end)));
      // the capsule's own opacity, its outermost
      final opacity = t.widget<Opacity>(
        find.descendant(of: find.byType(SheenCapsuleAction), matching: find.byType(Opacity)).first,
      );
      expect(opacity.opacity, SheenOpacity.disabled);
    });
  });
}
