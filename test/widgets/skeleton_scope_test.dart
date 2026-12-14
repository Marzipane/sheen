import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _block = ValueKey('sheen-skeleton-block');

/// The skeleton block standing for the widget [of] finds: the nearest block above it.
Finder _blockOf(Finder of) => find.ancestor(of: of, matching: find.byKey(_block)).first;

ShapeDecoration _decorationOf(WidgetTester t, Finder block) =>
    t.widget<DecoratedBox>(find.descendant(of: block, matching: find.byType(DecoratedBox)).first).decoration
        as ShapeDecoration;

Widget _rows() => Column(
  children: [
    SheenListRow(
      icon: SheenIcons.calendar,
      title: 'Order',
      subtitle: 'Tomorrow, 10:00',
      below: const SheenStatusPill(label: 'Booked', tone: SheenTone.success, size: SheenPillSize.medium),
      onTap: () {},
    ),
    SheenListRow(icon: SheenIcons.van, iconShape: BoxShape.circle, title: 'Delivery', value: 'AED 20', onTap: () {}),
  ],
);

Widget _scoped(Widget child, {Brightness brightness = Brightness.light, bool reduceMotion = false}) => host(
  SheenSkeletonScope(label: 'Loading', child: child),
  brightness: brightness,
  reduceMotion: reduceMotion,
);

