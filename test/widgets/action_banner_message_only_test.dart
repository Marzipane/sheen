import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

// the test font sets every glyph as a square of the font size: 16 glyphs fit one line of the 360-point note
const _line = 'Times are local.';

Widget note({
  SheenBannerFill fill = SheenBannerFill.muted,
  SheenBannerIcon iconStyle = SheenBannerIcon.flat,
  SheenBannerAlign? align,
  String message = _line,
  double width = 360,
  String? actionLabel,
}) => SizedBox(
  width: width,
  child: SheenActionBanner(
    icon: SheenIcons.info,
    iconStyle: iconStyle,
    align: align,
    fill: fill,
    message: message,
    actionLabel: actionLabel,
    onAction: actionLabel == null ? null : () {},
  ),
);

Rect card(WidgetTester t) =>
    t.getRect(find.descendant(of: find.byType(SheenActionBanner), matching: find.byType(Container)).first);

void main() {
  testWidgets('message alone: one footnote line, 13/400 in the text colour, and no title line', (t) async {
    for (final b in Brightness.values) {
      await t.pumpWidget(host(note(), brightness: b));
      final colors = b == Brightness.light ? SheenColors.light() : SheenColors.dark();
      expect(find.byType(Text), findsOneWidget, reason: '$b');
      final style = t.widget<Text>(find.text(_line)).style!;
      expect(style.fontSize, 13, reason: '$b');
      expect(style.fontWeight, FontWeight.w400, reason: '$b');
      expect(style.height, 1.3, reason: '$b');
      expect(style.color, colors.text, reason: '$b');
    }
  });

  testWidgets('message alone on a muted note: surfaceMuted, radius 18, padding 14/16, the glyph 12 from the line', (
    t,
  ) async {
    await t.pumpWidget(host(note()));
    final box =
        t
                .widget<Container>(
                  find.descendant(of: find.byType(SheenActionBanner), matching: find.byType(Container)).first,
                )
                .decoration!
            as BoxDecoration;
    expect(box.color, SheenColors.light().surfaceMuted);
    expect(box.boxShadow, isNull);
    expect(box.borderRadius, const BorderRadius.all(Radius.circular(18)));
    final c = card(t);
    final glyph = t.getRect(find.byType(SheenIcon));
    final line = t.getRect(find.text(_line));
    expect(glyph.size, const Size(18, 18));
    expect(glyph.topLeft - c.topLeft, const Offset(SheenSpace.l, SheenSpace.ml));
    expect(line.left - glyph.right, SheenSpace.m);
    // the flat glyph and the line share their top edge, as `.sheen-alert` lines them up (flex-start)
    expect(line.top, glyph.top);
    // one line: the glyph is the taller of the two, so the note is 14 + 18 + 14 high
    expect(c.height, SheenSpace.ml + 18 + SheenSpace.ml);
  });

  testWidgets('message alone mirrors in Arabic: the glyph at the right, the line to its left', (t) async {
    await t.pumpWidget(host(note(message: 'الأوقات محلية.'), direction: TextDirection.rtl));
    final c = card(t);
    final glyph = t.getRect(find.byType(SheenIcon));
    final line = t.getRect(find.text('الأوقات محلية.'));
    expect(c.right - glyph.right, SheenSpace.l);
    expect(glyph.left - line.right, SheenSpace.m);
  });

  testWidgets('a long message wraps and the note grows with it', (t) async {
    const long =
        'Times are in your local time. A change of the clocks moves them by an hour, '
        'and the list shows the new times.';
    await t.pumpWidget(host(note(message: long, width: 280)));
    final line = t.getRect(find.text(long));
    expect(line.height, greaterThan(13 * 1.3 * 2 - .5));
    expect(card(t).bottom - line.bottom, closeTo(SheenSpace.ml, .01));
  });

  testWidgets('message alone keeps working in every fill and glyph look', (t) async {
    for (final fill in SheenBannerFill.values) {
      for (final style in SheenBannerIcon.values) {
        await t.pumpWidget(host(note(fill: fill, iconStyle: style)));
        expect(t.takeException(), isNull, reason: '$fill $style');
        expect(find.byType(Text), findsOneWidget, reason: '$fill $style');
        final text = t.widget<Text>(find.text(_line)).style!;
        // the note's own message size: 13 on a card or a muted note, 12.5 on a tinted note
        expect(text.fontSize, fill == SheenBannerFill.tinted ? 12.5 : 13, reason: '$fill $style');
        expect(text.fontWeight, FontWeight.w400, reason: '$fill $style');
        expect(text.color, SheenColors.light().text, reason: '$fill $style');
        final row = t.getRect(find.descendant(of: find.byType(SheenActionBanner), matching: find.byType(Row)).first);
        final glyph = t.getRect(
          find.descendant(of: find.byType(SheenActionBanner), matching: find.byType(SheenIcon)).first,
        );
        if (style == SheenBannerIcon.circle) {
          // the circle centres on the line
          expect(t.getCenter(find.text(_line)).dy, closeTo(row.center.dy, .5), reason: '$fill $style');
        } else {
          expect(t.getRect(find.text(_line)).top, glyph.top, reason: '$fill $style');
        }
      }
    }
  });

  testWidgets('message alone with align center centres the glyph on the line', (t) async {
    await t.pumpWidget(host(note(align: SheenBannerAlign.center)));
    expect(t.getCenter(find.byType(SheenIcon)).dy, closeTo(t.getCenter(find.text(_line)).dy, .01));
  });

  testWidgets('message alone with an action link: the link sits at the end, the line keeps its look', (t) async {
    await t.pumpWidget(host(note(actionLabel: 'Change')));
    expect(find.byType(SheenTextLink), findsOneWidget);
    expect(t.getRect(find.text('Change')).left, greaterThan(t.getRect(find.text(_line)).right));
    expect(t.widget<Text>(find.text(_line)).style!.fontSize, 13);
  });

  testWidgets('a screen reader hears the line', (t) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(host(note()));
    expect(find.bySemanticsLabel(_line), findsOneWidget);
    handle.dispose();
  });

  testWidgets('a banner needs a title or a message', (t) async {
    SheenActionBanner bare(String? message) => SheenActionBanner(icon: SheenIcons.info, message: message);
    expect(() => bare(null), throwsAssertionError);
    expect(bare(_line).title, isNull);
  });

  testWidgets('with a title the message stays the secondary footnote under it', (t) async {
    await t.pumpWidget(
      host(
        const SizedBox(
          width: 360,
          child: SheenActionBanner(icon: SheenIcons.info, title: 'Notes', message: _line),
        ),
      ),
    );
    expect(t.widget<Text>(find.text('Notes')).style!.fontSize, 15);
    expect(t.widget<Text>(find.text(_line)).style!.color, SheenColors.light().textSecondary);
  });
}
