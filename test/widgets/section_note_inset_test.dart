import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _text = 'Prices include tax. The final price shows before you pay.';

// sheen's web pages set a note under a group as `.t-foot.o-muted.o-txt`: no margin and no padding, flush with the
// cards beside it, the page's gap between blocks above it (16 on a page, 12 in a sheet)
void main() {
  for (final dir in TextDirection.values) {
    testWidgets('a note keeps no room of its own: its text fills its column from the top ($dir)', (t) async {
      await t.pumpWidget(host(const SizedBox(width: 343, child: SheenSectionNote(_text)), direction: dir));
      final text = t.getRect(find.text(_text));
      expect(text, t.getRect(find.byType(SheenSectionNote)));
      // more than one line, the lines starting at the column's start edge (a space that ends a wrapped line hangs past
      // the line's end, unseen, so spaces are left out)
      final paragraph = t.renderObject<RenderParagraph>(find.text(_text));
      final boxes = [
        for (var i = 0; i < _text.length; i++)
          if (_text[i] != ' ') ...paragraph.getBoxesForSelection(TextSelection(baseOffset: i, extentOffset: i + 1)),
      ];
      expect(boxes.map((b) => b.top).toSet().length, greaterThan(1));
      final start = dir == TextDirection.ltr
          ? boxes.map((b) => b.left).reduce((a, b) => a < b ? a : b)
          : text.width - boxes.map((b) => b.right).reduce((a, b) => a > b ? a : b);
      expect(start, moreOrLessEquals(0, epsilon: .01));
    });

    testWidgets('under a group, on a page that sets 16 between blocks, the note sits 16 under it, flush ($dir)', (
      t,
    ) async {
      await t.pumpWidget(
        host(
          const SizedBox(
            width: 343,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SheenListGroup(children: [SheenListRow(title: 'Cash')]),
                SizedBox(height: SheenSpace.l),
                SheenSectionNote(_text),
              ],
            ),
          ),
          direction: dir,
        ),
      );
      final group = t.getRect(find.byType(SheenListGroup));
      final note = t.getRect(find.text(_text));
      expect(note.top - group.bottom, SheenSpace.l);
      expect(note.left, group.left);
      expect(note.right, group.right);
    });
  }

  testWidgets('inside a SheenSkeletonScope the note is one block as wide as its column', (t) async {
    await t.pumpWidget(
      host(
        const SheenSkeletonScope(
          label: 'Loading',
          child: SizedBox(width: 343, child: SheenSectionNote(_text)),
        ),
      ),
    );
    final block = find.ancestor(of: find.text(_text), matching: find.byKey(const ValueKey('sheen-skeleton-block')));
    expect(t.getRect(block.first), t.getRect(find.byType(SheenSectionNote)));
  });
}
