import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// A 390 × 600 sheet body, as a sheet route gives it.
Future<void> _body(
  WidgetTester t, {
  SheenSheetClose close = SheenSheetClose.button,
  SheenSheetTitleAlign titleAlign = SheenSheetTitleAlign.center,
  SheenSheetTitleSize? titleSize,
  TextDirection direction = TextDirection.ltr,
  Brightness brightness = Brightness.light,
  VoidCallback? onCancel,
  String? subtitle,
}) async {
  t.view
    ..physicalSize = const Size(390, 600)
    ..devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    host(
      SizedBox(
        width: 390,
        height: 600,
        child: titleSize == null
            ? SheenSheetBody(
                title: 'Filters',
                subtitle: subtitle,
                close: close,
                titleAlign: titleAlign,
                onCancel: onCancel ?? () {},
                child: const SizedBox.expand(),
              )
            : SheenSheetBody(
                title: 'Filters',
                subtitle: subtitle,
                close: close,
                titleAlign: titleAlign,
                titleSize: titleSize,
                onCancel: onCancel ?? () {},
                child: const SizedBox.expand(),
              ),
      ),
      direction: direction,
      brightness: brightness,
    ),
  );
}

final _circle = find.byKey(const ValueKey('sheen-sheet-close-end'));

SheenColors _colors(Brightness b) => b == Brightness.light ? SheenColors.light() : SheenColors.dark();

