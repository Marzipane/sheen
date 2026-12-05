import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// A 390 × 600 sheet body, as a sheet route gives it, on a phone with a 34-point bottom inset.
Future<void> body(
  WidgetTester t, {
  SheenSheetClose close = SheenSheetClose.button,
  SheenSheetTitleAlign titleAlign = SheenSheetTitleAlign.center,
  List<Widget> footer = const [],
  TextDirection direction = TextDirection.ltr,
  VoidCallback? onCancel,
  String? subtitle,
}) async {
  t.view
    ..physicalSize = const Size(390, 600)
    ..devicePixelRatio = 1
    ..padding = const FakeViewPadding(bottom: 34);
  addTearDown(t.view.reset);
  await t.pumpWidget(
    host(
      SizedBox(
        width: 390,
        height: 600,
        child: SheenSheetBody(
          title: 'Update available',
          subtitle: subtitle,
          close: close,
          titleAlign: titleAlign,
          onCancel: onCancel ?? () {},
          footerButtons: footer,
          child: const SizedBox.expand(key: ValueKey('content')),
        ),
      ),
      direction: direction,
    ),
  );
}

List<Widget> _buttons({VoidCallback? onApply}) => [
  SheenSecondaryButton(label: 'Clear', expand: true, onPressed: () {}),
  SheenPrimaryButton(label: 'Show 9', expand: true, height: SheenControlSize.button, onPressed: onApply ?? () {}),
];

