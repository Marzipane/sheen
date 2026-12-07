import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// A 390 × 600 screen in right-to-left text, set above the navigator as an app's locale sets it, with a button that
/// runs [open].
Future<void> _open(WidgetTester t, void Function(BuildContext context) open) async {
  t.view
    ..physicalSize = const Size(390, 600)
    ..devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    host(
      Builder(
        builder: (c) => GestureDetector(onTap: () => open(c), child: const Text('open')),
      ),
      direction: TextDirection.rtl,
    ),
  );
  await t.tap(find.text('open'));
  await t.pumpAndSettle();
}

final _circle = find.byKey(const ValueKey('sheen-sheet-close-end'));

void main() {
  // an app without Material's localizations (a WidgetsApp, a CupertinoApp) gets English ones from the sheet; the
  // sheet still keeps the direction of the page that opened it
  group('a sheet opened in right-to-left text', () {
    testWidgets('keeps the page\'s direction', (t) async {
      await _open(
        t,
        (c) => showSheenSheet<void>(
          context: c,
          title: 'Filters',
          builder: (_, scroll) => ListView(controller: scroll),
        ),
      );
      expect(Directionality.of(t.element(find.text('Filters'))), TextDirection.rtl);
      // the round close button at the start: the right
      expect(t.getRect(find.byType(SheenIconButton)).center.dx, greaterThan(390 / 2));
    });

    testWidgets('sets a large title and its line at the right and the close circle at the left', (t) async {
      await _open(
        t,
        (c) => showSheenSheet<void>(
          context: c,
          title: 'Filters',
          subtitle: '3 items',
          titleSize: SheenSheetTitleSize.large,
          close: SheenSheetClose.end,
          builder: (_, scroll) => ListView(controller: scroll),
        ),
      );
      expect(t.getRect(find.text('Filters')).right, 390 - 16);
      expect(t.getRect(find.text('3 items')).right, 390 - 16);
      expect(t.getRect(_circle).left, 16);
    });

    testWidgets('without a title, as tall as its content, starts the content and a row of chips at the right', (
      t,
    ) async {
      await _open(
        t,
        (c) => showSheenCustomSheet<void>(
          context: c,
          fit: SheenSheetFit.content,
          builder: (_, _) => SheenSheetBody(
            onCancel: () {},
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Prices changed'),
                SheenChipRow(
                  layout: SheenChipLayout.wrap,
                  padding: EdgeInsets.zero,
                  children: [
                    SheenChip(label: 'Today', selected: true, onTap: () {}),
                    SheenChip(label: 'This week', selected: false, onTap: () {}),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      expect(t.getRect(find.text('Prices changed')).right, 390 - 16);
      final today = t.getRect(find.widgetWithText(SheenChip, 'Today'));
      final week = t.getRect(find.widgetWithText(SheenChip, 'This week'));
      expect(today.right, 390 - 16);
      expect(week.right, lessThan(today.left));
    });
  });
}
