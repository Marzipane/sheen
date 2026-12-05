import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

Widget row({Widget? below, VoidCallback? onTap}) => SizedBox(
  width: 360,
  child: SheenListRow(
    title: 'Deep clean',
    subtitle: 'Tue 27 Oct, 12:00',
    icon: SheenIcons.calendar,
    below: below,
    onTap: onTap,
  ),
);

void main() {
  testWidgets('below sits at the start of the text, 5 under the subtitle', (t) async {
    for (final dir in TextDirection.values) {
      await t.pumpWidget(
        host(
          row(
            below: const SheenStatusPill(label: 'Confirmed', tone: SheenTone.success),
          ),
          direction: dir,
        ),
      );
      final sub = t.getRect(find.text('Tue 27 Oct, 12:00'));
      final pill = t.getRect(find.byType(SheenStatusPill));
      expect(pill.top - sub.bottom, 5, reason: '$dir');
      if (dir == TextDirection.ltr) {
        expect(pill.left, sub.left);
      } else {
        expect(pill.right, sub.right);
      }
    }
  });

  testWidgets('the tile and the chevron stay centred on the taller row', (t) async {
    await t.pumpWidget(
      host(
        row(
          below: const SheenStatusPill(label: 'Confirmed'),
          onTap: () {},
        ),
      ),
    );
    final rowBox = t.getRect(find.byType(SheenListRow));
    final calendar = find.byWidgetPredicate((w) => w is SheenIcon && w.name == SheenIcons.calendar);
    final tile = find.ancestor(of: calendar, matching: find.byType(Container)).first;
    expect(t.getRect(tile).center.dy, moreOrLessEquals(rowBox.center.dy));
    final chevron = find.byWidgetPredicate((w) => w is SheenIcon && w.name == SheenIcons.chevron);
    expect(t.getRect(chevron).center.dy, moreOrLessEquals(rowBox.center.dy));
  });

  testWidgets('a tappable row reads its label, then the words of below; the title is not read twice', (t) async {
    final handle = t.ensureSemantics();
    var taps = 0;
    await t.pumpWidget(
      host(
        row(
          below: const SheenStatusPill(label: 'Confirmed'),
          onTap: () => taps++,
        ),
      ),
    );
    final node = t.getSemantics(find.byType(SheenPressable));
    expect(node.label, 'Deep clean, Tue 27 Oct, 12:00\nConfirmed');
    expect(node.flagsCollection.isButton, isTrue);
    await t.tap(find.byType(SheenListRow));
    expect(taps, 1);
    handle.dispose();
  });

  testWidgets('without below a tappable row reads as before', (t) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(host(row(onTap: () {})));
    expect(t.getSemantics(find.byType(SheenPressable)).label, 'Deep clean, Tue 27 Oct, 12:00');
    handle.dispose();
  });

  testWidgets('a static row keeps below in its own semantics', (t) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(host(row(below: const SheenStatusPill(label: 'Confirmed'))));
    expect(find.bySemanticsLabel('Confirmed'), findsOneWidget);
    handle.dispose();
  });
}
