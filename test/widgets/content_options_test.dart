import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _faces = SizedBox(key: ValueKey('faces'), width: 29, height: 18);

void main() {
  group('SheenListRow.subtitleLeading', () {
    Widget row({Widget? lead, VoidCallback? onTap, String subtitle = 'Maria & Joy · AED 212.27 · ★ 5'}) => SizedBox(
      width: 361,
      child: SheenListRow(title: 'Home cleaning', subtitle: subtitle, subtitleLeading: lead, onTap: onTap),
    );

    testWidgets('sits at the start of the subtitle line, 4 before its text and centred on it', (t) async {
      await t.pumpWidget(host(row(lead: _faces)));
      final faces = t.getRect(find.byKey(const ValueKey('faces')));
      final text = t.getRect(find.text('Maria & Joy · AED 212.27 · ★ 5'));
      expect(text.left - faces.right, SheenSpace.xs);
      expect(faces.center.dy, moreOrLessEquals(text.center.dy, epsilon: .01));
      expect(faces.left, t.getRect(find.text('Home cleaning')).left);
    });

    testWidgets('it mirrors right to left', (t) async {
      await t.pumpWidget(host(row(lead: _faces), direction: TextDirection.rtl));
      final faces = t.getRect(find.byKey(const ValueKey('faces')));
      final text = t.getRect(find.text('Maria & Joy · AED 212.27 · ★ 5'));
      expect(faces.left - text.right, SheenSpace.xs);
    });

    testWidgets('with it a long subtitle keeps to one line and ends in an ellipsis', (t) async {
      final long = List.filled(12, 'Maria and 5 others').join(' · ');
      await t.pumpWidget(host(row(lead: _faces, subtitle: long)));
      final text = t.widget<Text>(find.text(long));
      expect(text.maxLines, 1);
      expect(text.overflow, TextOverflow.ellipsis);
    });

    testWidgets('without it the subtitle wraps as before', (t) async {
      await t.pumpWidget(host(row()));
      expect(t.widget<Text>(find.text('Maria & Joy · AED 212.27 · ★ 5')).maxLines, isNull);
    });

    testWidgets('a tappable row still reads its title and subtitle once', (t) async {
      final h = t.ensureSemantics();
      await t.pumpWidget(host(row(lead: _faces, onTap: () {})));
      expect(find.bySemanticsLabel('Home cleaning, Maria & Joy · AED 212.27 · ★ 5'), findsOneWidget);
      h.dispose();
    });
  });

  group('SheenDateRangePicker.firstDay', () {
    final today = DateTime(2026, 12, 5);
    Widget picker({DateTime? firstDay, DateTime? lastDay, required void Function(DateTime?, DateTime?) onChanged}) =>
        SizedBox(
          width: 360,
          child: SheenDateRangePicker(
            today: today,
            firstDay: firstDay,
            lastDay: lastDay,
            initialMonth: DateTime(2026, 11),
            weekdayLabels: const ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
            monthLabel: (m) => '${m.year}-${m.month}',
            onChanged: onChanged,
          ),
        );

    testWidgets('by default a past day cannot be picked', (t) async {
      DateTime? picked;
      await t.pumpWidget(host(picker(onChanged: (s, e) => picked = s)));
      await t.tap(find.text('10'));
      expect(picked, isNull);
    });

    testWidgets('with a first day in the past, past days back to it can be picked', (t) async {
      DateTime? picked;
      await t.pumpWidget(host(picker(firstDay: DateTime(2026, 6, 5), lastDay: today, onChanged: (s, e) => picked = s)));
      await t.tap(find.text('10'));
      expect(picked, DateTime(2026, 11, 10));
    });

    testWidgets('the arrows reach the first day\'s month and no further', (t) async {
      await t.pumpWidget(host(picker(firstDay: DateTime(2026, 10, 20), lastDay: today, onChanged: (_, _) {})));
      // the back arrow is the first button, at the start of the header
      final back = find.byType(SheenIconButton).first;
      await t.tap(back);
      await t.pump();
      expect(find.text('2026-10'), findsOneWidget);
      await t.tap(back);
      await t.pump();
      expect(find.text('2026-10'), findsOneWidget);
    });

    testWidgets('a day before the first day stays off in its month', (t) async {
      DateTime? picked;
      await t.pumpWidget(
        host(
          SizedBox(
            width: 360,
            child: SheenDateRangeCalendar(
              month: DateTime(2026, 10),
              today: today,
              firstDay: DateTime(2026, 10, 20),
              weekdayLabels: const ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
              onDay: (d) => picked = d,
            ),
          ),
        ),
      );
      await t.tap(find.text('19'));
      expect(picked, isNull);
      await t.tap(find.text('21'));
      expect(picked, DateTime(2026, 10, 21));
    });
  });

  group('SheenEmptyState.tone', () {
    Widget state(SheenTone? tone) => SizedBox(
      width: 360,
      child: SheenEmptyState(icon: SheenIcons.calendar, title: 'No visits yet', tone: tone),
    );

    Color disc(WidgetTester t) =>
        (t.widget<DecoratedBox>(find.byKey(const ValueKey('sheen-empty-disc'))).decoration as BoxDecoration).color!;

    Color glyph(WidgetTester t) => t.widget<SheenIcon>(find.byType(SheenIcon)).color!;

    testWidgets('without a tone the circle stays glass and the glyph secondary', (t) async {
      await t.pumpWidget(host(state(null)));
      expect(find.byType(SheenGlass), findsOneWidget);
      expect(find.byKey(const ValueKey('sheen-empty-disc')), findsNothing);
      expect(glyph(t), SheenColors.light().textSecondary);
    });

    testWidgets('info: a flat 72-point disc of the tonal fill and the glyph in the accent text, light and dark', (
      t,
    ) async {
      for (final b in Brightness.values) {
        await t.pumpWidget(host(state(SheenTone.info), brightness: b));
        final c = b == Brightness.light ? SheenColors.light() : SheenColors.dark();
        expect(find.byType(SheenGlass), findsNothing);
        expect(t.getSize(find.byKey(const ValueKey('sheen-empty-disc'))), const Size.square(72));
        expect(disc(t), c.fillTonalOnMuted, reason: '$b');
        expect(glyph(t), c.accentText, reason: '$b');
      }
    });

    testWidgets('danger: its colour at 14 % and a red glyph; warning at 16 %', (t) async {
      await t.pumpWidget(host(state(SheenTone.danger)));
      final c = SheenColors.light();
      expect(disc(t), c.danger.withValues(alpha: .14));
      expect(glyph(t), c.danger);
      await t.pumpWidget(host(state(SheenTone.warning)));
      expect(disc(t), c.warning.withValues(alpha: .16));
      expect(glyph(t), c.warning);
    });

    testWidgets('the compact form keeps its 52-point disc', (t) async {
      await t.pumpWidget(
        host(
          const SizedBox(
            width: 300,
            child: SheenEmptyState(icon: SheenIcons.search, title: 'No results', compact: true, tone: SheenTone.info),
          ),
        ),
      );
      expect(t.getSize(find.byKey(const ValueKey('sheen-empty-disc'))), const Size.square(52));
    });
  });

  group('SheenKeyValueCard.look', () {
    const rows = [SheenKeyValue('Payment', 'Card'), SheenKeyValue('Extra time', 'AED 33.58')];

    BoxDecoration line(WidgetTester t) =>
        t
                .widget<DecoratedBox>(
                  find
                      .descendant(
                        of: find.byType(SheenKeyValueCard),
                        matching: find.byWidgetPredicate(
                          (w) =>
                              w is DecoratedBox &&
                              w.decoration is BoxDecoration &&
                              (w.decoration as BoxDecoration).border != null,
                        ),
                      )
                      .first,
                )
                .decoration
            as BoxDecoration;

    testWidgets('standard, the default, keeps 26 corners, 14-point text, regular values and half-point lines', (
      t,
    ) async {
      await t.pumpWidget(host(const SizedBox(width: 361, child: SheenKeyValueCard(rows: rows))));
      expect(t.widget<SheenCard>(find.byType(SheenCard)).radius, 26);
      expect(t.widget<Text>(find.text('AED 33.58')).style!.fontSize, 14);
      expect(t.widget<Text>(find.text('AED 33.58')).style!.fontWeight, isNot(SheenWeight.semibold));
      expect((line(t).border! as Border).top.width, .5);
    });

    testWidgets('tight: 24 corners, 14 at the sides and 12 + 11 above the first row, 15-point text, semibold values', (
      t,
    ) async {
      await t.pumpWidget(
        // in a column, as on a page, the card takes its content's height
        host(
          const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 361,
                child: SheenKeyValueCard(rows: rows, look: SheenKeyValueLook.tight),
              ),
            ],
          ),
        ),
      );
      expect(t.widget<SheenCard>(find.byType(SheenCard)).radius, SheenRadius.card);
      final card = t.getRect(find.byType(SheenKeyValueCard));
      final label = t.getRect(find.text('Payment'));
      expect(label.left - card.left, 14);
      final row = t.getRect(find.byType(SheenPressable).first);
      expect(row.top - card.top, 12);
      expect(label.top - row.top, greaterThanOrEqualTo(11));
      final value = t.widget<Text>(find.text('AED 33.58')).style!;
      expect(value.fontSize, 15);
      expect(value.fontWeight, SheenWeight.semibold);
      expect(t.widget<Text>(find.text('Payment')).style!.fontWeight, isNot(SheenWeight.semibold));
      expect((line(t).border! as Border).top.width, 1);
      expect(card.bottom - t.getRect(find.byType(SheenPressable).last).bottom, 12);
    });
  });

  group('SheenStatusPill.size', () {
    testWidgets('small, the default, keeps the 12-point semibold pill at 14 %', (t) async {
      await t.pumpWidget(host(const SheenStatusPill(label: 'Rated', tone: SheenTone.success)));
      final style = t.widget<Text>(find.text('Rated')).style!;
      expect(style.fontSize, 12);
      expect(style.fontWeight, FontWeight.w600);
      final d =
          t
                  .widget<DecoratedBox>(
                    find.descendant(of: find.byType(SheenStatusPill), matching: find.byType(DecoratedBox)).first,
                  )
                  .decoration
              as ShapeDecoration;
      expect(d.color, SheenColors.light().success.withValues(alpha: .14));
    });

    testWidgets('medium: 26 high, 13-point bold, 10 at the sides, the tone at 16 %', (t) async {
      for (final b in Brightness.values) {
        await t.pumpWidget(
          host(
            const SheenStatusPill(label: 'Rated', tone: SheenTone.success, size: SheenPillSize.medium),
            brightness: b,
          ),
        );
        final c = b == Brightness.light ? SheenColors.light() : SheenColors.dark();
        expect(t.getSize(find.byType(SheenStatusPill)).height, 26);
        final style = t.widget<Text>(find.text('Rated')).style!;
        expect(style.fontSize, 13);
        expect(style.fontWeight, SheenWeight.bold);
        final pill = t.getRect(find.byType(SheenStatusPill));
        expect(t.getRect(find.text('Rated')).left - pill.left, 10);
        final d =
            t
                    .widget<DecoratedBox>(
                      find.descendant(of: find.byType(SheenStatusPill), matching: find.byType(DecoratedBox)).first,
                    )
                    .decoration
                as ShapeDecoration;
        expect(d.color, c.success.withValues(alpha: .16), reason: '$b');
      }
    });

    testWidgets('medium grows with a large text size instead of clipping its label', (t) async {
      await t.pumpWidget(host(const SheenStatusPill(label: 'Rated', size: SheenPillSize.medium), textScale: 3));
      expect(t.getSize(find.byType(SheenStatusPill)).height, greaterThan(26));
      expect(t.takeException(), isNull);
    });
  });
}
