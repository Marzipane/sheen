import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _top = 47.0;

const _message = 'Card declined. Try another card or ask the office.';

const _first = ValueKey('first');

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

/// A page with a bar title and a first block the toast is about; its trailing button calls [onShow]. [centered] and
/// [onRefresh] give the page's other two scroll views.
Widget page(
  void Function(BuildContext c) onShow, {
  String label = 'Show',
  Widget? centered,
  Future<void> Function()? onRefresh,
}) => Builder(
  builder: (c) => SheenPage(
    barTitle: 'Course',
    barDetail: 'Online',
    barTitleFit: SheenBarTitleFit.fillToEnd,
    onBack: () {},
    trailing: SheenIconButton(icon: SheenIcons.chat, semanticLabel: label, onTap: () => onShow(c)),
    centered: centered,
    onRefresh: onRefresh,
    children: const [
      SizedBox(
        key: _first,
        height: 88,
        child: Text('Your 2 free trainings are used. This one costs the course price.'),
      ),
      SizedBox(height: 300, child: Text('Cost')),
    ],
  ),
);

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
}
