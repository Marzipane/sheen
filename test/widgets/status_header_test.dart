import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _title = 'Request sent';
const _message = 'We reply within a day.';

Widget header({
  SheenStatusHero hero = SheenStatusHero.tile,
  SheenTone tone = SheenTone.info,
  String? message = _message,
  double width = 360,
}) => SizedBox(
  width: width,
  child: SheenStatusHeader(icon: SheenIcons.check, title: _title, message: message, tone: tone, hero: hero),
);

final _glyph = find.byWidgetPredicate((w) => w is SheenIcon && w.name == SheenIcons.check);

/// The box that holds the glyph: the nearest Container above it.
Rect glyphBox(WidgetTester t) => t.getRect(find.ancestor(of: _glyph, matching: find.byType(Container)).first);

BoxDecoration glyphDecoration(WidgetTester t) =>
    t.widget<Container>(find.ancestor(of: _glyph, matching: find.byType(Container)).first).decoration! as BoxDecoration;

void main() {
  testWidgets('by default a 96 tile with 30-point corners, the accent at 12 %, a 44 glyph in the accent text colour', (
    t,
  ) async {
    for (final b in Brightness.values) {
      await t.pumpWidget(host(header(), brightness: b));
      final colors = b == Brightness.light ? SheenColors.light() : SheenColors.dark();
      expect(glyphBox(t).size, const Size(96, 96), reason: '$b');
      final box = glyphDecoration(t);
      expect(box.borderRadius, const BorderRadius.all(Radius.circular(30)), reason: '$b');
      expect(box.color, colors.accent.withValues(alpha: .12), reason: '$b');
      final glyph = t.widget<SheenIcon>(_glyph);
      expect((glyph.size, glyph.color), (44, colors.accentText), reason: '$b');
    }
  });

  testWidgets('a centred column: 24 above, 8 at the sides and below, 12 between the tile, the title and the message', (
    t,
  ) async {
    await t.pumpWidget(host(header()));
    final whole = t.getRect(find.byType(SheenStatusHeader));
    final tile = glyphBox(t);
    final title = t.getRect(find.text(_title));
    final message = t.getRect(find.text(_message));
    expect(tile.top - whole.top, SheenSpace.xxl);
    expect(title.top - tile.bottom, SheenSpace.m);
    expect(message.top - title.bottom, SheenSpace.m);
    expect(whole.bottom - message.bottom, SheenSpace.s);
    for (final r in [tile, title, message]) {
      expect(r.center.dx, moreOrLessEquals(whole.center.dx), reason: '$r');
    }
  });

  testWidgets('the sides keep 8: a long title wraps inside them', (t) async {
    const long = 'Your request is with the team now';
    await t.pumpWidget(
      host(
        const SizedBox(
          width: 300,
          child: SheenStatusHeader(icon: SheenIcons.check, title: long),
        ),
      ),
    );
    final whole = t.getRect(find.byType(SheenStatusHeader));
    final title = t.getRect(find.text(long));
    expect(title.left - whole.left, greaterThanOrEqualTo(SheenSpace.s));
    expect(whole.right - title.right, greaterThanOrEqualTo(SheenSpace.s));
    expect(title.height, greaterThan(22 * 1.2 * 2 - .5));
  });

  testWidgets(
    'the title is the 22/700 title in the text colour, a header; the message 15/1.3 in the secondary colour',
    (t) async {
      final handle = t.ensureSemantics();
      await t.pumpWidget(host(header()));
      final c = SheenColors.light();
      final title = t.widget<Text>(find.text(_title));
      expect((title.style!.fontSize, title.style!.fontWeight, title.style!.color), (22, FontWeight.w700, c.text));
      expect(title.textAlign, TextAlign.center);
      expect(t.getSemantics(find.text(_title)).flagsCollection.isHeader, isTrue);
      final message = t.widget<Text>(find.text(_message));
      expect(
        (message.style!.fontSize, message.style!.height, message.style!.fontWeight, message.style!.color),
        (15, 1.3, FontWeight.w400, c.textSecondary),
      );
      expect(message.textAlign, TextAlign.center);
      handle.dispose();
    },
  );

  testWidgets('the message sets at most 30 widths of the figure zero, and the cap grows with the text size', (t) async {
    const long =
        'We reply within a day. You can close this page; the answer also comes by email and shows in your '
        'messages, with the next steps for your request.';
    for (final scale in [1.0, 1.5]) {
      await t.pumpWidget(host(header(message: long, width: 900), textScale: scale));
      // the test font sets every glyph as a square of its size, so a zero of the 15-point message is 15 wide
      expect(t.getRect(find.text(long)).width, moreOrLessEquals(30 * 15 * scale), reason: '$scale');
    }
  });

  testWidgets('on a narrow page the message takes the width it has', (t) async {
    const long = 'We reply within a day. The answer also comes by email.';
    await t.pumpWidget(host(header(message: long, width: 300)));
    expect(t.getRect(find.text(long)).width, 300 - 2 * SheenSpace.s);
  });

  testWidgets('another tone tints the tile and the glyph', (t) async {
    await t.pumpWidget(host(header(tone: SheenTone.warning)));
    expect(glyphDecoration(t).color, SheenColors.light().warning.withValues(alpha: .12));
    expect(t.widget<SheenIcon>(_glyph).color, SheenColors.light().warning);
  });

  testWidgets('hero circle: a 72 circle with a 32 glyph, 20 to the title and 10 to the message', (t) async {
    await t.pumpWidget(host(header(hero: SheenStatusHero.circle)));
    expect(glyphBox(t).size, const Size(72, 72));
    expect(glyphDecoration(t).shape, BoxShape.circle);
    expect(t.widget<SheenIcon>(_glyph).size, 32);
    final title = t.getRect(find.text(_title));
    expect(title.top - glyphBox(t).bottom, 20);
    expect(t.getRect(find.text(_message)).top - title.bottom, 10);
  });

  testWidgets('without a message the title ends the block, 8 above its end', (t) async {
    await t.pumpWidget(host(header(message: null)));
    expect(find.byType(Text), findsOneWidget);
    expect(t.getRect(find.byType(SheenStatusHeader)).bottom - t.getRect(find.text(_title)).bottom, SheenSpace.s);
  });

  testWidgets('in Arabic the block stays centred', (t) async {
    await t.pumpWidget(
      host(
        const SizedBox(
          width: 360,
          child: SheenStatusHeader(icon: SheenIcons.check, title: 'تم الإرسال', message: 'نرد خلال يوم.'),
        ),
        direction: TextDirection.rtl,
      ),
    );
    final whole = t.getRect(find.byType(SheenStatusHeader));
    expect(glyphBox(t).center.dx, moreOrLessEquals(whole.center.dx));
    expect(t.getRect(find.text('تم الإرسال')).center.dx, moreOrLessEquals(whole.center.dx));
    expect(t.getRect(find.text('نرد خلال يوم.')).center.dx, moreOrLessEquals(whole.center.dx));
  });

  testWidgets('in a SheenPage it sits in the page flow, centred between the page insets', (t) async {
    t.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      host(
        const SheenPage(
          children: [
            SheenStatusHeader(icon: SheenIcons.check, title: _title, message: _message),
            Text('below'),
          ],
        ),
      ),
    );
    expect(t.takeException(), isNull);
    expect(glyphBox(t).center.dx, moreOrLessEquals(390 / 2));
    expect(
      t.getRect(find.text('below')).top,
      greaterThanOrEqualTo(t.getRect(find.text(_message)).bottom + SheenSpace.s),
    );
  });

  testWidgets('at 200 % text it grows without overflowing', (t) async {
    await t.pumpWidget(host(header(width: 320), textScale: 2));
    expect(t.takeException(), isNull);
  });
}