void main() {
  group('SheenSheetBody.titleSize', () {
    testWidgets('regular, the default, keeps the headline title and the caption line', (t) async {
      await _body(t, subtitle: '3 applied');
      final body = t.widget<SheenSheetBody>(find.byType(SheenSheetBody));
      expect(body.titleSize, SheenSheetTitleSize.regular);
      expect(t.widget<Text>(find.text('Filters')).style!.fontSize, 17);
      expect(t.widget<Text>(find.text('3 applied')).style!.fontSize, 12);
      expect(t.getRect(find.text('Filters')).center.dx, moreOrLessEquals(195, epsilon: .5));
    });

    for (final b in Brightness.values) {
      testWidgets('large sets the title 22 bold and its line 15 in the secondary text colour ($b)', (t) async {
        await _body(t, titleSize: SheenSheetTitleSize.large, subtitle: '3 applied', brightness: b);
        final c = _colors(b);
        final title = t.widget<Text>(find.text('Filters')).style!;
        expect(title.fontSize, 22);
        expect(title.fontWeight, SheenWeight.bold);
        expect(title.color, c.text);
        final line = t.widget<Text>(find.text('3 applied')).style!;
        expect(line.fontSize, 15);
        expect(line.color, c.textSecondary);
      });
    }

    testWidgets('a large title and its line sit at the start, 16 from the edge without a close button', (t) async {
      await _body(t, titleSize: SheenSheetTitleSize.large, close: SheenSheetClose.none, subtitle: '3 applied');
      expect(t.getRect(find.text('Filters')).left, 16);
      expect(t.getRect(find.text('3 applied')).left, 16);
      expect(t.widget<Text>(find.text('Filters')).textAlign, TextAlign.start);
      expect(t.getRect(find.text('3 applied')).top, t.getRect(find.text('Filters')).bottom);
      await _body(
        t,
        titleSize: SheenSheetTitleSize.large,
        close: SheenSheetClose.none,
        subtitle: '3 applied',
        direction: TextDirection.rtl,
      );
      expect(t.getRect(find.text('Filters')).right, 390 - 16);
      expect(t.getRect(find.text('3 applied')).right, 390 - 16);
    });

    testWidgets('a large title follows a close button at the start', (t) async {
      await _body(t, titleSize: SheenSheetTitleSize.large);
      final close = t.getRect(find.byType(SheenIconButton));
      expect(t.getRect(find.text('Filters')).left, close.right + SheenSpace.s);
    });
  });

  group('SheenSheetClose.end', () {
    for (final b in Brightness.values) {
      testWidgets('a 34-point circle in the track colour with the close glyph in the text colour ($b)', (t) async {
        await _body(t, close: SheenSheetClose.end, brightness: b);
        final c = _colors(b);
        expect(t.getSize(_circle), const Size(34, 34));
        final decoration = t.widget<Container>(_circle).decoration! as BoxDecoration;
        expect(decoration.color, c.track);
        expect(decoration.shape, BoxShape.circle);
        final glyph = t.widget<SheenIcon>(find.descendant(of: _circle, matching: find.byType(SheenIcon)));
        expect(glyph.name, SheenIcons.close);
        expect(glyph.size, 18);
        expect(glyph.color, c.text);
        // no close button at the start
        expect(find.byType(SheenIconButton), findsNothing);
      });
    }

    testWidgets('at the header\'s end, 16 from the sheet\'s edge, with a 44-point tap area around it', (t) async {
      var closed = 0;
      await _body(t, close: SheenSheetClose.end, titleSize: SheenSheetTitleSize.large, onCancel: () => closed++);
      final circle = t.getRect(_circle);
      expect(circle.right, 390 - 16);
      final tap = t.getRect(find.ancestor(of: _circle, matching: find.byType(SheenPressable)));
      expect(tap.size, const Size(44, 44));
      expect(tap.center, circle.center);
      // the large title at the start, level with the circle
      expect(t.getRect(find.text('Filters')).left, 16);
      expect(t.getRect(find.text('Filters')).center.dy, moreOrLessEquals(circle.center.dy, epsilon: .5));
      // a tap at the tap area's corner, outside the circle, still closes
      await t.tapAt(tap.topRight + const Offset(-1, 1));
      expect(closed, 1);
    });

    testWidgets('right to left the circle sits at the left', (t) async {
      await _body(t, close: SheenSheetClose.end, titleSize: SheenSheetTitleSize.large, direction: TextDirection.rtl);
      expect(t.getRect(_circle).left, 16);
      expect(t.getRect(find.text('Filters')).right, 390 - 16);
    });

    testWidgets('a centred title stays centred between the circle and the start', (t) async {
      await _body(t, close: SheenSheetClose.end);
      expect(t.getRect(find.text('Filters')).center.dx, moreOrLessEquals(195, epsilon: .5));
    });

    testWidgets('a screen reader hears it as a button that closes the sheet', (t) async {
      final h = t.ensureSemantics();
      var closed = 0;
      await _body(t, close: SheenSheetClose.end, onCancel: () => closed++);
      final node = t.getSemantics(_circle);
      expect(node, isSemantics(label: 'Cancel', isButton: true, hasTapAction: true));
      node.owner!.performAction(node.id, SemanticsAction.tap);
      expect(closed, 1);
      h.dispose();
    });

    test('it takes the place of Done, so it asks for none', () {
      expect(
        () => SheenSheetBody(
          title: 'Filters',
          close: SheenSheetClose.end,
          doneLabel: 'Done',
          onCancel: () {},
          child: const SizedBox(),
        ),
        throwsAssertionError,
      );
      expect(
        () => SheenSheetBody(
          title: 'Filters',
          close: SheenSheetClose.end,
          trailing: const SizedBox(),
          onCancel: () {},
          child: const SizedBox(),
        ),
        throwsAssertionError,
      );
    });

    testWidgets('showSheenSheet passes titleSize and the close at the end to its body', (t) async {
      await t.pumpWidget(
        host(
          Builder(
            builder: (c) => GestureDetector(
              onTap: () => showSheenSheet<void>(
                context: c,
                title: 'Filters',
                close: SheenSheetClose.end,
                titleSize: SheenSheetTitleSize.large,
                builder: (_, scroll) => ListView(controller: scroll),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await t.tap(find.text('open'));
      await t.pumpAndSettle();
      final sheet = t.widget<SheenSheetBody>(find.byType(SheenSheetBody));
      expect(sheet.close, SheenSheetClose.end);
      expect(sheet.titleSize, SheenSheetTitleSize.large);
      expect(_circle, findsOneWidget);
    });
  });
}
