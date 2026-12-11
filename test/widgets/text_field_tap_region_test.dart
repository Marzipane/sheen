import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

Widget page(Widget field, {TextDirection dir = TextDirection.ltr, VoidCallback? onButton}) => host(
  Directionality(
    textDirection: dir,
    child: ListView(
      key: const Key('list'),
      padding: const EdgeInsets.all(20),
      children: [
        field,
        const SizedBox(height: 20),
        SheenPrimaryButton(label: 'Save', onPressed: onButton ?? () {}),
        const SizedBox(height: 1500),
      ],
    ),
  ),
);

List<String> calls = [];

void main() {
  setUp(() {
    calls = [];
  });
  void watch(WidgetTester t) {
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.textInput, (c) async {
      calls.add(c.method);
      return null;
    });
  }

  testWidgets('P1 password eye keeps focus', (t) async {
    await t.pumpWidget(page(SheenPasswordField(label: 'Password', controller: TextEditingController())));
    await t.tap(find.byType(EditableText));
    await t.pump();
    final node = t.widget<EditableText>(find.byType(EditableText)).focusNode;
    expect(node.hasFocus, isTrue);
    await t.tap(find.byType(SheenPressable).first);
    await t.pump();
    expect(node.hasFocus, isTrue, reason: 'eye tap dropped focus');
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('P2 button below still gets the tap', (t) async {
    final node = FocusNode();
    var pressed = 0;
    await t.pumpWidget(
      page(
        SheenTextField(label: 'Amount', focusNode: node, keyboardType: TextInputType.number),
        onButton: () => pressed++,
      ),
    );
    await t.tap(find.byType(EditableText));
    await t.pump();
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(pressed, 1);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('P3 margin tap on focused field: no unfocus/refocus bounce', (t) async {
    final node = FocusNode();
    await t.pumpWidget(page(SheenTextField(label: 'Mobile', focusNode: node, leading: const Text('+971'))));
    await t.tap(find.byType(EditableText));
    await t.pump();
    watch(t);
    var lost = 0;
    node.addListener(() {
      if (!node.hasFocus) lost++;
    });
    final box = t.getRect(find.ancestor(of: find.byType(EditableText), matching: find.byType(Container)).first);
    await t.tapAt(Offset(box.center.dx, box.top + 3));
    await t.pump();
    expect(node.hasFocus, isTrue);
    expect(lost, 0, reason: 'focus dropped then regained; textInput calls: $calls');
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('P4 leading prefix tap on focused field keeps focus', (t) async {
    final node = FocusNode();
    await t.pumpWidget(page(SheenTextField(label: 'Mobile', focusNode: node, leading: const Text('+971'))));
    await t.tap(find.byType(EditableText));
    await t.pump();
    watch(t);
    var lost = 0;
    node.addListener(() {
      if (!node.hasFocus) lost++;
    });
    await t.tap(find.text('+971'));
    await t.pump();
    expect(lost, 0, reason: 'calls: $calls');
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('P5 scroll drag keeps focus', (t) async {
    final node = FocusNode();
    await t.pumpWidget(page(SheenTextField(label: 'Note', focusNode: node, maxLines: null)));
    await t.tap(find.byType(EditableText));
    await t.pump();
    await t.drag(find.byKey(const Key('list')), const Offset(0, -200));
    await t.pumpAndSettle();
    expect(node.hasFocus, isTrue, reason: 'scrolling the form dropped focus');
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('P6 RTL margin tap focuses', (t) async {
    final node = FocusNode();
    await t.pumpWidget(
      page(
        SheenTextField(label: 'الجوال', focusNode: node, leading: const Text('+971')),
        dir: TextDirection.rtl,
      ),
    );
    final box = t.getRect(find.ancestor(of: find.byType(EditableText), matching: find.byType(Container)).first);
    await t.tapAt(Offset(box.center.dx, box.bottom - 3));
    await t.pump();
    expect(node.hasFocus, isTrue);
    await t.tap(find.text('+971'));
    await t.pump();
    expect(node.hasFocus, isTrue);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('P7 tap on another field moves focus', (t) async {
    final a = FocusNode(), b = FocusNode();
    await t.pumpWidget(
      host(
        Column(
          children: [
            SheenTextField(label: 'A', focusNode: a),
            SheenTextField(label: 'B', focusNode: b),
          ],
        ),
      ),
    );
    await t.tap(find.byType(EditableText).first);
    await t.pump();
    await t.tap(find.byType(EditableText).last);
    await t.pump();
    expect(b.hasFocus, isTrue);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
