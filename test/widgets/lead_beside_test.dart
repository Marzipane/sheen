import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// A 40-point square, as an avatar.
const _lead = SizedBox.square(key: ValueKey('lead'), dimension: 40);

Widget _beside(String text, {double width = 300}) => SizedBox(
  width: width,
  child: SheenLeadBeside(
    lead: _lead,
    gap: 12,
    child: Text(text, key: const ValueKey('text')),
  ),
);

Rect _rectOf(WidgetTester t, String key) => t.getRect(find.byKey(ValueKey(key)));

void main() {
  testWidgets('words that fit beside the lead: the lead at the start, the text 12 after it, both centred on one line', (
    t,
  ) async {
    await t.pumpWidget(host(Align(alignment: Alignment.topLeft, child: _beside('Mona Test'))));
    final lead = _rectOf(t, 'lead');
    final text = _rectOf(t, 'text');
    expect(lead.left, 0);
    expect(text.left, lead.right + 12);
    expect(text.center.dy, moreOrLessEquals(lead.center.dy));
  });

  testWidgets('a least height from its parent: both parts centred in it', (t) async {
    await t.pumpWidget(
      host(
        Align(
          alignment: Alignment.topLeft,
          child: ConstrainedBox(constraints: const BoxConstraints(minHeight: 100), child: _beside('Mona Test')),
        ),
      ),
    );
    expect(t.getSize(find.byType(SheenLeadBeside)).height, 100);
    expect(_rectOf(t, 'lead').center.dy, 50);
    expect(_rectOf(t, 'text').center.dy, 50);
  });

  testWidgets('right to left the lead sits on the right and the text 12 before it', (t) async {
    await t.pumpWidget(
      host(
        Align(alignment: Alignment.topLeft, child: _beside('Mona Test')),
        direction: TextDirection.rtl,
      ),
    );
    final lead = _rectOf(t, 'lead');
    final text = _rectOf(t, 'text');
    expect(lead.right, 300);
    expect(text.right, lead.left - 12);
  });

  testWidgets('a word that would not fit beside the lead: the lead goes above, and the text takes the whole width', (
    t,
  ) async {
    // the test font sets each glyph as a square of its size: 18 letters of 17 points do not fit 300 - 40 - 12 = 248
    await t.pumpWidget(host(Align(alignment: Alignment.topLeft, child: _beside('Abcdefghijklmnopqr and'))));
    final lead = _rectOf(t, 'lead');
    final text = _rectOf(t, 'text');
    expect(lead.topLeft, Offset.zero);
    expect(text.left, 0);
    expect(text.top, lead.bottom + 12);
    expect(t.getSize(find.byType(SheenLeadBeside)).height, text.bottom);
  });

  testWidgets('it answers intrinsic sizes as it lays out, so an IntrinsicHeight around it works', (t) async {
    await t.pumpWidget(host(Align(alignment: Alignment.topLeft, child: _beside('Abcdefghijklmnopqr and'))));
    final box = t.renderObject<RenderBox>(find.byType(SheenLeadBeside));
    expect(box.getMinIntrinsicHeight(300), box.size.height);
    expect(box.getMaxIntrinsicHeight(300), box.size.height);
    // the longest word, wider than the lead
    final word = t.renderObject<RenderBox>(find.byKey(const ValueKey('text'))).getMinIntrinsicWidth(double.infinity);
    expect(box.getMinIntrinsicWidth(double.infinity), word);
    await t.pumpWidget(host(IntrinsicHeight(child: _beside('Abcdefghijklmnopqr and'))));
    expect(t.takeException(), isNull);
  });

  for (final words in ['Mona Test', 'Abcdefghijklmnopqr and']) {
    testWidgets('it gives its child\'s baseline, so a Row on the baseline lines its text up ("$words")', (t) async {
      await t.pumpWidget(
        host(
          Align(
            alignment: Alignment.topLeft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                const Text('Big', key: ValueKey('big'), style: TextStyle(fontSize: 40)),
                _beside(words),
              ],
            ),
          ),
        ),
      );
      double baselineOf(String key) {
        final box = t.renderObject<RenderBox>(find.byKey(ValueKey(key)));
        return box.localToGlobal(Offset.zero).dy + box.getDryBaseline(box.constraints, TextBaseline.alphabetic)!;
      }

      expect(baselineOf('text'), moreOrLessEquals(baselineOf('big')));
    });
  }

  group('the phone\'s fonts at its largest text size', () {
    setUpAll(loadPhoneFonts);

    testWidgets('an email beside an avatar goes under it, at the full width of a 361 card', (t) async {
      await t.pumpWidget(
        host(
          const Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 361,
              child: SheenLeadBeside(
                lead: SheenAvatar(name: 'Mona Test'),
                gap: SheenSpace.m,
                child: Text('mona.test@example.com', key: ValueKey('text')),
              ),
            ),
          ),
          textScale: largestTextScale,
          theme: phoneFontTheme,
        ),
      );
      expect(t.takeException(), isNull);
      final avatar = t.getRect(find.byType(SheenAvatar));
      final text = _rectOf(t, 'text');
      expect(text.left, avatar.left);
      expect(text.top, greaterThanOrEqualTo(avatar.bottom));
      expect(text.width, lessThanOrEqualTo(361));
    });
  });
}
