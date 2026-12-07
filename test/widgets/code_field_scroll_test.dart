import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// The height of the caret's line in the field: the digits' style, the title style at 28 points, at the text size of
/// [t]'s view.
double _caretLine(WidgetTester t) {
  final context = t.element(find.byType(SheenCodeField));
  final painter = TextPainter(
    text: TextSpan(text: '0', style: context.sheen.type.sized(context.sheen.type.title, 28)),
    textDirection: TextDirection.ltr,
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  final height = painter.height;
  painter.dispose();
  return height;
}

void main() {
  testWidgets('the field keeps 20 around its boxes, plus the height of a bar floating over the bottom and the boxes '
      'under the caret line', (t) async {
    final c = TextEditingController();
    addTearDown(c.dispose);
    Widget field(double bar) => SheenBottomBarSpace(
      height: bar,
      child: SizedBox(
        width: 360,
        child: SheenCodeField(controller: c, semanticLabel: 'Code', autofocus: false),
      ),
    );
    await t.pumpWidget(host(field(0)));
    final box = t.getSize(find.byKey(const ValueKey('sheen-code-box-0'))).height;
    final below = box - _caretLine(t);
    expect(below, greaterThan(0));
    expect(
      t.widget<EditableText>(find.byType(EditableText)).scrollPadding,
      EdgeInsets.fromLTRB(SheenSpace.xl, SheenSpace.xl, SheenSpace.xl, SheenSpace.xl + below),
    );
    await t.pumpWidget(host(field(SheenBottomBarSpace.bar)));
    expect(
      t.widget<EditableText>(find.byType(EditableText)).scrollPadding,
      EdgeInsets.fromLTRB(SheenSpace.xl, SheenSpace.xl, SheenSpace.xl, SheenSpace.xl + SheenBottomBarSpace.bar + below),
    );
  });

  testWidgets('on a small phone a focused field scrolls its boxes clear of the page bottom bar', (t) async {
    t.view
      ..physicalSize = const Size(360, 640)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final c = TextEditingController();
    final node = FocusNode();
    addTearDown(c.dispose);
    addTearDown(node.dispose);
    await t.pumpWidget(
      host(
        SheenPage(
          title: 'Start code',
          bottom: SheenPrimaryButton(label: 'Start', expand: true, onPressed: () {}),
          children: [
            const SizedBox(height: 700),
            SheenCodeField(controller: c, length: 4, semanticLabel: 'Code', autofocus: false, focusNode: node),
          ],
        ),
      ),
    );
    node.requestFocus();
    await t.pumpAndSettle();
    final bar = t.getRect(find.byType(SheenPrimaryButton));
    for (var i = 0; i < 4; i++) {
      expect(t.getRect(find.byKey(ValueKey('sheen-code-box-$i'))).bottom, lessThanOrEqualTo(bar.top), reason: 'box $i');
    }
  });

  testWidgets('with a 270-point keyboard up the whole boxes clear the bottom bar, not only the caret line', (t) async {
    t.view
      ..physicalSize = const Size(360, 640)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final c = TextEditingController();
    final node = FocusNode();
    addTearDown(c.dispose);
    addTearDown(node.dispose);
    // the start code page: the field under the fold, a satin action bar at the bottom
    Widget page() => host(
      SheenPage(
        title: 'Start code',
        bottom: SheenActionBar(actionLabel: 'Start cleaning', onAction: () {}, variant: SheenPrimaryVariant.satin),
        children: [
          const SizedBox(height: 500),
          SheenCodeField(controller: c, length: 4, semanticLabel: 'Code', autofocus: false, focusNode: node),
          const SizedBox(height: 600),
        ],
      ),
    );
    await t.pumpWidget(page());
    node.requestFocus();
    await t.pump();
    // the keyboard comes up after the focus, as on a phone
    t.view.viewInsets = const FakeViewPadding(bottom: 270);
    addTearDown(t.view.resetViewInsets);
    await t.pumpWidget(page());
    await t.pumpAndSettle();
    final bar = t.getRect(find.byType(SheenActionBar));
    expect(bar.bottom, lessThanOrEqualTo(640 - 270));
    for (var i = 0; i < 4; i++) {
      expect(t.getRect(find.byKey(ValueKey('sheen-code-box-$i'))).bottom, lessThanOrEqualTo(bar.top), reason: 'box $i');
    }
  });
}
