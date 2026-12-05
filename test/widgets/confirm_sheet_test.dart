import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// Opens the confirm sheet on a 390 × 844 phone with a 34-point bottom inset; the answer lands in [answers].
Future<void> open(
  WidgetTester t,
  List<bool?> answers, {
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
  String? message = 'The client is asked to rate the visit.',
  double bottom = 34,
}) async {
  t.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1
    ..padding = FakeViewPadding(bottom: bottom);
  addTearDown(t.view.reset);
  await t.pumpWidget(
    host(
      Builder(
        builder: (c) => GestureDetector(
          onTap: () async => answers.add(
            await showSheenConfirmSheet(
              context: c,
              title: 'Finish this job?',
              message: message,
              primaryLabel: 'Finish job',
              secondaryLabel: 'Not now',
            ),
          ),
          child: const Text('open'),
        ),
      ),
      brightness: brightness,
      direction: direction,
    ),
  );
  await t.tap(find.text('open'));
  await t.pumpAndSettle();
}

void main() {
  testWidgets('the primary action answers true, the secondary false, a tap on the dim null', (t) async {
    final answers = <bool?>[];
    await open(t, answers);
    await t.tap(find.text('Finish job'));
    await t.pumpAndSettle();
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    await t.tap(find.text('Not now'));
    await t.pumpAndSettle();
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    await t.tapAt(const Offset(195, 100));
    await t.pumpAndSettle();
    expect(answers, [true, false, null]);
    expect(find.byType(SheenConfirmSheetBody), findsNothing);
  });

  testWidgets('it sits at the bottom, the grabber, title and message centred, the buttons spanning it', (t) async {
    await open(t, []);
    final sheet = t.getRect(find.byType(SheenConfirmSheetBody));
    expect(sheet.bottom, 844);
    expect(sheet.width, 390);
    final title = t.getRect(find.text('Finish this job?'));
    final message = t.getRect(find.text('The client is asked to rate the visit.'));
    final primary = t.getRect(find.byType(SheenPrimaryButton));
    final secondary = t.getRect(find.byType(SheenSecondaryButton));
    expect(title.center.dx, moreOrLessEquals(195, epsilon: .5));
    expect(message.center.dx, moreOrLessEquals(195, epsilon: .5));
    expect(title.top - sheet.top, 14 + 5 + 4 + 10);
    expect(message.top - title.bottom, 10);
    expect(primary.top - message.bottom, 18);
    expect(primary.left, 20);
    expect(primary.right, 390 - 20);
    expect(primary.height, SheenControlSize.button);
    expect(secondary.top - primary.bottom, SheenSpace.s);
    expect(secondary.width, primary.width);
    expect(sheet.bottom - secondary.bottom, 34);
    expect(t.widget<Text>(find.text('Finish this job?')).style!.fontSize, 22);
  });

  testWidgets('without a message the buttons sit 10 under the title; with no bottom inset 20 under them', (t) async {
    await open(t, [], message: null, bottom: 0);
    final title = t.getRect(find.text('Finish this job?'));
    final primary = t.getRect(find.byType(SheenPrimaryButton));
    expect(primary.top - title.bottom, 10);
    expect(844 - t.getRect(find.byType(SheenSecondaryButton)).bottom, 20);
  });

  testWidgets('it draws on the sheet colour with 38-point top corners, in light and dark', (t) async {
    for (final b in Brightness.values) {
      await open(t, [], brightness: b);
      final c = b == Brightness.light ? SheenColors.light() : SheenColors.dark();
      final box = t.widget<DecoratedBox>(
        find.descendant(of: find.byType(SheenConfirmSheetBody), matching: find.byType(DecoratedBox)).first,
      );
      final d = box.decoration as BoxDecoration;
      expect(d.color, c.sheet, reason: '$b');
      expect(d.borderRadius, const BorderRadius.vertical(top: Radius.circular(SheenRadius.sheet)));
      await t.tap(find.text('Not now'));
      await t.pumpAndSettle();
    }
  });

  testWidgets('it keeps to a readable width on a wide window', (t) async {
    await open(t, []);
    t.view.physicalSize = const Size(1200, 844);
    await t.pumpAndSettle();
    expect(t.getRect(find.byType(SheenConfirmSheetBody)).width, SheenLayout.sheet);
  });
}
