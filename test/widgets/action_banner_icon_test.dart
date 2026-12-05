import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

Finder circles() => find.byWidgetPredicate(
  (w) => w is Container && w.decoration is BoxDecoration && (w.decoration! as BoxDecoration).shape == BoxShape.circle,
);

Widget banner(SheenBannerIcon style) => SizedBox(
  width: 360,
  child: SheenActionBanner(
    icon: SheenIcons.info,
    iconStyle: style,
    title: 'Notes',
    message: 'Keep the balcony door closed. The cat stays inside, and the plants on the left need no water today.',
  ),
);

void main() {
  testWidgets('by default the glyph sits in a soft circle of its tone, centred on the text', (t) async {
    await t.pumpWidget(host(banner(SheenBannerIcon.circle)));
    expect(circles(), findsOneWidget);
    final icon = t.getRect(find.byType(SheenIcon));
    final row = t.getRect(find.byType(Row).first);
    expect(icon.center.dy, closeTo(row.center.dy, .5));
  });

  testWidgets('flat: the glyph alone, 18 across in its tone, at the top of the text', (t) async {
    await t.pumpWidget(host(banner(SheenBannerIcon.flat)));
    expect(circles(), findsNothing);
    final glyph = t.widget<SheenIcon>(find.byType(SheenIcon));
    expect(glyph.size, 18);
    expect(glyph.color, SheenTone.info.color(SheenColors.light()));
    expect(t.getRect(find.byType(SheenIcon)).top, t.getRect(find.text('Notes')).top);
    // the text starts 12 after the glyph
    expect((t.getRect(find.text('Notes')).left - t.getRect(find.byType(SheenIcon)).right), closeTo(12, .01));
  });

  testWidgets('padding sets the space inside the card; null keeps 14 at the start and 12 above', (t) async {
    Future<Offset> glyphFromCard(Widget w) async {
      await t.pumpWidget(host(w));
      return t.getTopLeft(find.byType(SheenIcon)) - t.getTopLeft(find.byType(SheenCard));
    }

    expect(
      await glyphFromCard(
        const SizedBox(
          width: 360,
          child: SheenActionBanner(
            icon: SheenIcons.info,
            iconStyle: SheenBannerIcon.flat,
            title: 'Notes',
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ),
      const Offset(16, 14),
    );
    expect(
      await glyphFromCard(
        const SizedBox(
          width: 360,
          child: SheenActionBanner(icon: SheenIcons.info, iconStyle: SheenBannerIcon.flat, title: 'Notes'),
        ),
      ),
      const Offset(14, 12),
    );
  });

  testWidgets('flat mirrors right to left', (t) async {
    await t.pumpWidget(host(banner(SheenBannerIcon.flat), direction: TextDirection.rtl));
    expect(t.getRect(find.byType(SheenIcon)).left, greaterThan(t.getRect(find.text('Notes')).right));
  });
}
