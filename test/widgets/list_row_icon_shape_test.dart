import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

void main() {
  Future<(BoxDecoration, Size)> tile(WidgetTester t, {BoxShape? shape}) async {
    await t.pumpWidget(
      host(
        SizedBox(
          width: 360,
          child: SheenListGroup(
            children: [
              shape == null
                  ? const SheenListRow(title: 'Take 1 kit', icon: SheenIcons.check)
                  : SheenListRow(title: 'Take 1 kit', icon: SheenIcons.check, iconShape: shape),
            ],
          ),
        ),
      ),
    );
    final box = find.ancestor(of: find.byType(SheenIcon), matching: find.byType(Container)).first;
    return (t.widget<Container>(box).decoration! as BoxDecoration, t.getSize(box));
  }

  testWidgets('by default the glyph tile is a 30-point square with 8-point corners', (t) async {
    final (box, size) = await tile(t);
    expect(box.shape, BoxShape.rectangle);
    expect(box.borderRadius, BorderRadius.circular(8));
    expect(size, const Size(30, 30));
  });

  testWidgets('iconShape circle draws the tile round, the same 30 points across', (t) async {
    final (box, size) = await tile(t, shape: BoxShape.circle);
    expect(box.shape, BoxShape.circle);
    expect(box.borderRadius, isNull);
    expect(box.color, SheenColors.light().accent);
    expect(size, const Size(30, 30));
  });
}
