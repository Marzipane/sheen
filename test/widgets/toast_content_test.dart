import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _top = 47.0;

const _message = 'Card declined. Try another card or ask the office.';

const _first = ValueKey('first');

const _second = ValueKey('second');

/// Shows the decline toast under the bar, as a card with a ring and Retry, keeping the page's content as [content]
/// says.
void decline(
  BuildContext c, {
  required SheenToastContent content,
  SheenToastPlacement placement = SheenToastPlacement.belowBar,
}) => SheenToast.show(
  c,
  _message,
  tone: SheenTone.danger,
  actionLabel: 'Retry',
  onAction: () {},
  placement: placement,
  width: SheenToastWidth.fill,
  edge: SheenToastEdge.ring,
  content: content,
);

/// A page with a bar title and a first block, keyed [block], the toast is about; its trailing button calls [onShow].
/// [centered] and [onRefresh] give the page's other two scroll views. [onBuild] hears each build of the widget that
/// shows the toast.
Widget page(
  void Function(BuildContext c) onShow, {
  String label = 'Show',
  Key block = _first,
  Widget? centered,
  Future<void> Function()? onRefresh,
  VoidCallback? onBuild,
}) => Builder(
  builder: (c) {
    onBuild?.call();
    return SheenPage(
      barTitle: 'Course',
      barDetail: 'Online',
      barTitleFit: SheenBarTitleFit.fillToEnd,
      onBack: () {},
      trailing: SheenIconButton(icon: SheenIcons.chat, semanticLabel: label, onTap: () => onShow(c)),
      centered: centered,
      onRefresh: onRefresh,
      children: [
        SizedBox(
          key: block,
          height: 88,
          child: const Text('Your 2 free trainings are used. This one costs the course price.'),
        ),
        const SizedBox(height: 300, child: Text('Cost')),
      ],
    );
  },
);

/// A page of 40 rows after its first block, scrolled by [controller], and a text field with [focus] above them.
Widget rows(ScrollController controller, FocusNode focus) => SheenPage(
  barTitle: 'Course',
  barDetail: 'Online',
  barTitleFit: SheenBarTitleFit.fillToEnd,
  onBack: () {},
  controller: controller,
  children: [
    const SizedBox(key: _first, height: 88, child: Text('Your 2 free trainings are used.')),
    SheenTextField(key: _second, label: 'Note', focusNode: focus),
    for (var i = 0; i < 40; i++) SizedBox(key: ValueKey('row $i'), height: 60, child: Text('Row $i')),
  ],
);

/// Where the rows of [rows] that show on the screen are.
Map<int, Rect> rowsShown(WidgetTester t) => {
  for (var i = 0; i < 40; i++)
    if (find.byKey(ValueKey('row $i')).evaluate().isNotEmpty)
      if (t.getRect(find.byKey(ValueKey('row $i'))) case final rect when rect.bottom > 0 && rect.top < 844) i: rect,
};

/// Expects the rows in [before] where they were.
void stayed(WidgetTester t, Map<int, Rect> before) {
  expect(before.length, greaterThan(5), reason: 'rows show');
  for (final MapEntry(key: i, value: rect) in before.entries) {
    expect(t.getRect(find.byKey(ValueKey('row $i'))).top, moreOrLessEquals(rect.top), reason: 'row $i');
  }
}

/// A phone with a 47-point safe area at the top, showing [child].
Future<void> open(
  WidgetTester t,
  Widget child, {
  TextDirection direction = TextDirection.ltr,
  double textScale = 1,
  bool reduceMotion = false,
}) async {
  t.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1
    ..padding = const FakeViewPadding(top: _top);
  addTearDown(t.view.reset);
  await t.pumpWidget(host(child, direction: direction, textScale: textScale, reduceMotion: reduceMotion));
}

/// Taps the button labelled [label] and lets the toast come in and the page move.
Future<void> tapShow(WidgetTester t, {String label = 'Show'}) async {
  await t.tap(find.bySemanticsLabel(label));
  // the toast lays out, then tells the page where it ends; then both move in
  await t.pump();
  await t.pump();
  await t.pump(SheenMotion.snappySettle);
}

Rect toast(WidgetTester t) => t.getRect(find.byKey(const ValueKey('sheen-toast')));

Rect first(WidgetTester t) => t.getRect(find.byKey(_first));