void main() {
  testWidgets('outside a scope nothing changes: no blocks, the texts and glyphs as they were', (t) async {
    await t.pumpWidget(host(_rows()));
    expect(find.byKey(_block), findsNothing);
    final plain = t.getSize(find.byType(SheenListRow).first);
    await t.pumpWidget(_scoped(_rows()));
    expect(t.getSize(find.byType(SheenListRow).first), plain, reason: 'a skeleton row keeps the row\'s size');
  });

  for (final b in Brightness.values) {
    testWidgets(
      'a list row: the tile keeps its shape in the track colour, each line a block as wide as the text ($b)',
      (t) async {
        await t.pumpWidget(_scoped(_rows(), brightness: b));
        final c = b == Brightness.light ? SheenColors.light() : SheenColors.dark();
        // the 30 tile with 8-point corners, its glyph hidden
        final tile = _blockOf(find.byType(SheenIcon).first);
        expect(t.getSize(tile), const Size.square(30));
        final tileShape = _decorationOf(t, tile);
        expect(tileShape.color, c.track);
        expect(tileShape.shape, RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)));
        expect(
          t
              .widget<Visibility>(
                find.ancestor(of: find.byType(SheenIcon).first, matching: find.byType(Visibility)).first,
              )
              .visible,
          isFalse,
        );
        // a round tile stays round
        final round = _blockOf(
          find.descendant(of: find.byType(SheenListRow).last, matching: find.byType(SheenIcon)).first,
        );
        expect(_decorationOf(t, round).shape, const CircleBorder());
        // the title and the subtitle: as wide as the text column, as tall as their lines; stacked with no space
        // between them, each paints an inset line block, so the two read apart (R-66)
        final title = _blockOf(find.text('Order')), subtitle = _blockOf(find.text('Tomorrow, 10:00'));
        final column = t.getRect(find.ancestor(of: find.text('Order'), matching: find.byType(Expanded)).first);
        expect(t.getRect(title).width, column.width);
        expect(t.getRect(subtitle).width, column.width);
        expect(t.getRect(title).left, column.left);
        expect(t.getSize(title).height, t.getSize(find.text('Order')).height);
        expect(t.getRect(subtitle).top, t.getRect(title).bottom);
        expect(_decorationOf(t, title).color, c.track);
        expect(_decorationOf(t, title).shape, const SheenSkeletonLineShape());
        expect(_decorationOf(t, subtitle).shape, const SheenSkeletonLineShape());
        // the pill and the value: blocks of their own size
        final pill = _blockOf(find.text('Booked'));
        expect(t.getSize(pill).height, 26);
        expect(t.getSize(pill).width, lessThan(column.width));
        expect(_decorationOf(t, pill).shape, RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)));
        expect(t.getSize(_blockOf(find.text('AED 20'))), t.getSize(find.text('AED 20')));
      },
    );
  }

  testWidgets('a skeleton row hides its chevron, takes no taps and says nothing; the scope says its label', (t) async {
    final h = t.ensureSemantics();
    var taps = 0;
    await t.pumpWidget(_scoped(SheenListRow(title: 'Order', onTap: () => taps++)));
    final chevron = find.byWidgetPredicate((w) => w is SheenIcon && w.name == SheenIcons.chevron);
    expect(t.widget<Visibility>(find.ancestor(of: chevron, matching: find.byType(Visibility)).first).visible, isFalse);
    await t.tap(find.byType(SheenListRow), warnIfMissed: false);
    expect(taps, 0);
    expect(find.bySemanticsLabel('Loading'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Order')), findsNothing);
    h.dispose();
  });

  testWidgets('a tile row: caption, title and subtitle are blocks as wide as the text column', (t) async {
    await t.pumpWidget(
      _scoped(
        const SheenTileRow(icon: SheenIcons.calendar, caption: 'Tomorrow', title: 'Deep clean', subtitle: '10:00'),
      ),
    );
    final column = t.getRect(find.ancestor(of: find.text('Deep clean'), matching: find.byType(Expanded)).first);
    for (final line in ['Tomorrow', 'Deep clean', '10:00']) {
      expect(t.getRect(_blockOf(find.text(line))).width, column.width, reason: line);
    }
    expect(t.getSize(_blockOf(find.byType(SheenIcon))), const Size.square(30));
  });

  testWidgets('a tile row\'s three lines paint as three blocks, apart, not one', (t) async {
    await t.pumpWidget(
      _scoped(
        const SheenTileRow(icon: SheenIcons.calendar, caption: 'Tomorrow', title: 'Deep clean', subtitle: '10:00'),
      ),
    );
    // the part of each line's box its block paints
    Rect painted(String line) {
      final block = _blockOf(find.text(line));
      final box = t.getRect(block);
      return _decorationOf(t, block).shape.getOuterPath(box).getBounds();
    }

    final [caption, title, subtitle] = [
      for (final l in ['Tomorrow', 'Deep clean', '10:00']) painted(l),
    ];
    expect(title.top - caption.bottom, greaterThanOrEqualTo(4), reason: 'the caption and title blocks touch');
    expect(subtitle.top - title.bottom, greaterThanOrEqualTo(4), reason: 'the title and subtitle blocks touch');
    // each line's box keeps its place, so nothing moves when the content arrives
    expect(t.getRect(_blockOf(find.text('Deep clean'))).height, greaterThan(title.height));
  });

  testWidgets('buttons become blocks of their own size', (t) async {
    await t.pumpWidget(
      _scoped(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SheenPrimaryButton(label: 'Track', expand: true, onPressed: () {}),
            SheenSecondaryButton(label: 'Call', onPressed: () {}),
          ],
        ),
      ),
    );
    final primary = _blockOf(find.text('Track')), secondary = _blockOf(find.text('Call'));
    expect(t.getSize(primary), t.getSize(find.byType(SheenPrimaryButton)));
    expect(t.getSize(secondary), t.getSize(find.byType(SheenSecondaryButton)));
    expect(t.getSize(secondary).height, SheenControlSize.button);
  });

  testWidgets('a page: the large title and a section label are blocks, the bar and the bottom bar stay', (t) async {
    final h = t.ensureSemantics();
    await t.pumpWidget(
      _scoped(
        SheenPage(
          title: 'Orders',
          onBack: () {},
          barTitle: 'Orders',
          bottom: SheenPrimaryButton(label: 'New order', expand: true, onPressed: () {}),
          children: [
            const SheenSectionLabel('Later'),
            SheenListRow(title: 'Order', onTap: () {}),
          ],
        ),
      ),
    );
    final page = t.getRect(find.byType(SheenPage));
    final title = _blockOf(find.text('Orders').first);
    expect(t.getSize(title).width, greaterThan(page.width / 2));
    expect(t.getSize(_blockOf(find.text('LATER'))).width, t.getSize(title).width);
    // the bar title, the back button and the bottom bar are not blocks
    expect(find.ancestor(of: find.byType(SheenToolbarTitle), matching: find.byKey(_block)), findsNothing);
    expect(find.ancestor(of: find.text('New order'), matching: find.byKey(_block)), findsNothing);
    expect(find.bySemanticsLabel('Back'), findsOneWidget);
    h.dispose();
  });

  testWidgets('the blocks pulse to 55 % and back every 1.4 seconds', (t) async {
    await t.pumpWidget(_scoped(const SheenStatusPill(label: 'Booked', tone: SheenTone.success)));
    double opacity() => t.widget<FadeTransition>(find.byKey(_block)).opacity.value;
    expect(opacity(), 1);
    await t.pump(const Duration(milliseconds: 700));
    expect(opacity(), moreOrLessEquals(.55, epsilon: .001));
    await t.pump(const Duration(milliseconds: 350));
    expect(opacity(), allOf(greaterThan(.55), lessThan(1)));
    await t.pump(const Duration(milliseconds: 350));
    expect(opacity(), moreOrLessEquals(1, epsilon: .001));
  });

  testWidgets('with Reduce Motion the blocks hold still at full opacity', (t) async {
    await t.pumpWidget(_scoped(const SheenStatusPill(label: 'Booked', tone: SheenTone.success), reduceMotion: true));
    await t.pump(const Duration(milliseconds: 700));
    expect(t.widget<FadeTransition>(find.byKey(_block)).opacity.value, 1);
    expect(t.hasRunningAnimations, isFalse);
  });

  testWidgets('SheenSkeletonKeep keeps what is under it; SheenSkeletonBlock greys your own content', (t) async {
    await t.pumpWidget(
      _scoped(
        const Column(
          children: [
            SheenSkeletonKeep(
              child: SheenStatusPill(label: 'Kept', tone: SheenTone.success),
            ),
            SheenSkeletonBlock(fit: SheenSkeletonFit.width, child: Text('AED 212')),
          ],
        ),
      ),
    );
    expect(find.ancestor(of: find.text('Kept'), matching: find.byKey(_block)), findsNothing);
    expect(t.getSize(_blockOf(find.text('AED 212'))).width, t.getSize(find.byType(Column)).width);
  });
}
