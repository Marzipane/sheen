import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

void main() {
  group('SheenCardInset.regular', () {
    test('is 16 all round', () {
      expect(SheenCardInset.regular, const EdgeInsets.all(16));
      expect(SheenCardInset.regular, const EdgeInsets.all(SheenSpace.l));
    });

    for (final direction in TextDirection.values) {
      testWidgets('a SheenCard with it sets its content 16 in from every edge (${direction.name})', (t) async {
        const content = ValueKey('content');
        await t.pumpWidget(
          host(
            const SizedBox(
              width: 300,
              child: SheenCard(
                padding: SheenCardInset.regular,
                child: SizedBox(key: content, height: 40, width: double.infinity),
              ),
            ),
            direction: direction,
          ),
        );
        final card = t.getRect(find.byType(SheenCard)), inner = t.getRect(find.byKey(content));
        expect(inner.left - card.left, 16);
        expect(card.right - inner.right, 16);
        expect(inner.top - card.top, 16);
        expect(card.bottom - inner.bottom, 16);
      });
    }
  });
}
