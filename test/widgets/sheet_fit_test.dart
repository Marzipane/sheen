import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _content = ValueKey('content');

/// A 390 × 844 phone with a 34-point home indicator inset.
void phone(WidgetTester t, {Size size = const Size(390, 844), double bottom = 34}) {
  t.view
    ..physicalSize = size
    ..devicePixelRatio = 1
    ..padding = FakeViewPadding(bottom: bottom);
  addTearDown(t.view.reset);
}

Future<void> open(WidgetTester t, void Function(BuildContext c) show) async {
  await t.pumpWidget(
    host(
      Builder(
        builder: (c) => GestureDetector(onTap: () => show(c), child: const Text('open')),
      ),
    ),
  );
  await t.tap(find.text('open'));
  await t.pumpAndSettle();
}

Rect sheet(WidgetTester t) => t.getRect(find.byType(SheenSheetBody));

void main() {
  testWidgets('by default a sheet keeps its detents and opens at the large one', (t) async {
    phone(t);
    await open(
      t,
      (c) => showSheenSheet<void>(
        context: c,
        title: 'Sort by',
        builder: (_, scroll) => ListView(controller: scroll, children: const [Text('Price')]),
      ),
    );
    expect(find.byType(DraggableScrollableSheet), findsOneWidget);
    expect(sheet(t).height, moreOrLessEquals(844 * .92));
  });

  testWidgets('fit content: the sheet opens at its content\'s height, its content clear of the home indicator', (
    t,
  ) async {
    phone(t);
    await open(
      t,
      (c) => showSheenSheet<void>(
        context: c,
        title: 'Notice',
        fit: SheenSheetFit.content,
        builder: (_, _) => const SizedBox(key: _content, height: 200),
      ),
    );
    expect(find.byType(DraggableScrollableSheet), findsNothing);
    final body = sheet(t);
    final content = t.getRect(find.byKey(_content));
    expect(body.bottom, 844);
    expect(content.height, 200);
    expect(body.bottom - content.bottom, 34);
    expect(body.height, lessThan(844 * .55));
    // the content spans the sheet
    expect((content.left, content.right), (0, 390));
    // the header stays as it is
    expect(find.text('Notice'), findsOneWidget);
    expect(find.byType(SheenIconButton), findsOneWidget);
    expect(content.top, greaterThan(t.getRect(find.byType(SheenIconButton)).bottom));
  });

  testWidgets('fit content without a bottom inset keeps 24 under the content', (t) async {
    phone(t, bottom: 0);
    await open(
      t,
      (c) => showSheenSheet<void>(
        context: c,
        title: 'Notice',
        fit: SheenSheetFit.content,
        builder: (_, _) => const SizedBox(key: _content, height: 200),
      ),
    );
    expect(sheet(t).bottom - t.getRect(find.byKey(_content)).bottom, SheenSpace.xxl);
  });

  testWidgets('fit content: a taller content stops at the large detent and scrolls with the sheet\'s controller', (
    t,
  ) async {
    phone(t);
    late ScrollController controller;
    await open(
      t,
      (c) => showSheenSheet<void>(
        context: c,
        title: 'Notice',
        fit: SheenSheetFit.content,
        large: .86,
        builder: (_, scroll) {
          controller = scroll;
          return SingleChildScrollView(
            controller: scroll,
            child: const SizedBox(key: _content, height: 2000),
          );
        },
      ),
    );
    expect(sheet(t).height, moreOrLessEquals(844 * .86));
    expect(sheet(t).bottom, 844);
    // a point of the content on screen: the content runs far below it
    await t.dragFrom(const Offset(195, 600), const Offset(0, -300));
    await t.pumpAndSettle();
    expect(controller.offset, greaterThan(0));
    // the drag scrolled the content and left the sheet open
    expect(find.byType(SheenSheetBody), findsOneWidget);
  });

  testWidgets('fit content on showSheenCustomSheet, with a body without a header', (t) async {
    phone(t);
    await open(
      t,
      (c) => showSheenCustomSheet<void>(
        context: c,
        fit: SheenSheetFit.content,
        builder: (sheetContext, _) => SheenSheetBody(
          onCancel: () => Navigator.of(sheetContext).pop(),
          child: const SizedBox(key: _content, height: 120),
        ),
      ),
    );
    final body = sheet(t);
    // 12 above the grabber, the 5-point grabber, 16 to the content, the content, the 34-point inset
    expect(body.height, 12 + 5 + 16 + 120 + 34);
    expect(body.bottom, 844);
  });

  testWidgets('fit content: a drag down past half the sheet closes it; a short one springs back', (t) async {
    phone(t);
    await open(
      t,
      (c) => showSheenSheet<void>(
        context: c,
        title: 'Notice',
        fit: SheenSheetFit.content,
        builder: (_, _) => const SizedBox(key: _content, height: 200),
      ),
    );
    final before = sheet(t);
    await t.drag(find.text('Notice'), const Offset(0, 40));
    await t.pumpAndSettle();
    expect(sheet(t), before);
    await t.drag(find.text('Notice'), Offset(0, before.height * .6));
    await t.pumpAndSettle();
    expect(find.byType(SheenSheetBody), findsNothing);
  });

  testWidgets('fit content: a screen reader finds no scroll on the sheet itself, and closes it from its button', (
    t,
  ) async {
    final handle = t.ensureSemantics();
    phone(t);
    await open(
      t,
      (c) => showSheenSheet<void>(
        context: c,
        title: 'Notice',
        fit: SheenSheetFit.content,
        builder: (_, _) => const SizedBox(key: _content, height: 200),
      ),
    );
    expect(find.semantics.byAction(SemanticsAction.scrollUp), findsNothing);
    expect(find.semantics.byAction(SemanticsAction.scrollDown), findsNothing);
    // the close button: the grabber says Cancel too, without an action while the button is there
    t.semantics.tap(
      find.semantics.byPredicate((n) => n.label == 'Cancel' && n.getSemanticsData().hasAction(SemanticsAction.tap)),
    );
    await t.pumpAndSettle();
    expect(find.byType(SheenSheetBody), findsNothing);
    handle.dispose();
  });

  testWidgets('fit content: a fling down closes it', (t) async {
    phone(t);
    await open(
      t,
      (c) => showSheenSheet<void>(
        context: c,
        title: 'Notice',
        fit: SheenSheetFit.content,
        builder: (_, _) => const SizedBox(key: _content, height: 200),
      ),
    );
    await t.fling(find.text('Notice'), const Offset(0, 60), 1500);
    await t.pumpAndSettle();
    expect(find.byType(SheenSheetBody), findsNothing);
  });

  testWidgets('fit content: a tap on the dim closes it', (t) async {
    phone(t);
    await open(
      t,
      (c) => showSheenSheet<void>(
        context: c,
        title: 'Notice',
        fit: SheenSheetFit.content,
        builder: (_, _) => const SizedBox(key: _content, height: 200),
      ),
    );
    await t.tapAt(const Offset(195, 100));
    await t.pumpAndSettle();
    expect(find.byType(SheenSheetBody), findsNothing);
  });

  testWidgets('fit content: the buttons in it take their taps', (t) async {
    phone(t);
    var tapped = 0;
    await open(
      t,
      (c) => showSheenSheet<void>(
        context: c,
        title: 'Notice',
        fit: SheenSheetFit.content,
        builder: (_, _) => SheenPrimaryButton(label: 'Got it', expand: true, onPressed: () => tapped++),
      ),
    );
    await t.tap(find.text('Got it'));
    expect(tapped, 1);
  });

  testWidgets('fit content on a wide window: at most the sheet width, centred', (t) async {
    phone(t, size: const Size(1024, 768), bottom: 0);
    await open(
      t,
      (c) => showSheenSheet<void>(
        context: c,
        title: 'Notice',
        fit: SheenSheetFit.content,
        builder: (_, _) => const SizedBox(key: _content, height: 200),
      ),
    );
    final body = sheet(t);
    expect(body.width, SheenLayout.sheet);
    expect(body.center.dx, 512);
  });

  testWidgets('fit content with footer buttons: the buttons keep the inset, nothing is added under them', (t) async {
    phone(t);
    await open(
      t,
      (c) => showSheenCustomSheet<void>(
        context: c,
        fit: SheenSheetFit.content,
        builder: (sheetContext, _) => SheenSheetBody(
          title: 'Filters',
          onCancel: () => Navigator.of(sheetContext).pop(),
          footerButtons: [SheenPrimaryButton(label: 'Show 9', expand: true, onPressed: () {})],
          child: const SizedBox(key: _content, height: 120),
        ),
      ),
    );
    final button = t.getRect(find.byType(SheenPrimaryButton));
    expect(sheet(t).bottom - button.bottom, 34);
    expect(button.top - t.getRect(find.byKey(_content)).bottom, SheenSpace.m);
  });
}
