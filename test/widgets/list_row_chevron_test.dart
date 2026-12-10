import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// The largest text scale the tests take, as the other largest-text tests do.
const double _largest = 3.1;

Finder get _chevron => find.byWidgetPredicate((w) => w is SheenIcon && w.name == SheenIcons.chevron);

Widget _rows(
  List<Widget> rows, {
  TextDirection direction = TextDirection.ltr,
  double textScale = 1,
  bool scoped = false,
}) {
  Widget group = SizedBox(width: 360, child: SheenListGroup(children: rows));
  if (scoped) group = SheenSkeletonScope(label: 'Loading', child: group);
  return host(
    SingleChildScrollView(child: group),
    direction: direction,
    textScale: textScale,
  );
}

void main() {
  test('a row shows its chevron by default', () {
    expect(const SheenListRow(title: 'A').chevron, SheenRowChevron.shown);
  });

  for (final dir in TextDirection.values) {
    for (final scale in [1.0, _largest]) {
      final name = '${dir.name}, text scale $scale';

      testWidgets('SheenRowChevron.none: a tappable row ends on its text, which takes the chevron\'s room ($name)', (
        t,
      ) async {
        var taps = 0;
        await t.pumpWidget(
          _rows(
            [
              SheenListRow(title: 'With a chevron', subtitle: 'Opens a page', onTap: () {}),
              SheenListRow(
                title: 'Without one',
                subtitle: 'A message',
                onTap: () => taps++,
                chevron: SheenRowChevron.none,
              ),
            ],
            direction: dir,
            textScale: scale,
          ),
        );
        expect(t.takeException(), isNull);
        expect(_chevron, findsOneWidget);
        Finder row(String title) => find.ancestor(of: find.text(title), matching: find.byType(SheenListRow));
        expect(find.descendant(of: row('Without one'), matching: _chevron), findsNothing);
        // the text column runs to the row's 14-point side padding, where a chevron row stops it at the chevron
        final text = t.getRect(find.ancestor(of: find.text('Without one'), matching: find.byType(Expanded)).first);
        final rowBox = t.getRect(row('Without one'));
        expect(dir == TextDirection.ltr ? rowBox.right - text.right : text.left - rowBox.left, 14);
        final other = t.getRect(find.ancestor(of: find.text('With a chevron'), matching: find.byType(Expanded)).first);
        expect(text.width, greaterThan(other.width));
        // still a button that taps
        await t.tap(find.text('Without one'));
        expect(taps, 1);
      });

      testWidgets('SheenRowChevron.none on a first-line row: the pill ends the title\'s line, no chevron after it '
          '($name)', (t) async {
        await t.pumpWidget(
          _rows(
            [
              SheenListRow(
                title: 'Leave approved',
                subtitle: 'Today',
                trailing: const SheenStatusPill(label: 'New'),
                trailingAlign: SheenRowTrailingAlign.firstLine,
                onTap: () {},
                chevron: SheenRowChevron.none,
              ),
            ],
            direction: dir,
            textScale: scale,
          ),
        );
        expect(t.takeException(), isNull);
        expect(_chevron, findsNothing);
        expect(find.byType(SheenStatusPill), findsOneWidget);
      });
    }
  }

  testWidgets('a screen reader hears the same button with or without the chevron', (t) async {
    final h = t.ensureSemantics();
    await t.pumpWidget(
      _rows([SheenListRow(title: 'Inbox', subtitle: '2 new', onTap: () {}, chevron: SheenRowChevron.none)]),
    );
    expect(t.getSemantics(find.text('Inbox')), isSemantics(label: 'Inbox, 2 new', isButton: true, hasTapAction: true));
    h.dispose();
  });

  testWidgets('inside a SheenSkeletonScope a row without a chevron keeps no room for one', (t) async {
    await t.pumpWidget(
      _rows([SheenListRow(title: 'Inbox', onTap: () {}, chevron: SheenRowChevron.none)], scoped: true),
    );
    expect(_chevron, findsNothing);
    expect(t.takeException(), isNull);
  });
}
