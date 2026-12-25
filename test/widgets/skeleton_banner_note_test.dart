import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _block = ValueKey('sheen-skeleton-block');

/// The skeleton block standing for the widget [of] finds: the nearest block above it.
Finder _blockOf(Finder of) => find.ancestor(of: of, matching: find.byKey(_block)).first;

/// The 7-point corners of a block that keeps no shape of its own.
final _corners = RoundedRectangleBorder(borderRadius: BorderRadius.circular(7));

/// Checks that [block] is drawn in the track colour with [shape], and that what it stands for is hidden.
void _expectBlock(WidgetTester t, Finder block, ShapeBorder shape) {
  final d =
      t.widget<DecoratedBox>(find.descendant(of: block, matching: find.byType(DecoratedBox)).first).decoration
          as ShapeDecoration;
  expect(d.color, SheenColors.light().track);
  expect(d.shape, shape);
  expect(t.widget<Visibility>(find.descendant(of: block, matching: find.byType(Visibility)).first).visible, isFalse);
}

/// Checks that no node a screen reader reaches carries [text], and that the scope says its label.
void _expectSilent(String text) {
  expect(find.semantics.byPredicate((n) => n.label.contains(text)), findsNothing, reason: text);
  expect(find.semantics.byLabel('Loading'), findsOneWidget);
}

Widget _scoped(Widget child, {TextDirection direction = TextDirection.ltr}) => host(
  SheenSkeletonScope(label: 'Loading', child: child),
  direction: direction,
);

const _note = 'Times are in your local time, and the crew comes within the hour.';

/// A one-line note: a flat glyph and a message alone on a muted fill.
Widget _flatNote() => const SizedBox(
  width: 320,
  child: SheenActionBanner(
    icon: SheenIcons.info,
    iconStyle: SheenBannerIcon.flat,
    fill: SheenBannerFill.muted,
    message: _note,
  ),
);

Widget _banner({
  SheenBannerFill fill = SheenBannerFill.card,
  SheenBannerAction action = SheenBannerAction.link,
  VoidCallback? onAction,
  VoidCallback? onTap,
}) => SizedBox(
  width: 360,
  child: SheenActionBanner(
    icon: SheenIcons.clock,
    title: 'Prices changed',
    message: 'Two items cost less today.',
    fill: fill,
    actionLabel: 'Show',
    onAction: onAction ?? () {},
    action: action,
    onTap: onTap,
  ),
);

