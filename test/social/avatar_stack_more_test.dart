import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';
import 'package:sheen/social.dart';

import '../helpers.dart';

const crew = ['Maria Santos', 'Joy Reyes', 'Ana Cruz', 'Lea Dela', 'Rose Tan', 'Mia Lim'];

String plus(int n) => '+$n';

void main() {
  testWidgets('with moreLabel, a stack longer than max shows max - 1 faces and a circle that counts the rest', (
    t,
  ) async {
    await t.pumpWidget(host(const SheenAvatarStack(names: crew, size: 30, moreLabel: plus)));
    expect(find.byType(SheenAvatar), findsNWidgets(2));
    expect(find.text('+4'), findsOneWidget);
    // two faces and the count, each 30 across, 30 × .68 apart
    expect(t.getSize(find.byType(SheenAvatarStack)).width, closeTo(30 + 30 * .68 * 2, .01));
    final chip = find.byKey(const ValueKey('sheen-avatar-more'));
    expect(t.getSize(chip), const Size(30, 30));
  });

  testWidgets('the count is drawn in the muted surface and the secondary text colour, its size from the circle', (
    t,
  ) async {
    await t.pumpWidget(host(const SheenAvatarStack(names: crew, size: 30, moreLabel: plus)));
    final colors = SheenColors.light();
    final box = t.widget<DecoratedBox>(
      find.descendant(of: find.byKey(const ValueKey('sheen-avatar-more')), matching: find.byType(DecoratedBox)),
    );
    expect((box.decoration as BoxDecoration).color, colors.surfaceMuted);
    final text = t.widget<Text>(find.text('+4'));
    expect(text.style!.color, colors.textSecondary);
    expect(text.style!.fontSize, closeTo(10.5, .001));
    expect(text.style!.fontWeight, SheenWeight.bold);
  });

  testWidgets('overlap sets how far each circle slides under the one before; null keeps 0.32 × size', (t) async {
    await t.pumpWidget(host(const SheenAvatarStack(names: crew, size: 30, overlap: 8, moreLabel: plus)));
    expect(t.getSize(find.byType(SheenAvatarStack)).width, 30 + 22 * 2);
    final stack = t.getTopLeft(find.byType(SheenAvatarStack));
    expect(t.getTopLeft(find.byKey(const ValueKey('sheen-avatar-more'))).dx - stack.dx, 44);
    await t.pumpWidget(host(const SheenAvatarStack(names: crew, size: 30)));
    expect(t.getSize(find.byType(SheenAvatarStack)).width, closeTo(30 + 30 * .68 * 2, .01));
  });

  test('overlap must be at least 0 and less than size', () {
    final size = 30.0;
    expect(() => SheenAvatarStack(names: crew, size: size, overlap: size), throwsAssertionError);
    expect(() => SheenAvatarStack(names: crew, size: size, overlap: -1), throwsAssertionError);
    expect(() => SheenAvatarStack(names: crew, size: size, overlap: size - 1), returnsNormally);
  });

  testWidgets('each later circle is drawn on top of the one before, the count last', (t) async {
    await t.pumpWidget(host(const SheenAvatarStack(names: crew, size: 30, overlap: 8, moreLabel: plus)));
    final stack = t.widget<Stack>(find.descendant(of: find.byType(SheenAvatarStack), matching: find.byType(Stack)));
    final starts = [for (final c in stack.children) (c as PositionedDirectional).start!];
    expect(starts, [0, 22, 44]);
    // a Stack paints its children in order: the count, last, covers the face before it
    final count = find.byKey(const ValueKey('sheen-avatar-more'));
    expect(find.descendant(of: find.byWidget(stack.children.last), matching: count), findsOneWidget);
    // where the count covers the face before it, a tap finds the count
    final hit = t.hitTestOnBinding(t.getTopLeft(count) + const Offset(2, 15));
    final countBox = t.renderObject(find.descendant(of: count, matching: find.byType(DecoratedBox)));
    expect(hit.path.any((e) => e.target == countBox), isTrue);
  });

  testWidgets('without moreLabel the stack shows the first max faces and no count, as before', (t) async {
    await t.pumpWidget(host(const SheenAvatarStack(names: crew)));
    expect(find.byType(SheenAvatar), findsNWidgets(3));
    expect(find.byKey(const ValueKey('sheen-avatar-more')), findsNothing);
  });

  testWidgets('a stack that fits shows every face and no count', (t) async {
    await t.pumpWidget(host(SheenAvatarStack(names: crew.take(3).toList(), moreLabel: plus)));
    expect(find.byType(SheenAvatar), findsNWidgets(3));
    expect(find.byKey(const ValueKey('sheen-avatar-more')), findsNothing);
  });

  testWidgets('max 1 shows only the count; max 0 shows nothing', (t) async {
    await t.pumpWidget(host(const SheenAvatarStack(names: crew, max: 1, moreLabel: plus)));
    expect(find.byType(SheenAvatar), findsNothing);
    expect(find.text('+6'), findsOneWidget);
    await t.pumpWidget(host(const SheenAvatarStack(names: crew, max: 0, moreLabel: plus)));
    expect(find.byType(SheenAvatar), findsNothing);
    expect(find.byKey(const ValueKey('sheen-avatar-more')), findsNothing);
    expect(t.getSize(find.byType(SheenAvatarStack)).width, 0);
  });

  testWidgets('a screen reader hears every name, the hidden ones too, and not the count', (t) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(host(const SheenAvatarStack(names: crew, moreLabel: plus)));
    expect(find.bySemanticsLabel(crew.join(', ')), findsOneWidget);
    expect(find.bySemanticsLabel('+4'), findsNothing);
    handle.dispose();
  });

  testWidgets('the count keeps its size at a large text scale', (t) async {
    await t.pumpWidget(host(const SheenAvatarStack(names: crew, size: 30, moreLabel: plus), textScale: 2));
    expect(t.getSize(find.byKey(const ValueKey('sheen-avatar-more'))), const Size(30, 30));
    expect(t.takeException(), isNull);
  });
}
