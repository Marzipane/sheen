import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _remove = ValueKey('sheen-filter-tag-remove');

Finder get _drawn => find.descendant(of: find.byType(SheenFilterTag), matching: find.byType(Container)).first;

void main() {
  group('SheenFilterTag.tapTargetSize', () {
    testWidgets('shrink-wrapped by default: the tag lays out at the 30 it draws', (t) async {
      await t.pumpWidget(host(SheenFilterTag(label: 'Maria', removeLabel: 'Remove this filter', onRemove: () {})));
      expect(t.widget<SheenFilterTag>(find.byType(SheenFilterTag)).tapTargetSize, SheenTapTargetSize.shrinkWrap);
      expect(t.getSize(find.byType(SheenFilterTag)).height, 30);
      expect(t.getRect(find.byType(SheenFilterTag)), t.getRect(_drawn));
    });

    for (final direction in TextDirection.values) {
      testWidgets('the tap area is the tag\'s end, 28 by 30, and leaves the label alone ($direction)', (t) async {
        var removed = 0;
        await t.pumpWidget(
          host(
            SheenFilterTag(label: 'Maria', removeLabel: 'Remove this filter', onRemove: () => removed++),
            direction: direction,
          ),
        );
        final drawn = t.getRect(_drawn);
        final area = t.getRect(find.byKey(_remove));
        final label = t.getRect(find.text('Maria'));
        // the 22 button, the 2 before it and the 4 after it, the tag's full height
        expect(area.size, const Size(28, 30));
        expect(area.top, drawn.top);
        expect(area.bottom, drawn.bottom);
        if (direction == TextDirection.ltr) {
          expect(area.right, drawn.right);
          expect(area.left, label.right);
        } else {
          expect(area.left, drawn.left);
          expect(area.right, label.left);
        }
        // the drawn button and its glyph stay where 0.6.16 drew them
        final glyph = t.getRect(find.descendant(of: find.byKey(_remove), matching: find.byType(SheenIcon)));
        final buttonCentre = direction == TextDirection.ltr
            ? drawn.right - SheenSpace.xs - 11
            : drawn.left + SheenSpace.xs + 11;
        expect(glyph.center.dx, moreOrLessEquals(buttonCentre, epsilon: .01));
        expect(glyph.center.dy, moreOrLessEquals(drawn.center.dy, epsilon: .01));
        // the area's corners remove the filter; the label's last points do not
        await t.tapAt(area.topLeft + const Offset(1, 1));
        await t.tapAt(area.bottomRight - const Offset(1, 1));
        expect(removed, 2);
        final labelEnd = direction == TextDirection.ltr ? label.centerRight - const Offset(2, 0) : label.centerLeft;
        await t.tapAt(direction == TextDirection.ltr ? labelEnd : labelEnd + const Offset(2, 0));
        expect(removed, 2);
      });
    }

    testWidgets('a wrapped row of tags keeps the 30-point lines and 6 between them', (t) async {
      await t.pumpWidget(
        host(
          SizedBox(
            width: 200,
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final name in ['Maria', 'Joy', 'Home cleaning', 'Deep clean'])
                  SheenFilterTag(label: name, removeLabel: 'Remove this filter', onRemove: () {}),
              ],
            ),
          ),
        ),
      );
      final wrap = t.getSize(find.byType(Wrap));
      final lines =
          t.getRect(find.byType(SheenFilterTag).last).bottom - t.getRect(find.byType(SheenFilterTag).first).top;
      expect(lines, wrap.height);
      expect((wrap.height + 6) % 36, 0, reason: 'each line is 30 high, 6 apart');
      expect(wrap.height, greaterThan(30));
    });

    testWidgets('padded keeps 0.6.16\'s box: 44 high, a 44 × 44 tap area at the end', (t) async {
      await t.pumpWidget(
        host(
          SheenFilterTag(
            label: 'Maria',
            removeLabel: 'Remove this filter',
            onRemove: () {},
            tapTargetSize: SheenTapTargetSize.padded,
          ),
        ),
      );
      expect(t.getSize(find.byType(SheenFilterTag)).height, SheenSpace.hit);
      expect(t.getSize(_drawn).height, 30);
      expect(t.getSize(find.byKey(_remove)), const Size.square(SheenSpace.hit));
    });

    testWidgets('the tag draws the same in both sizes', (t) async {
      Future<Rect> drawnFor(SheenTapTargetSize size) async {
        await t.pumpWidget(
          host(SheenFilterTag(label: 'Maria', removeLabel: 'Remove this filter', onRemove: () {}, tapTargetSize: size)),
        );
        return t.getRect(_drawn).shift(-t.getRect(find.byType(SheenFilterTag)).topLeft);
      }

      final wrapped = await drawnFor(SheenTapTargetSize.shrinkWrap);
      final padded = await drawnFor(SheenTapTargetSize.padded);
      expect(wrapped.size, padded.size);
      expect(padded.top - wrapped.top, (SheenSpace.hit - 30) / 2);
    });
  });
}
