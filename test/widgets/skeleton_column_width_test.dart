import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _block = ValueKey('sheen-skeleton-block');

/// The skeleton block standing for the widget [of] finds: the nearest block above it.
Finder _blockOf(Finder of) => find.ancestor(of: of, matching: find.byKey(_block)).first;

/// The width of [text] on one line, as wide as its letters.
double _textWidth(WidgetTester t, String text) =>
    t.renderObject<RenderParagraph>(find.text(text)).getMaxIntrinsicWidth(double.infinity);

Widget _scoped(Widget child) => host(SheenSkeletonScope(label: 'Loading', child: child));

// What the docs of SheenSkeletonScope and SheenActionBanner say: a short section note and a short banner message
// become one block as wide as their column, not as their text.
void main() {
  testWidgets('a short section note is a block as wide as its column', (t) async {
    await t.pumpWidget(_scoped(const SizedBox(width: 300, child: SheenSectionNote('Free'))));
    final text = _textWidth(t, 'Free');
    final block = t.getRect(_blockOf(find.text('Free')));
    expect(block.width, 300, reason: 'the note\'s whole column: it keeps no room at its sides');
    expect(block.width, greaterThan(text));
  });

  testWidgets('a short banner message is a block as wide as its column', (t) async {
    await t.pumpWidget(
      _scoped(
        const SizedBox(
          width: 360,
          child: SheenActionBanner(icon: SheenIcons.clock, title: 'Prices changed', message: 'Less today.'),
        ),
      ),
    );
    final message = t.getRect(_blockOf(find.text('Less today.')));
    final title = t.getRect(_blockOf(find.text('Prices changed')));
    expect(message.width, greaterThan(_textWidth(t, 'Less today.')));
    expect(message.left, title.left, reason: 'the column starts where the title does');
    expect(message.width, greaterThan(title.width), reason: 'the title keeps its own size; the message the column');
  });
}
