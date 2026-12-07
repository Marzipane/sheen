import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// A list [width] wide with one row, right to left when [direction] says so.
Widget _list(Widget row, {TextDirection direction = TextDirection.ltr, double width = 360}) => host(
  SizedBox(
    width: width,
    child: SheenListGroup(children: [row]),
  ),
  direction: direction,
);

/// The label of the semantics node of the row titled [title].
String _labelOf(WidgetTester t, String title) => t.getSemantics(find.text(title)).label;

void main() {
  for (final dir in TextDirection.values) {
    group('a tappable row with a SheenStatusPill as trailing (${dir.name})', () {
      testWidgets('at the end of the title\'s line: the pill\'s label follows the row\'s own words', (t) async {
        final h = t.ensureSemantics();
        await t.pumpWidget(
          _list(
            SheenListRow(
              title: 'Home cleaning',
              subtitle: '10:00 · 3 hours',
              trailing: const SheenStatusPill(label: 'On the way', tone: SheenTone.info),
              trailingAlign: SheenRowTrailingAlign.firstLine,
              onTap: () {},
            ),
            direction: dir,
          ),
        );
        expect(_labelOf(t, 'Home cleaning'), 'Home cleaning, 10:00 · 3 hours, On the way');
        // heard once, inside the row's node
        expect(find.bySemanticsLabel('On the way'), findsNothing);
        h.dispose();
      });

      testWidgets('at the end of the title\'s line with a value: after the value, as it reads', (t) async {
        final h = t.ensureSemantics();
        await t.pumpWidget(
          _list(
            SheenListRow(
              title: 'Deep cleaning',
              value: 'AED 210',
              trailing: const SheenStatusPill(label: 'Paid', tone: SheenTone.success),
              trailingAlign: SheenRowTrailingAlign.firstLine,
              onTap: () {},
            ),
            direction: dir,
          ),
        );
        expect(_labelOf(t, 'Deep cleaning'), 'Deep cleaning, AED 210, Paid');
        h.dispose();
      });

      testWidgets('moved under the text in a narrow list: the same words', (t) async {
        final h = t.ensureSemantics();
        await t.pumpWidget(
          _list(
            SheenListRow(
              title: 'Home cleaning',
              subtitle: '10:00',
              trailing: const SheenStatusPill(label: 'On the way'),
              trailingAlign: SheenRowTrailingAlign.firstLine,
              onTap: () {},
            ),
            direction: dir,
            // narrower than 18 times the 17-point body text
            width: 280,
          ),
        );
        expect(_labelOf(t, 'Home cleaning'), 'Home cleaning, 10:00, On the way');
        h.dispose();
      });

      testWidgets('centred at the end of the row: the pill\'s label follows the value', (t) async {
        final h = t.ensureSemantics();
        await t.pumpWidget(
          _list(
            SheenListRow(
              title: 'Invoice',
              subtitle: 'March',
              value: 'AED 120',
              wasValue: 'AED 150',
              trailing: const SheenStatusPill(label: 'Overdue', tone: SheenTone.danger),
              onTap: () {},
            ),
            direction: dir,
          ),
        );
        expect(_labelOf(t, 'Invoice'), 'Invoice, March, AED 120, AED 150, Overdue');
        expect(find.bySemanticsLabel('Overdue'), findsNothing);
        h.dispose();
      });

      testWidgets('a semanticLabel of its own still wins', (t) async {
        final h = t.ensureSemantics();
        await t.pumpWidget(
          _list(
            SheenListRow(
              title: 'Home cleaning',
              semanticLabel: 'Home cleaning at 10:00, the team is on the way',
              trailing: const SheenStatusPill(label: 'On the way'),
              trailingAlign: SheenRowTrailingAlign.firstLine,
              onTap: () {},
            ),
            direction: dir,
          ),
        );
        expect(_labelOf(t, 'Home cleaning'), 'Home cleaning at 10:00, the team is on the way');
        h.dispose();
      });
    });
  }

  testWidgets('another trailing widget adds nothing: a tappable row says its own words, as before', (t) async {
    final h = t.ensureSemantics();
    await t.pumpWidget(
      _list(
        SheenListRow(
          title: 'Notifications',
          value: 'On',
          trailing: const SheenIcon(SheenIcons.bell, semanticLabel: 'Bell'),
          onTap: () {},
        ),
      ),
    );
    expect(_labelOf(t, 'Notifications'), 'Notifications, On');
    h.dispose();
  });

  testWidgets('a static row still lets its pill speak for itself', (t) async {
    final h = t.ensureSemantics();
    await t.pumpWidget(
      _list(
        const SheenListRow(
          title: 'Home cleaning',
          trailing: SheenStatusPill(label: 'On the way'),
          trailingAlign: SheenRowTrailingAlign.firstLine,
        ),
      ),
    );
    expect(find.bySemanticsLabel(RegExp('On the way')), findsOneWidget);
    h.dispose();
  });
}