void main() {
  group('SheenSheetBody header', () {
    testWidgets('by default a close button at the start and the title centred', (t) async {
      await body(t);
      expect(find.byType(SheenIconButton), findsOneWidget);
      expect(t.getRect(find.text('Update available')).center.dx, moreOrLessEquals(195, epsilon: .5));
    });

    testWidgets('close none leaves the close button out and keeps the title centred', (t) async {
      await body(t, close: SheenSheetClose.none);
      expect(find.byType(SheenIconButton), findsNothing);
      expect(t.getRect(find.text('Update available')).center.dx, moreOrLessEquals(195, epsilon: .5));
    });

    testWidgets('without a close button a screen reader closes the sheet from the grabber', (t) async {
      final h = t.ensureSemantics();
      var closed = 0;
      await body(t, close: SheenSheetClose.none, onCancel: () => closed++);
      final grabber = t.getSemantics(find.bySemanticsLabel('Cancel')).getSemanticsData();
      expect(grabber.hasAction(SemanticsAction.tap), isTrue);
      t.semantics.tap(find.semantics.byLabel('Cancel'));
      expect(closed, 1);
      h.dispose();
    });

    testWidgets('start alignment with no close button sets the title and its line 16 from the start edge', (t) async {
      await body(t, close: SheenSheetClose.none, titleAlign: SheenSheetTitleAlign.start, subtitle: 'Version 2.4');
      expect(t.getRect(find.text('Update available')).left, 16);
      expect(t.getRect(find.text('Version 2.4')).left, 16);
      expect(t.widget<Text>(find.text('Update available')).textAlign, TextAlign.start);
      await body(
        t,
        close: SheenSheetClose.none,
        titleAlign: SheenSheetTitleAlign.start,
        subtitle: 'Version 2.4',
        direction: TextDirection.rtl,
      );
      expect(t.getRect(find.text('Update available')).right, 390 - 16);
      expect(t.getRect(find.text('Version 2.4')).right, 390 - 16);
    });

    testWidgets('start alignment with the close button sets the title after it', (t) async {
      await body(t, titleAlign: SheenSheetTitleAlign.start);
      final close = t.getRect(find.byType(SheenIconButton));
      expect(t.getRect(find.text('Update available')).left, close.right + SheenSpace.s);
    });

    testWidgets('showSheenSheet passes both options to its body', (t) async {
      await t.pumpWidget(
        host(
          Builder(
            builder: (c) => GestureDetector(
              onTap: () => showSheenSheet<void>(
                context: c,
                title: 'Update available',
                close: SheenSheetClose.none,
                titleAlign: SheenSheetTitleAlign.start,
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
      expect(sheet.close, SheenSheetClose.none);
      expect(sheet.titleAlign, SheenSheetTitleAlign.start);
      expect(find.byType(SheenIconButton), findsNothing);
    });
  });

  group('SheenSheetBody.footerButtons', () {
    testWidgets('none by default: the content runs to the bottom', (t) async {
      await body(t);
      expect(t.getRect(find.byKey(const ValueKey('content'))).bottom, 600);
    });

    testWidgets('two buttons of the same width, 10 apart, 12 under the content, 16 from the sides', (t) async {
      await body(t, footer: _buttons());
      final clear = t.getRect(find.byType(SheenSecondaryButton));
      final show = t.getRect(find.byType(SheenPrimaryButton));
      final content = t.getRect(find.byKey(const ValueKey('content')));
      expect(clear.width, show.width);
      expect(show.left - clear.right, 10);
      expect(clear.left, 16);
      expect(show.right, 390 - 16);
      expect(clear.top - content.bottom, 12);
      // clear of the 34-point home indicator inset
      expect(600 - clear.bottom, 34);
    });

    testWidgets('without a bottom inset the buttons keep 24 under them', (t) async {
      await body(t, footer: _buttons());
      t.view.padding = FakeViewPadding.zero;
      await t.pump();
      expect(600 - t.getRect(find.byType(SheenSecondaryButton)).bottom, 24);
    });

    testWidgets('the first button sits at the start: on the right in right-to-left text', (t) async {
      await body(t, footer: _buttons(), direction: TextDirection.rtl);
      expect(t.getRect(find.byType(SheenSecondaryButton)).right, 390 - 16);
    });

    testWidgets('their taps reach them', (t) async {
      var applied = 0;
      await body(t, footer: _buttons(onApply: () => applied++));
      await t.tap(find.text('Show 9'));
      expect(applied, 1);
    });
  });

  group('SheenButtonRow.widths', () {
    Widget row(SheenButtonWidths widths, {double width = 600, String second = 'Show 9 results', double? spacing}) =>
        SizedBox(
          width: width,
          child: SheenButtonRow(
            widths: widths,
            spacing: spacing ?? SheenSpace.s,
            children: [
              SheenSecondaryButton(label: 'Clear all', expand: true, onPressed: () {}),
              SheenSecondaryButton(label: second, expand: true, onPressed: () {}),
            ],
          ),
        );

    testWidgets('label, the default, shares the row by the labels', (t) async {
      await t.pumpWidget(host(row(SheenButtonWidths.label)));
      final a = t.getRect(find.text('Clear all').first), b = t.getRect(find.text('Show 9 results'));
      final first = t.getRect(find.byType(SheenSecondaryButton).first);
      final second = t.getRect(find.byType(SheenSecondaryButton).last);
      expect(second.width - first.width, moreOrLessEquals(b.width - a.width, epsilon: .01));
    });

    testWidgets('equal gives each the same width, spacing apart', (t) async {
      await t.pumpWidget(host(row(SheenButtonWidths.equal, spacing: 10)));
      final first = t.getRect(find.byType(SheenSecondaryButton).first);
      final second = t.getRect(find.byType(SheenSecondaryButton).last);
      expect(first.width, (600 - 10) / 2);
      expect(second.width, first.width);
      expect(second.left - first.right, 10);
      expect(second.top, first.top);
    });

    testWidgets('equal puts each on a line of its own when a label does not fit its share', (t) async {
      await t.pumpWidget(host(row(SheenButtonWidths.equal, width: 300, second: 'Show all 1,284 results near you')));
      final first = t.getRect(find.byType(SheenSecondaryButton).first);
      final second = t.getRect(find.byType(SheenSecondaryButton).last);
      expect(first.width, 300);
      expect(second.width, 300);
      expect(second.top - first.bottom, SheenSpace.s);
    });
  });
}