void main() {
  group('SheenActionBanner inside a SheenSkeletonScope', () {
    testWidgets('outside a scope nothing changes: no blocks, the glyph and texts drawn', (t) async {
      for (final w in [_flatNote(), _banner(), _banner(action: SheenBannerAction.button)]) {
        await t.pumpWidget(host(w));
        expect(find.byKey(_block), findsNothing);
        final size = t.getSize(find.byType(SheenActionBanner));
        await t.pumpWidget(_scoped(w));
        expect(t.getSize(find.byType(SheenActionBanner)), size, reason: 'the skeleton keeps the banner\'s size');
      }
    });

    for (final dir in TextDirection.values) {
      testWidgets('a note ($dir): the flat glyph hidden in its room, the message a block as wide as the text', (
        t,
      ) async {
        final h = t.ensureSemantics();
        await t.pumpWidget(_scoped(_flatNote(), direction: dir));
        final banner = t.getRect(find.byType(SheenActionBanner));
        // the glyph keeps its 18 and the 12 after it, and is not drawn
        final glyph = find.byType(SheenIcon);
        expect(t.getSize(glyph), const Size.square(18));
        expect(
          find.ancestor(of: glyph, matching: find.byKey(_block)),
          findsNothing,
          reason: 'no block for the glyph',
        );
        expect(
          t.widget<Visibility>(find.ancestor(of: glyph, matching: find.byType(Visibility)).first).visible,
          isFalse,
        );
        // the message: a block as wide as the text column and as tall as its lines
        final message = _blockOf(find.text(_note));
        final column = 320 - 2 * SheenSpace.l - 18 - SheenSpace.m;
        expect(t.getSize(message).width, column);
        expect(t.getSize(message).height, t.getSize(find.text(_note)).height);
        expect(t.getSize(find.text(_note)).height, greaterThan(13 * 1.5), reason: 'the message takes several lines');
        _expectBlock(t, message, _corners);
        final rect = t.getRect(message);
        if (dir == TextDirection.ltr) {
          expect(rect.left, banner.left + SheenSpace.l + 18 + SheenSpace.m);
        } else {
          expect(rect.right, banner.right - SheenSpace.l - 18 - SheenSpace.m);
        }
        // the note keeps its muted fill
        final shell = t.widget<Container>(
          find.ancestor(of: find.byKey(_block), matching: find.byType(Container)).first,
        );
        expect((shell.decoration! as BoxDecoration).color, SheenColors.light().surfaceMuted);
        _expectSilent('local time');
        h.dispose();
      });
    }

    for (final dir in TextDirection.values) {
      testWidgets('a banner ($dir): the circle in the track colour, the title a block of its size, the message one '
          'as wide as the text, the link drawn but inert', (t) async {
        final h = t.ensureSemantics();
        var actions = 0, taps = 0;
        await t.pumpWidget(
          _scoped(
            _banner(onAction: () => actions++, onTap: () => taps++),
            direction: dir,
          ),
        );
        final circle = _blockOf(find.byType(SheenIcon));
        expect(t.getSize(circle), const Size.square(36));
        _expectBlock(t, circle, const CircleBorder());
        final title = _blockOf(find.text('Prices changed'));
        expect(t.getSize(title), t.getSize(find.text('Prices changed')));
        // the title and the message stack with no space between them: each paints an inset line block, so the two
        // read apart (R-66)
        _expectBlock(t, title, const SheenSkeletonLineShape());
        final message = _blockOf(find.text('Two items cost less today.'));
        final link = t.getRect(find.byType(SheenTextLink));
        final column = 360 - 14 - 10 - 36 - SheenSpace.m - SheenSpace.s - link.width;
        expect(t.getSize(message).width, moreOrLessEquals(column));
        expect(t.getSize(message).height, t.getSize(find.text('Two items cost less today.')).height);
        _expectBlock(t, message, const SheenSkeletonLineShape());
        // the title and the message start where the text does, after the circle
        final banner = t.getRect(find.byType(SheenActionBanner));
        for (final block in [title, message]) {
          final rect = t.getRect(block);
          if (dir == TextDirection.ltr) {
            expect(rect.left, banner.left + 14 + 36 + SheenSpace.m);
          } else {
            expect(rect.right, banner.right - 14 - 36 - SheenSpace.m);
          }
        }
        // the link stays drawn, as the web's loading page leaves links, and takes no taps
        expect(find.ancestor(of: find.text('Show'), matching: find.byKey(_block)), findsNothing);
        await t.tap(find.text('Show'), warnIfMissed: false);
        await t.tap(find.byType(SheenActionBanner), warnIfMissed: false);
        expect((actions, taps), (0, 0));
        _expectSilent('Prices changed');
        _expectSilent('Two items');
        _expectSilent('Show');
        h.dispose();
      });
    }

    testWidgets('a capsule action: a block of the capsule\'s size, 40 high, inert', (t) async {
      var actions = 0;
      await t.pumpWidget(_scoped(_banner(action: SheenBannerAction.button, onAction: () => actions++)));
      final capsule = _blockOf(find.text('Show'));
      // the capsule's own 40, not its 44 tap area
      expect(t.getSize(capsule).height, 40);
      expect(t.getSize(capsule).width, greaterThan(t.getSize(find.text('Show')).width));
      _expectBlock(t, capsule, _corners);
      await t.tap(find.text('Show'), warnIfMissed: false);
      expect(actions, 0);
    });

    for (final fill in SheenBannerFill.values) {
      testWidgets('the banner keeps its shell ($fill)', (t) async {
        final card = find.descendant(of: find.byType(SheenActionBanner), matching: find.byType(SheenCard));
        final note = find.descendant(of: find.byType(SheenActionBanner), matching: find.byType(Container)).first;
        Object? shell() => switch (fill) {
          SheenBannerFill.card => t.widget<SheenCard>(card).radius,
          SheenBannerFill.muted ||
          SheenBannerFill.tinted ||
          SheenBannerFill.alert => t.widget<Container>(note).decoration,
        };
        await t.pumpWidget(host(_banner(fill: fill)));
        final (size, before) = (t.getSize(find.byType(SheenActionBanner)), shell());
        await t.pumpWidget(_scoped(_banner(fill: fill)));
        expect(t.getSize(find.byType(SheenActionBanner)), size);
        expect(shell(), before);
      });
    }
  });

  group('SheenSectionNote inside a SheenSkeletonScope', () {
    const text = 'Prices include tax. The final price shows before you pay.';
    Widget note() => const SizedBox(width: 320, child: SheenSectionNote(text));

    testWidgets('outside a scope nothing changes', (t) async {
      await t.pumpWidget(host(note()));
      expect(find.byKey(_block), findsNothing);
      final size = t.getSize(find.byType(SheenSectionNote));
      await t.pumpWidget(_scoped(note()));
      expect(t.getSize(find.byType(SheenSectionNote)), size);
    });

    for (final dir in TextDirection.values) {
      // the note keeps no room of its own (0.6.22), so its block is the whole note
      testWidgets('a block as wide as the note and as tall as its lines ($dir)', (t) async {
        final h = t.ensureSemantics();
        await t.pumpWidget(_scoped(note(), direction: dir));
        final block = _blockOf(find.text(text));
        final rect = t.getRect(block);
        final noteRect = t.getRect(find.byType(SheenSectionNote));
        expect(rect.width, 320);
        expect(rect.height, t.getSize(find.text(text)).height);
        expect(t.getSize(find.text(text)).height, greaterThan(13 * 1.5), reason: 'the note takes several lines');
        expect(rect, noteRect);
        _expectBlock(t, block, _corners);
        _expectSilent('Prices include');
        h.dispose();
      });
    }
  });

  testWidgets('the banner\'s and the note\'s blocks pulse with the scope', (t) async {
    await t.pumpWidget(
      _scoped(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _flatNote(),
            _banner(action: SheenBannerAction.button),
            const SheenSectionNote('Prices include tax.'),
          ],
        ),
      ),
    );
    final fades = t.widgetList<FadeTransition>(find.byKey(_block)).toList();
    expect(fades, hasLength(6), reason: 'the note\'s message; circle, title, message, capsule; the section note');
    final pulses = {for (final f in fades) f.opacity};
    expect(pulses, hasLength(1), reason: 'every block fades with the one pulse of the scope');
    await t.pump(const Duration(milliseconds: 700));
    expect(pulses.single.value, moreOrLessEquals(.55, epsilon: .001));
  });
}
