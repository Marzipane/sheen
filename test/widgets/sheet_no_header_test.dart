import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';
import 'package:sheen/src/widgets/grabber.dart';

import '../helpers.dart';

const _content = ValueKey('content');

/// A 390 × 600 sheet body without a title, as a sheet route gives it, on a phone with a [bottom] inset.
Future<void> body(
  WidgetTester t, {
  double bottom = 34,
  TextDirection direction = TextDirection.ltr,
  Brightness brightness = Brightness.light,
  VoidCallback? onCancel,
  List<Widget> footer = const [],
}) async {
  t.view
    ..physicalSize = const Size(390, 600)
    ..devicePixelRatio = 1
    ..padding = FakeViewPadding(bottom: bottom);
  addTearDown(t.view.reset);
  await t.pumpWidget(
    host(
      SizedBox(
        width: 390,
        height: 600,
        child: SheenSheetBody(
          onCancel: onCancel ?? () {},
          footerButtons: footer,
          child: const SizedBox.expand(key: _content),
        ),
      ),
      direction: direction,
      brightness: brightness,
    ),
  );
}

BoxDecoration grabberDecoration(WidgetTester t) =>
    t.widget<Container>(find.descendant(of: find.byType(SheenGrabber), matching: find.byType(Container))).decoration!
        as BoxDecoration;

void main() {
  testWidgets('without a title: no header row, the grabber 12 from the top, the content 16 under it', (t) async {
    await body(t);
    expect(find.byType(SheenIconButton), findsNothing);
    expect(find.byType(Text), findsNothing);
    final grabber = t.getRect(find.byType(SheenGrabber));
    expect(grabber.size, const Size(36, 5));
    expect(grabber.top, 12);
    expect(grabber.center.dx, 195);
    final content = t.getRect(find.byKey(_content));
    expect(content.top - grabber.bottom, 4 + SheenSpace.m);
  });

  testWidgets('without a title the content keeps 16 at the sides and the bottom inset under it', (t) async {
    for (final dir in TextDirection.values) {
      await body(t, direction: dir);
      final content = t.getRect(find.byKey(_content));
      expect((content.left, content.right), (SheenSpace.l, 390 - SheenSpace.l), reason: '$dir');
      expect(600 - content.bottom, 34, reason: '$dir');
    }
    await body(t, bottom: 0);
    expect(600 - t.getRect(find.byKey(_content)).bottom, SheenSpace.xxl);
  });

  testWidgets('without a title the grabber takes the track colour, 36 × 5 with 3-point corners', (t) async {
    for (final b in Brightness.values) {
      await body(t, brightness: b);
      final colors = b == Brightness.light ? SheenColors.light() : SheenColors.dark();
      final box = grabberDecoration(t);
      expect(box.color, colors.track, reason: '$b');
      expect(box.borderRadius, BorderRadius.circular(3), reason: '$b');
    }
  });

  testWidgets('without a title the sheet keeps its surface: the sheet colour and 38-point top corners', (t) async {
    await body(t);
    final surface =
        t
                .widget<DecoratedBox>(
                  find.descendant(of: find.byType(SheenSheetBody), matching: find.byType(DecoratedBox)).first,
                )
                .decoration
            as ShapeDecoration;
    expect(surface.color, SheenColors.light().sheet);
    expect(
      surface.shape,
      const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(SheenRadius.sheet))),
    );
  });

  testWidgets('without a title a screen reader closes the sheet from the grabber', (t) async {
    final h = t.ensureSemantics();
    var closed = 0;
    await body(t, onCancel: () => closed++);
    final grabber = t.getSemantics(find.bySemanticsLabel('Cancel')).getSemanticsData();
    expect(grabber.hasAction(SemanticsAction.tap), isTrue);
    t.semantics.tap(find.semantics.byLabel('Cancel'));
    expect(closed, 1);
    h.dispose();
  });

  testWidgets('without a title the footer buttons still sit 12 under the content, clear of the inset', (t) async {
    await body(
      t,
      footer: [SheenPrimaryButton(label: 'Got it', expand: true, onPressed: () {})],
    );
    final button = t.getRect(find.byType(SheenPrimaryButton));
    expect(button.top - t.getRect(find.byKey(_content)).bottom, SheenSpace.m);
    expect(600 - button.bottom, 34);
  });

  testWidgets('with a title the sheet keeps its header and its grabber in the tertiary text colour', (t) async {
    t.view
      ..physicalSize = const Size(390, 600)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      host(
        SizedBox(
          width: 390,
          height: 600,
          child: SheenSheetBody(
            title: 'Sort by',
            onCancel: () {},
            child: const SizedBox.expand(key: _content),
          ),
        ),
      ),
    );
    expect(find.text('Sort by'), findsOneWidget);
    expect(find.byType(SheenIconButton), findsOneWidget);
    expect(grabberDecoration(t).color, SheenColors.light().textTertiary.withValues(alpha: .6));
    expect(t.getRect(find.byType(SheenGrabber)).top, 6);
    // the content runs to the bottom and from side to side, as before
    final content = t.getRect(find.byKey(_content));
    expect((content.left, content.right, content.bottom), (0, 390, 600));
  });

  testWidgets('a subtitle, Done or trailing needs a title to sit in', (t) async {
    SheenSheetBody bare({String? subtitle, String? doneLabel}) =>
        SheenSheetBody(onCancel: () {}, subtitle: subtitle, doneLabel: doneLabel, child: const SizedBox());
    expect(() => bare(subtitle: 'Version 2.4'), throwsAssertionError);
    expect(() => bare(doneLabel: 'Done'), throwsAssertionError);
    expect(bare().title, isNull);
  });

  testWidgets('showSheenSheet opens without a title', (t) async {
    await t.pumpWidget(
      host(
        Builder(
          builder: (c) => GestureDetector(
            onTap: () => showSheenSheet<void>(
              context: c,
              fit: SheenSheetFit.content,
              builder: (_, _) => const SizedBox(key: _content, height: 100),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    expect(find.byType(SheenIconButton), findsNothing);
    expect(t.getRect(find.byKey(_content)).top - t.getRect(find.byType(SheenGrabber)).bottom, 16);
  });
}
