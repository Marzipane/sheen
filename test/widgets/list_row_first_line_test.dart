import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _sub = 'Monday, 3 items, from the shared folder of the team';

Widget row({
  SheenRowTrailingAlign align = SheenRowTrailingAlign.firstLine,
  String title = 'Weekly report',
  String? value,
  Widget? trailing = const SheenStatusPill(label: 'Ready', tone: SheenTone.success),
  VoidCallback? onTap,
  SheenRowDensity density = SheenRowDensity.compact,
}) => SheenListRow(
  title: title,
  subtitle: _sub,
  icon: SheenIcons.document,
  value: value,
  trailing: trailing,
  onTap: onTap,
  density: density,
  trailingAlign: align,
);

Finder _chevron() => find.byWidgetPredicate((w) => w is SheenIcon && w.name == SheenIcons.chevron);

Finder _tile() => find
    .ancestor(
      of: find.byWidgetPredicate((w) => w is SheenIcon && w.name == SheenIcons.document),
      matching: find.byType(Container),
    )
    .first;

void main() {
  testWidgets('center, the default, keeps the pill centred on the row and drops the chevron', (t) async {
    await t.pumpWidget(
      host(
        SizedBox(
          width: 360,
          child: row(align: SheenRowTrailingAlign.center, onTap: () {}),
        ),
      ),
    );
    final r = t.getRect(find.byType(SheenListRow));
    expect(t.getRect(find.byType(SheenStatusPill)).center.dy, moreOrLessEquals(r.center.dy));
    expect(_chevron(), findsNothing);
  });

  testWidgets('firstLine: the pill ends the title\'s line, the subtitle runs under both, the chevron follows', (
    t,
  ) async {
    await t.pumpWidget(host(SizedBox(width: 360, child: row(onTap: () {}))));
    final r = t.getRect(find.byType(SheenListRow));
    final title = t.getRect(find.text('Weekly report'));
    final pill = t.getRect(find.byType(SheenStatusPill));
    final sub = t.getRect(find.text(_sub));
    final chevron = t.getRect(_chevron());
    expect(pill.center.dy, moreOrLessEquals(title.center.dy), reason: 'the pill sits on the title\'s line');
    expect(pill.left - title.right, 12);
    expect(sub.top - (title.bottom > pill.bottom ? title.bottom : pill.bottom), moreOrLessEquals(2));
    expect(sub.left, title.left);
    expect(sub.right, greaterThan(pill.left), reason: 'the subtitle runs under the pill');
    expect(chevron.left - pill.right, 12);
    expect(chevron.center.dy, moreOrLessEquals(r.center.dy), reason: 'the chevron stays centred on the row');
    expect(t.getRect(_tile()).center.dy, moreOrLessEquals(r.center.dy), reason: 'so does the tile');
  });

  testWidgets('firstLine: a value ends the title\'s line the same way', (t) async {
    await t.pumpWidget(
      host(
        SizedBox(
          width: 360,
          child: row(value: '12', trailing: null, onTap: () {}),
        ),
      ),
    );
    final title = t.getRect(find.text('Weekly report'));
    final value = t.getRect(find.text('12'));
    expect(value.center.dy, moreOrLessEquals(title.center.dy));
    expect(value.left - title.right, 12);
    expect(t.getRect(_chevron()).left - value.right, 12);
  });

  testWidgets('firstLine: 12 between the parts at either density', (t) async {
    for (final density in SheenRowDensity.values) {
      await t.pumpWidget(
        host(
          SizedBox(
            width: 360,
            child: row(density: density, onTap: () {}),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(t.getRect(find.text('Weekly report')).left - t.getRect(_tile()).right, 12, reason: '$density');
      expect(t.getRect(_chevron()).left - t.getRect(find.byType(SheenStatusPill)).right, 12, reason: '$density');
    }
  });

  testWidgets('firstLine: a static row has no chevron', (t) async {
    await t.pumpWidget(host(SizedBox(width: 360, child: row())));
    expect(_chevron(), findsNothing);
    final r = t.getRect(find.byType(SheenListRow));
    expect(t.getRect(find.byType(SheenStatusPill)).right, r.right - 14);
  });

  testWidgets('firstLine mirrors right to left', (t) async {
    await t.pumpWidget(
      host(
        SizedBox(width: 360, child: row(onTap: () {})),
        direction: TextDirection.rtl,
      ),
    );
    final title = t.getRect(find.text('Weekly report'));
    final pill = t.getRect(find.byType(SheenStatusPill));
    final chevron = t.getRect(_chevron());
    expect(title.left - pill.right, 12);
    expect(pill.left - chevron.right, 12);
    expect(t.getRect(_tile()).right, t.getRect(find.byType(SheenListRow)).right - 14);
  });

  testWidgets('a tappable firstLine row reads its title, subtitle and value once', (t) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(
      host(
        SizedBox(
          width: 360,
          child: row(value: '12', trailing: null, onTap: () {}),
        ),
      ),
    );
    expect(t.getSemantics(find.byType(SheenPressable)).label, 'Weekly report, $_sub, 12');
    handle.dispose();
  });

  group('narrow lists', () {
    Widget group(double width) => SizedBox(
      width: width,
      child: SheenListGroup(
        children: [
          row(onTap: () {}),
          row(title: 'Monthly report', trailing: null, value: '12', onTap: () {}),
        ],
      ),
    );

    void expectUnder(WidgetTester t, {required String reason}) {
      final sub = t.getRect(find.text(_sub).first);
      final pill = t.getRect(find.byType(SheenStatusPill));
      expect(pill.top - sub.bottom, 5, reason: reason);
      expect(pill.left, t.getRect(find.text('Weekly report')).left, reason: reason);
      final secondSub = t.getRect(find.text(_sub).last);
      final value = t.getRect(find.text('12'));
      expect(value.top - secondSub.bottom, 5, reason: reason);
      expect(value.left, t.getRect(find.text('Monthly report')).left, reason: reason);
      // the chevrons stay at the end
      final rowRight = t.getRect(find.byType(SheenListRow).first).right;
      expect(t.getRect(_chevron().first).right, rowRight - 14, reason: reason);
    }

    testWidgets('under 18 times the text size every row moves its pill or value under its text', (t) async {
      // 18 × 17 = 306: a 300-point list is narrow at the standard text size
      await t.pumpWidget(host(group(300)));
      expectUnder(t, reason: '300 wide');
    });

    testWidgets('the largest text makes a phone-wide list narrow', (t) async {
      await t.pumpWidget(host(group(361)));
      expect(
        t.getRect(find.byType(SheenStatusPill)).center.dy,
        moreOrLessEquals(t.getRect(find.text('Weekly report')).center.dy),
        reason: 'at the standard size a 361-point list keeps the pill on the title\'s line',
      );
      // 18 × 17 × 1.35 = 413
      await t.pumpWidget(host(group(361), textScale: 1.35));
      expectUnder(t, reason: '361 wide at 1.35');
    });

    testWidgets('the group decides for its rows: the 2 points of its sides do not count', (t) async {
      // the rows are 304 wide in a 308-point group: 308 is not under 306, so the rows keep the title's line
      await t.pumpWidget(host(group(308)));
      expect(
        t.getRect(find.byType(SheenStatusPill)).center.dy,
        moreOrLessEquals(t.getRect(find.text('Weekly report')).center.dy),
      );
    });

    testWidgets('right to left the moved pill starts at the right', (t) async {
      await t.pumpWidget(host(group(300), direction: TextDirection.rtl));
      expect(t.getRect(find.byType(SheenStatusPill)).right, t.getRect(find.text('Weekly report')).right);
    });

    testWidgets('a row outside a group measures its own width', (t) async {
      await t.pumpWidget(host(SizedBox(width: 300, child: row(onTap: () {}))));
      expect(t.getRect(find.byType(SheenStatusPill)).top - t.getRect(find.text(_sub)).bottom, 5);
    });

    testWidgets('center rows keep their place in a narrow list', (t) async {
      await t.pumpWidget(
        host(
          SizedBox(
            width: 300,
            child: SheenListGroup(children: [row(align: SheenRowTrailingAlign.center)]),
          ),
        ),
      );
      final r = t.getRect(find.byType(SheenListRow));
      expect(t.getRect(find.byType(SheenStatusPill)).center.dy, moreOrLessEquals(r.center.dy));
    });
  });
}