void main() {
  tearDown(SheenToast.hide);

  testWidgets('under, the default: the toast lies over the first block, which keeps its place', (t) async {
    await open(
      t,
      page(
        (c) => SheenToast.show(
          c,
          _message,
          tone: SheenTone.danger,
          actionLabel: 'Retry',
          onAction: () {},
          placement: SheenToastPlacement.belowBar,
          width: SheenToastWidth.fill,
          edge: SheenToastEdge.ring,
        ),
      ),
    );
    final before = first(t);
    await tapShow(t);
    expect(toast(t).bottom, greaterThan(before.top), reason: 'the toast covers the top of the block');
    expect(first(t), before);
    SheenToast.hide();
  });

  testWidgets('under, given: the same as the default', (t) async {
    await open(t, page((c) => decline(c, content: SheenToastContent.under)));
    final before = first(t);
    await tapShow(t);
    expect(first(t), before);
    SheenToast.hide();
  });

  for (final direction in TextDirection.values) {
    for (final scale in [1.0, largestTextScale]) {
      testWidgets('clear: the first block starts 16 under the toast, $direction at text scale $scale', (t) async {
        await open(
          t,
          page((c) => decline(c, content: SheenToastContent.clear)),
          direction: direction,
          textScale: scale,
        );
        final before = first(t);
        await tapShow(t);
        final shown = toast(t);
        expect(shown.bottom, greaterThan(before.top), reason: 'the toast reaches into the content');
        expect(first(t).top, moreOrLessEquals(shown.bottom + SheenSpace.l));
        expect(first(t).left, before.left, reason: 'it moves down only');
        expect(first(t).size, before.size);
        SheenToast.hide();
      });
    }
  }

  testWidgets('clear over the bar (top placement) at the largest text: the block starts 16 under the toast', (t) async {
    await open(
      t,
      page((c) => decline(c, content: SheenToastContent.clear, placement: SheenToastPlacement.top)),
      textScale: largestTextScale,
    );
    await tapShow(t);
    expect(first(t).top, moreOrLessEquals(toast(t).bottom + SheenSpace.l));
    SheenToast.hide();
  });

  testWidgets('clear: content that starts 16 or more under the toast already stays where it is', (t) async {
    // a one-line capsule over the bar, at a small text size, ends more than 16 above the content
    await open(
      t,
      page((c) => SheenToast.show(c, 'Saved', placement: SheenToastPlacement.top, content: SheenToastContent.clear)),
      textScale: .8,
    );
    final before = first(t);
    await tapShow(t);
    expect(toast(t).bottom + SheenSpace.l, lessThan(before.top));
    expect(first(t), before);
    SheenToast.hide();
  });

  testWidgets('clear: the content moves back when the toast closes, by a tap or its time', (t) async {
    await open(t, page((c) => decline(c, content: SheenToastContent.clear)));
    final before = first(t);
    await tapShow(t);
    expect(first(t).top, greaterThan(before.top));
    // a tap on the message closes it
    await t.tapAt(toast(t).centerLeft + const Offset(40, 0));
    await t.pump();
    await t.pump(SheenMotion.snappySettle);
    expect(find.byKey(const ValueKey('sheen-toast')), findsNothing);
    expect(first(t), before);
    await tapShow(t);
    expect(first(t).top, greaterThan(before.top));
    // its reading time runs out
    await t.pump(const Duration(seconds: 8));
    await t.pump(SheenMotion.snappySettle);
    expect(find.byKey(const ValueKey('sheen-toast')), findsNothing);
    expect(first(t), before);
  });

  testWidgets('clear: the content moves as the toast comes in, over snappySettle', (t) async {
    await open(t, page((c) => decline(c, content: SheenToastContent.clear)));
    final before = first(t);
    await t.tap(find.bySemanticsLabel('Show'));
    await t.pump();
    await t.pump();
    await t.pump(const Duration(milliseconds: 60));
    final moving = first(t).top;
    await t.pump(SheenMotion.snappySettle);
    final end = first(t).top;
    expect(moving, greaterThan(before.top));
    expect(moving, lessThan(end));
    expect(end, moreOrLessEquals(toast(t).bottom + SheenSpace.l));
    SheenToast.hide();
  });

  testWidgets('clear with Reduce Motion: the content moves in one step', (t) async {
    await open(t, page((c) => decline(c, content: SheenToastContent.clear)), reduceMotion: true);
    final before = first(t);
    await t.tap(find.bySemanticsLabel('Show'));
    await t.pump();
    await t.pump();
    expect(first(t).top, moreOrLessEquals(toast(t).bottom + SheenSpace.l));
    SheenToast.hide();
    await t.pump();
    await t.pump();
    expect(first(t), before);
  });

  testWidgets('clear: a page that refreshes, and one with a centered block, move their content too', (t) async {
    for (final variant in [
      page((c) => decline(c, content: SheenToastContent.clear), onRefresh: () async {}),
      page((c) => decline(c, content: SheenToastContent.clear), centered: const Text('Nothing here yet')),
    ]) {
      await open(t, variant);
      final before = first(t);
      await tapShow(t);
      expect(first(t).top, moreOrLessEquals(toast(t).bottom + SheenSpace.l));
      SheenToast.hide();
      await t.pump();
      await t.pump(SheenMotion.snappySettle);
      expect(first(t), before);
    }
  });

  testWidgets('clear: a toast that lies over the page in its place moves the content back', (t) async {
    var content = SheenToastContent.clear;
    await open(t, page((c) => decline(c, content: content)));
    final before = first(t);
    await tapShow(t);
    expect(first(t).top, greaterThan(before.top));
    content = SheenToastContent.under;
    await tapShow(t);
    expect(find.byKey(const ValueKey('sheen-toast')), findsOneWidget);
    expect(first(t), before);
    SheenToast.hide();
  });

  testWidgets('clear: only the page of the route the toast was shown from moves', (t) async {
    await open(t, page((c) => decline(c, content: SheenToastContent.clear)));
    final before = first(t);
    await tapShow(t);
    final moved = first(t);
    expect(moved.top, greaterThan(before.top));
    // a page pushed over it keeps its content where it is: the toast lies over it
    Navigator.of(t.element(find.byKey(_first))).push(
      PageRouteBuilder<void>(
        pageBuilder: (_, _, _) => page((c) => decline(c, content: SheenToastContent.clear), label: 'Show 2'),
      ),
    );
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const ValueKey('sheen-toast')), findsOneWidget);
    expect(first(t), before);
    // back on the page it was shown from, the content is still clear of it
    Navigator.of(t.element(find.byKey(_first))).pop();
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(first(t), moved);
    SheenToast.hide();
  });

  testWidgets('clear on a page scrolled down: what shows stays where it is, and the room waits at the top', (t) async {
    final controller = ScrollController();
    final focus = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(focus.dispose);
    await open(t, rows(controller, focus));
    controller.jumpTo(1200);
    await t.pump();
    final before = rowsShown(t);
    decline(t.element(find.byKey(const ValueKey('row 25'))), content: SheenToastContent.clear);
    await t.pump();
    await t.pump();
    await t.pump(const Duration(milliseconds: 60));
    stayed(t, before);
    await t.pump(SheenMotion.snappySettle);
    stayed(t, before);
    // scrolled back up, the content starts 16 under the toast
    controller.jumpTo(0);
    await t.pump();
    expect(first(t).top, moreOrLessEquals(toast(t).bottom + SheenSpace.l));
    // scrolled down again, the toast closes: what shows stays where it is
    controller.jumpTo(1500);
    await t.pump();
    final shown = rowsShown(t);
    SheenToast.hide();
    await t.pump();
    await t.pump(SheenMotion.snappySettle);
    stayed(t, shown);
  });

  testWidgets('clear with a field focused and the keyboard up: the field stays where it is', (t) async {
    final controller = ScrollController();
    final focus = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(focus.dispose);
    await open(t, rows(controller, focus));
    focus.requestFocus();
    await t.pump();
    t.view.viewInsets = const FakeViewPadding(bottom: 336);
    await t.pump();
    await t.pump(SheenMotion.snappySettle);
    final field = t.getRect(find.byKey(_second));
    expect(field.bottom, lessThan(844 - 336), reason: 'the field shows over the keyboard');
    decline(t.element(find.byKey(_first)), content: SheenToastContent.clear);
    await t.pump();
    await t.pump();
    await t.pump(SheenMotion.snappySettle);
    expect(focus.hasFocus, isTrue);
    expect(t.getRect(find.byKey(_second)).top, moreOrLessEquals(field.top));
    SheenToast.hide();
    await t.pump();
    await t.pump(SheenMotion.snappySettle);
    expect(t.getRect(find.byKey(_second)).top, moreOrLessEquals(field.top));
  });

  testWidgets('clear, shown while its page still slides in: the page measures again once it is in', (t) async {
    await open(t, page((c) {}));
    Navigator.of(t.element(find.byKey(_first))).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (_, _, _) => page((c) {}, block: _second),
        transitionsBuilder: (_, animation, _, child) => SlideTransition(
          position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(animation),
          child: child,
        ),
      ),
    );
    await t.pump();
    await t.pump(const Duration(milliseconds: 200));
    decline(t.element(find.byKey(_second)), content: SheenToastContent.clear);
    await t.pump();
    await t.pump();
    expect(t.getRect(find.byKey(_second)).top, greaterThan(toast(t).bottom), reason: 'the page is still coming in');
    // the transition ends on the first frame past its 400 milliseconds; the page measures after that frame
    await t.pump(const Duration(milliseconds: 250));
    await t.pump();
    await t.pump(SheenMotion.snappySettle);
    expect(t.getRect(find.byKey(_second)).top, moreOrLessEquals(toast(t).bottom + SheenSpace.l));
    SheenToast.hide();
  });

  testWidgets('a toast, under or clear, has the widget that showed it build no more as pages go over it', (t) async {
    var builds = 0;
    var content = SheenToastContent.under;
    await open(t, page((c) => decline(c, content: content), onBuild: () => builds++));
    final navigator = Navigator.of(t.element(find.byKey(_first)));
    Future<void> overAndBack() async {
      for (var i = 0; i < 3; i++) {
        navigator.push(PageRouteBuilder<void>(pageBuilder: (_, _, _) => const SizedBox.expand()));
        await t.pump();
        await t.pump(const Duration(milliseconds: 400));
        navigator.pop();
        await t.pump();
        await t.pump(const Duration(milliseconds: 400));
      }
    }

    for (final shown in SheenToastContent.values) {
      content = shown;
      await tapShow(t);
      final before = builds;
      await overAndBack();
      expect(builds, before, reason: '$shown');
    }
    SheenToast.hide();
  });
}
