import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _block = ValueKey('sheen-skeleton-block');

/// The 7-point corners of a block that keeps no shape of its own.
final _corners = RoundedRectangleBorder(borderRadius: BorderRadius.circular(7));

// a phone 390 wide: the side inset is 16, the buttons take 44 at each side
void _phone(WidgetTester t) {
  t.view.physicalSize = const Size(390, 844);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

Widget _page({
  String? barTitle = '',
  String? barDetail = '',
  SheenBarTitleFit fit = SheenBarTitleFit.fill,
  bool scoped = true,
  double textScale = 1,
}) {
  final page = SheenPage(
    barTitle: barTitle,
    barDetail: barDetail,
    barTitleFit: fit,
    onBack: () {},
    children: const [SheenListRow(title: 'Order')],
  );
  return host(
    scoped ? SheenSkeletonScope(label: 'Loading', child: page) : page,
    textScale: textScale,
  );
}

Finder _capsule() => find.ancestor(of: find.byType(SheenToolbarTitle), matching: find.byType(SheenGlass));

Finder _blocks() => find.descendant(of: find.byType(SheenToolbarTitle), matching: find.byKey(_block));

ShapeDecoration _decorationOf(WidgetTester t, Finder block) =>
    t.widget<DecoratedBox>(find.descendant(of: block, matching: find.byType(DecoratedBox)).first).decoration
        as ShapeDecoration;

/// The style of the empty line [block] stands for.
TextStyle _styleOf(WidgetTester t, Finder block) =>
    t.renderObject<RenderParagraph>(find.descendant(of: block, matching: find.byType(RichText))).text.style!;

/// [zeros] advances of the figure zero in [style], at the bar's fixed text size: CSS's `ch`.
double _zeros(int zeros, TextStyle style) {
  final p = TextPainter(
    text: TextSpan(text: '0', style: style.copyWith(letterSpacing: 0)),
    textDirection: TextDirection.ltr,
  )..layout();
  final w = p.width;
  p.dispose();
  return zeros * w;
}

void main() {
  for (final scale in [1.0, 2.0]) {
    testWidgets('an empty bar title and detail: two lines in the filled capsule, 9 and 6 figures wide (x$scale)', (
      t,
    ) async {
      _phone(t);
      // the lines a bar with words sets, at the bar's own size whatever the text scale
      await t.pumpWidget(_page(barTitle: 'Start code', barDetail: 'Step 2 of 3', scoped: false, textScale: scale));
      final words = t.getSize(find.text('Start code')).height, detailWords = t.getSize(find.text('Step 2 of 3')).height;
      await t.pumpWidget(_page(scoped: false, textScale: scale));
      expect(find.byKey(_block), findsNothing, reason: 'outside a scope the capsule stays empty');
      final live = t.getRect(_capsule());
      await t.pumpWidget(_page(textScale: scale));
      final capsule = t.getRect(_capsule());
      expect(capsule, live, reason: 'the capsule keeps its place and size');
      expect(capsule.height, 44);
      expect(_blocks(), findsNWidgets(2));
      final title = t.getRect(_blocks().at(0)), detail = t.getRect(_blocks().at(1));
      // each block as tall as the line it stands for: 15-point semibold and 12-point at a 1.2 line height
      expect(title.height, words);
      expect(detail.height, detailWords);
      expect(_styleOf(t, _blocks().at(0)).fontSize, 15);
      expect(_styleOf(t, _blocks().at(1)).fontSize, 12);
      expect(title.width, moreOrLessEquals(_zeros(9, _styleOf(t, _blocks().at(0))), epsilon: .01));
      expect(detail.width, moreOrLessEquals(_zeros(6, _styleOf(t, _blocks().at(1))), epsilon: .01));
      expect(detail.top, moreOrLessEquals(title.bottom, epsilon: .01));
      for (final r in [title, detail]) {
        expect(r.center.dx, moreOrLessEquals(capsule.center.dx, epsilon: .01));
      }
      expect(title.top - capsule.top, moreOrLessEquals(capsule.bottom - detail.bottom, epsilon: .01));
      for (var i = 0; i < 2; i++) {
        expect(_decorationOf(t, _blocks().at(i)).shape, _corners);
        expect(_decorationOf(t, _blocks().at(i)).color, SheenColors.light().track);
      }
    });
  }

  testWidgets('a capsule sized to its text wraps the lines, centred in the bar', (t) async {
    _phone(t);
    await t.pumpWidget(_page(fit: SheenBarTitleFit.text));
    final capsule = t.getRect(_capsule());
    final title = t.getRect(_blocks().at(0));
    expect(capsule.width, moreOrLessEquals(title.width + 2 * SheenSpace.l, epsilon: .01));
    expect(capsule.center.dx, moreOrLessEquals(195, epsilon: .01));
  });

  testWidgets('an empty title alone: one line of the 17-point title, 9 figures wide', (t) async {
    _phone(t);
    await t.pumpWidget(_page(barTitle: 'Start code', barDetail: null, scoped: false));
    final words = t.getSize(find.text('Start code')).height;
    await t.pumpWidget(_page(barDetail: null));
    expect(_blocks(), findsOneWidget);
    final style = _styleOf(t, _blocks());
    expect(style.fontSize, 17);
    expect(t.getSize(_blocks()).height, words);
    expect(t.getSize(_blocks()).width, moreOrLessEquals(_zeros(9, style), epsilon: .01));
  });

  testWidgets('a title the page knows stays; only the empty detail under it is a line', (t) async {
    _phone(t);
    await t.pumpWidget(_page(barTitle: 'Start code'));
    expect(_blocks(), findsOneWidget);
    expect(find.ancestor(of: find.text('Start code'), matching: find.byKey(_block)), findsNothing);
    expect(t.getRect(_blocks()).top, moreOrLessEquals(t.getRect(find.text('Start code')).bottom, epsilon: .01));
  });

  testWidgets('a bar title and detail the page knows stay as they are', (t) async {
    _phone(t);
    await t.pumpWidget(_page(barTitle: 'Start code', barDetail: 'Step 2 of 3'));
    expect(_blocks(), findsNothing);
  });
}
