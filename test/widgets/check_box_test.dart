import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

Finder _face() => find.byKey(const ValueKey('sheen-check-box'));

BoxDecoration _decoration(WidgetTester t) => t.widget<AnimatedContainer>(_face()).decoration! as BoxDecoration;

Widget _box({bool value = false, ValueChanged<bool>? onChanged, SheenTapTargetSize size = SheenTapTargetSize.padded}) =>
    SheenCheckBox(value: value, onChanged: onChanged, semanticLabel: 'Include photos', tapTargetSize: size);

void main() {
  testWidgets('a 24-point box in the middle of a 44-point tap area', (t) async {
    await t.pumpWidget(host(_box(onChanged: (_) {})));
    final area = t.getRect(find.byType(SheenCheckBox));
    final box = t.getRect(_face());
    expect(area.size, const Size.square(SheenSpace.hit));
    expect(box.size, const Size.square(24));
    expect(box.center, area.center);
  });

  testWidgets('empty, a 2-point outline in the tertiary text colour with 7-point corners; ticked, the accent', (
    t,
  ) async {
    await t.pumpWidget(host(_box(onChanged: (_) {})));
    final colors = t.element(_face()).sheen.colors;
    expect(_decoration(t).color, isNull);
    expect(_decoration(t).border!.top.color, colors.textTertiary);
    expect(_decoration(t).border!.top.width, 2);
    expect(_decoration(t).borderRadius, BorderRadius.circular(7));
    await t.pumpWidget(host(_box(value: true, onChanged: (_) {})));
    await t.pumpAndSettle();
    expect(_decoration(t).color, colors.accent);
    expect(_decoration(t).border, isNull);
    expect(find.descendant(of: _face(), matching: find.byType(CustomPaint)), findsOneWidget);
  });

  testWidgets('it draws the same box as SheenCheck', (t) async {
    await t.pumpWidget(host(SheenCheck(value: true, onChanged: (_) {}, label: 'Include photos')));
    await t.pumpAndSettle();
    final check = _decoration(t);
    final checkSize = t.getSize(_face());
    await t.pumpWidget(host(_box(value: true, onChanged: (_) {})));
    await t.pumpAndSettle();
    expect(_decoration(t), check);
    expect(t.getSize(_face()), checkSize);
  });

  testWidgets('a tap anywhere in the 44-point area asks for the other value', (t) async {
    final changes = <bool>[];
    await t.pumpWidget(host(_box(onChanged: changes.add)));
    final area = t.getRect(find.byType(SheenCheckBox));
    await t.tapAt(area.topLeft + const Offset(2, 2));
    await t.tap(_face());
    expect(changes, [true, true]);
  });

  testWidgets('shrinkWrap lays it out at the 24 points it draws', (t) async {
    await t.pumpWidget(host(_box(onChanged: (_) {}, size: SheenTapTargetSize.shrinkWrap)));
    expect(t.getSize(find.byType(SheenCheckBox)), const Size.square(24));
  });

  testWidgets('a screen reader hears one checkbox with its label and state', (t) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(host(_box(value: true, onChanged: (_) {})));
    expect(
      t.getSemantics(find.byType(SheenCheckBox)),
      isSemantics(label: 'Include photos', isChecked: true, hasCheckedState: true, isEnabled: true, hasTapAction: true),
    );
    handle.dispose();
  });

  testWidgets('without onChanged it dims, is disabled and does nothing', (t) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(host(_box()));
    await t.tap(find.byType(SheenCheckBox));
    expect(
      t.widget<Opacity>(find.ancestor(of: _face(), matching: find.byType(Opacity)).first).opacity,
      SheenOpacity.disabled,
    );
    expect(t.getSemantics(find.byType(SheenCheckBox)), isSemantics(isEnabled: false, hasTapAction: false));
    handle.dispose();
  });

  testWidgets('it fits a list row\'s trailing slot, at the end and centred on the row', (t) async {
    for (final dir in TextDirection.values) {
      await t.pumpWidget(
        host(
          SizedBox(
            width: 360,
            child: SheenListRow(
              title: 'Include photos',
              subtitle: '3 items',
              trailing: _box(value: true, onChanged: (_) {}),
            ),
          ),
          direction: dir,
        ),
      );
      expect(t.takeException(), isNull);
      final row = t.getRect(find.byType(SheenListRow));
      final area = t.getRect(find.byType(SheenCheckBox));
      expect(area.center.dy, moreOrLessEquals(row.center.dy), reason: '$dir');
      if (dir == TextDirection.ltr) {
        expect(area.right, row.right - 14);
      } else {
        expect(area.left, row.left + 14);
      }
    }
  });

  testWidgets('shrink-wrapped in a comfortable row, the row keeps its height', (t) async {
    await t.pumpWidget(
      host(
        const SizedBox(
          width: 360,
          child: SheenListRow(title: 'Include photos', density: SheenRowDensity.comfortable),
        ),
      ),
    );
    final plain = t.getSize(find.byType(SheenListRow)).height;
    await t.pumpWidget(
      host(
        SizedBox(
          width: 360,
          child: SheenListRow(
            title: 'Include photos',
            density: SheenRowDensity.comfortable,
            trailing: _box(onChanged: (_) {}, size: SheenTapTargetSize.shrinkWrap),
          ),
        ),
      ),
    );
    expect(t.getSize(find.byType(SheenListRow)).height, plain);
  });
}
