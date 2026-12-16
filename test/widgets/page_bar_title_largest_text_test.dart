import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// The bar's band at the top of a page with no safe area: [SheenPage.barTop] down, one tap target high.
Rect _band(WidgetTester t) => Rect.fromLTWH(0, SheenPage.barTop, t.view.physicalSize.width, SheenSpace.hit);

/// Where [text]'s lines paint: its box can be squeezed shorter than its lines, which then paint past it, centred on it.
Rect _lines(WidgetTester t, Finder text) {
  final paragraph = t.renderObject<RenderParagraph>(find.descendant(of: text, matching: find.byType(RichText)).first);
  final box = t.getRect(text);
  final height = paragraph.getMaxIntrinsicHeight(box.width);
  return Rect.fromCenter(center: box.center, width: box.width, height: height);
}

void main() {
  for (final scale in [1.0, largestTextScale]) {
    testWidgets('at text scale $scale the faded title of a scrolled page fits the bar and its scroll edge', (t) async {
      await t.pumpWidget(
        host(
          const SheenPage(title: 'Account', children: [SizedBox(height: 3000)]),
          textScale: scale,
        ),
      );
      await t.drag(find.byType(Scrollable).first, const Offset(0, -1500));
      await t.pumpAndSettle();
      final title = _lines(t, find.byKey(const ValueKey('sheen-page-title')));
      final band = _band(t);
      expect(title.height, lessThanOrEqualTo(SheenSpace.hit), reason: 'the line is taller than the bar');
      expect(title.top, greaterThanOrEqualTo(band.top));
      expect(title.bottom, lessThanOrEqualTo(band.bottom));
      expect(title.bottom, lessThanOrEqualTo(t.getRect(find.byType(SheenScrollEdge).first).bottom));
    });

    testWidgets('at text scale $scale a bar title and its detail fit the bar', (t) async {
      await t.pumpWidget(
        host(
          const SheenPage(title: 'Delivery address', barTitle: 'Checkout', barDetail: 'Step 2 of 4', children: []),
          textScale: scale,
        ),
      );
      final band = _band(t);
      for (final text in ['Checkout', 'Step 2 of 4']) {
        final line = _lines(t, find.text(text));
        expect(line.top, greaterThanOrEqualTo(band.top), reason: text);
        expect(line.bottom, lessThanOrEqualTo(band.bottom), reason: text);
      }
    });
  }
}
