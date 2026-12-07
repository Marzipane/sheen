import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _title = 'No results';
const _message = 'Try fewer filters.';

Widget _state({SheenStateGlyph? glyph, SheenTone? tone, bool compact = false}) => SizedBox(
  width: 360,
  child: glyph == null
      ? SheenEmptyState(icon: SheenIcons.search, title: _title, message: _message, tone: tone, compact: compact)
      : SheenEmptyState(
          icon: SheenIcons.search,
          title: _title,
          message: _message,
          tone: tone,
          compact: compact,
          glyph: glyph,
        ),
);

SheenIcon _icon(WidgetTester t) => t.widget<SheenIcon>(find.byType(SheenIcon));

void main() {
  group('SheenEmptyState.glyph', () {
    testWidgets('disc by default: the glass circle', (t) async {
      await t.pumpWidget(host(_state()));
      expect(t.widget<SheenEmptyState>(find.byType(SheenEmptyState)).glyph, SheenStateGlyph.disc);
      expect(find.byType(SheenGlass), findsOneWidget);
      expect(t.getSize(find.byType(SheenGlass)), const Size.square(72));
    });

    for (final b in Brightness.values) {
      testWidgets('bare: the glyph alone at 28, in the tertiary text colour, 8 over the title ($b)', (t) async {
        await t.pumpWidget(host(_state(glyph: SheenStateGlyph.bare), brightness: b));
        final colors = b == Brightness.light ? SheenColors.light() : SheenColors.dark();
        expect(find.byType(SheenGlass), findsNothing);
        expect(find.byKey(const ValueKey('sheen-empty-disc')), findsNothing);
        expect(_icon(t).size, 28);
        expect(_icon(t).color, colors.textTertiary);
        final icon = t.getRect(find.byType(SheenIcon));
        expect(icon.size, const Size.square(28));
        expect(t.getRect(find.text(_title)).top - icon.bottom, 8);
      });
    }

    testWidgets('bare with a tone: the glyph in the tone colour, still with no circle', (t) async {
      final colors = SheenColors.light();
      for (final (tone, color) in [
        (SheenTone.danger, colors.danger),
        (SheenTone.info, colors.accentText),
        (SheenTone.warning, colors.warning),
      ]) {
        await t.pumpWidget(host(_state(glyph: SheenStateGlyph.bare, tone: tone)));
        expect(_icon(t).color, color, reason: '$tone');
        expect(find.byKey(const ValueKey('sheen-empty-disc')), findsNothing, reason: '$tone');
        expect(find.byType(SheenGlass), findsNothing, reason: '$tone');
      }
    });

    testWidgets('bare in the compact form: the same 28 glyph, 8 over the compact title', (t) async {
      await t.pumpWidget(host(_state(glyph: SheenStateGlyph.bare, compact: true)));
      expect(_icon(t).size, 28);
      expect(find.byType(SheenGlass), findsNothing);
      final title = t.getRect(find.text(_title));
      expect(title.top - t.getRect(find.byType(SheenIcon)).bottom, 8);
      expect(t.widget<Text>(find.text(_title)).style!.fontSize, 15, reason: 'the compact title stays');
      expect(t.getRect(find.text(_message)).top - title.bottom, moreOrLessEquals(6), reason: 'and its message gap');
    });

    testWidgets('bare keeps the rest of the full form', (t) async {
      await t.pumpWidget(host(_state(glyph: SheenStateGlyph.bare)));
      expect(t.widget<Text>(find.text(_title)).style!.fontSize, 22);
      expect(t.getRect(find.text(_message)).top - t.getRect(find.text(_title)).bottom, moreOrLessEquals(10));
    });

    for (final dir in TextDirection.values) {
      testWidgets('the bare glyph centres over the title ($dir)', (t) async {
        await t.pumpWidget(host(_state(glyph: SheenStateGlyph.bare), direction: dir));
        expect(
          t.getRect(find.byType(SheenIcon)).center.dx,
          moreOrLessEquals(t.getRect(find.byType(SheenEmptyState)).center.dx),
        );
      });
    }
  });
}
