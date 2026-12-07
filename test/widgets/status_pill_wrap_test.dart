import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// The largest text size of a phone's accessibility settings.
const _largest = 3.1;

const _label = 'Waiting for review';

/// The medium pill's label line: 13 points at a line height of 1.5, as sheen's web pages set their text (`.sheen`'s
/// `17px/1.5`). The text engine rounds a line's height to whole points.
const _line = 13 * 1.5;

Widget _pill({double? width}) {
  const pill = SheenStatusPill(label: _label, tone: SheenTone.success, size: SheenPillSize.medium);
  if (width == null) return const UnconstrainedBox(child: pill);
  return SizedBox(
    width: width,
    child: const Align(alignment: AlignmentDirectional.topStart, child: pill),
  );
}

/// The pill, its label's box and the space between the label and the pill's top and bottom edges.
({Rect pill, Rect label, double top, double bottom}) _measure(WidgetTester t) {
  final pill = t.getRect(find.byType(SheenStatusPill));
  final label = t.getRect(find.text(_label));
  return (pill: pill, label: label, top: label.top - pill.top, bottom: pill.bottom - label.bottom);
}

void main() {
  for (final direction in TextDirection.values) {
    group(direction.name, () {
      testWidgets('a one-line pill stays 26 high at the standard size, its 1.5 line centred', (t) async {
        await t.pumpWidget(host(_pill(), direction: direction));
        final m = _measure(t);
        expect(m.pill.height, 26);
        expect(m.label.height, closeTo(_line, .5));
        expect(m.top, moreOrLessEquals((26 - m.label.height) / 2));
        expect(m.bottom, moreOrLessEquals(m.top));
      });

      testWidgets('at the largest text a one-line pill grows as a whole: 26 times the text scale', (t) async {
        await t.pumpWidget(host(_pill(), direction: direction, textScale: _largest));
        final m = _measure(t);
        expect(m.pill.height, moreOrLessEquals(26 * _largest));
        expect(m.label.height, closeTo(_line * _largest, .5));
        expect(m.top, moreOrLessEquals(m.bottom));
        expect(m.top, greaterThan(0));
      });

      testWidgets('a wrapped pill keeps the one-line space above and below all its lines', (t) async {
        await t.pumpWidget(host(_pill(), direction: direction, textScale: _largest));
        final one = _measure(t);
        expect(one.label.height, closeTo(_line * _largest, .5), reason: 'a line of 1.5 times the text');
        expect(one.top, greaterThan(0), reason: 'room between the line and the edges');
        await t.pumpWidget(host(_pill(width: 265), direction: direction, textScale: _largest));
        expect(t.takeException(), isNull);
        final m = _measure(t);
        final lines = m.label.height / one.label.height;
        expect(lines, moreOrLessEquals(lines.roundToDouble()), reason: 'whole lines, each as high as the one line');
        expect(lines.round(), greaterThanOrEqualTo(2), reason: 'the label wraps');
        expect(m.top, moreOrLessEquals(one.top));
        expect(m.bottom, moreOrLessEquals(one.bottom));
        expect(m.label.left, greaterThanOrEqualTo(m.pill.left + 10));
        expect(m.label.right, lessThanOrEqualTo(m.pill.right - 10));
      });
    });
  }
}
