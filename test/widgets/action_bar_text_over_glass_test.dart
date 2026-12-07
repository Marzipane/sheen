import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

// The test font sets every glyph as a square of its size, so the middle of a glyph's square is the text colour alone,
// unless something is painted over it.

const _shot = ValueKey('shot');

// in a 360 bar this label's button moves under the figure, which then sits under the glass's highlight
const _wraps = 'Continue to the payment page';

/// The colour of the middle of the first glyph [of] finds, in a light theme.
Future<Color> _glyphColour(WidgetTester t, Finder of) async {
  final shot = find.byKey(_shot);
  final box = t.getRect(of).shift(-t.getTopLeft(shot));
  final glyph = Offset(box.left + box.height / 4, box.center.dy);
  final capture = t.renderObject<RenderRepaintBoundary>(shot).toImage();
  final pixel = (await t.runAsync(() async {
    final image = await capture;
    final data = await image.toByteData();
    final at = data!.getUint32((glyph.dy.floor() * image.width + glyph.dx.floor()) * 4);
    image.dispose();
    return at;
  }))!;
  return Color((pixel & 0xFF) << 24 | pixel >> 8);
}

Matcher _near(Color c) => isA<Color>().having(
  (x) => [x.r - c.r, x.g - c.g, x.b - c.b].every((d) => d.abs() <= 2 / 255),
  'within 2 of ${c.toARGB32().toRadixString(16)}',
  isTrue,
);

Widget _bar({String label = 'Book', String? value = '1,240.50', Widget? leading, SheenLabelLines? lines}) => host(
  RepaintBoundary(
    key: _shot,
    child: SizedBox(
      width: 360,
      child: SheenActionBar(
        value: value,
        caption: value == null ? null : 'Total, 3 items',
        leading: leading,
        actionLabel: label,
        onAction: () {},
        labelLines: lines ?? SheenLabelLines.one,
      ),
    ),
  ),
);

void main() {
  final colors = SheenColors.light();

  group('SheenActionBar draws its content over the glass highlight', () {
    testWidgets('a two-line bar whose button moved under the figure: the figure and caption keep their colours', (
      t,
    ) async {
      await t.pumpWidget(_bar(label: _wraps, lines: SheenLabelLines.two));
      await t.pumpAndSettle();
      expect(
        t.getRect(find.byType(SheenPrimaryButton)).top,
        greaterThan(t.getRect(find.text('Total, 3 items')).bottom),
        reason: 'the button sits under the figure',
      );
      expect(await _glyphColour(t, find.byType(SheenRollingDigits)), _near(colors.text));
      expect(await _glyphColour(t, find.text('Total, 3 items')), _near(colors.textSecondary));
    });

    for (final lines in SheenLabelLines.values) {
      testWidgets('a bar on one line ($lines): the figure keeps the text colour', (t) async {
        await t.pumpWidget(_bar(lines: lines));
        await t.pumpAndSettle();
        expect(await _glyphColour(t, find.byType(SheenRollingDigits)), _near(colors.text));
      });
    }

    testWidgets('a leading widget keeps its colour', (t) async {
      await t.pumpWidget(
        _bar(
          value: null,
          label: _wraps,
          lines: SheenLabelLines.two,
          leading: Text('Arrives soon', style: TextStyle(color: colors.text)),
        ),
      );
      await t.pumpAndSettle();
      expect(await _glyphColour(t, find.text('Arrives soon')), _near(colors.text));
    });

    testWidgets('the bar keeps its glass, and its content takes taps', (t) async {
      var taps = 0;
      await t.pumpWidget(
        host(
          SizedBox(
            width: 360,
            child: SheenActionBar(
              value: '1,240.50',
              actionLabel: _wraps,
              labelLines: SheenLabelLines.two,
              onAction: () => taps++,
            ),
          ),
        ),
      );
      final bar = t.getRect(find.byType(SheenActionBar));
      final glass = find.descendant(
        of: find.byType(SheenActionBar),
        matching: find.byWidgetPredicate((w) => w is SheenGlass && w.variant == SheenGlassVariant.regular),
      );
      expect(glass, findsOneWidget);
      expect(t.getRect(glass), bar, reason: 'the glass takes the whole bar');
      await t.tap(find.text(_wraps));
      expect(taps, 1);
    });
  });
}
