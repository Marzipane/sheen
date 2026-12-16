import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

const _hint = 'e.g. my father, Ahmed';

/// A form's one-line field, as a booking step asks who the care is for, [width] wide.
Widget _field(
  SheenFieldLook look, {
  double width = 361,
  String? placeholder = _hint,
  TextEditingController? controller,
}) => SingleChildScrollView(
  child: SizedBox(
    width: width,
    child: SheenTextField(look: look, label: 'Who is the care for?', placeholder: placeholder, controller: controller),
  ),
);

void main() {
  setUpAll(loadPhoneFonts);

  for (final look in SheenFieldLook.values) {
    testWidgets('${look.name}: at the largest text a hint too long for one line wraps, whole, and the field grows', (
      t,
    ) async {
      await t.pumpWidget(host(_field(look), textScale: largestTextScale, theme: phoneFontTheme));
      expect(t.takeException(), isNull);
      final hint = t.renderObject<RenderParagraph>(find.text(_hint));
      expect(hint.didExceedMaxLines, isFalse, reason: 'the hint was cut');
      expect(hint.size.height, greaterThan(hint.preferredLineHeight * 1.5), reason: 'the hint kept one line');
      expect(t.getRect(find.text(_hint)).bottom, lessThanOrEqualTo(t.getRect(find.byType(SheenTextField)).bottom));
    });

    testWidgets('${look.name}: at a larger text size a typed field is as tall as its text, not its wrapped hint', (
      t,
    ) async {
      final typed = TextEditingController(text: 'Ahmed');
      addTearDown(typed.dispose);
      await t.pumpWidget(
        host(_field(look, width: 200, placeholder: null, controller: typed), textScale: 2.0, theme: phoneFontTheme),
      );
      final withoutHint = t.getSize(find.byType(SheenTextField)).height;

      final empty = TextEditingController();
      addTearDown(empty.dispose);
      await t.pumpWidget(host(_field(look, width: 200, controller: empty), textScale: 2.0, theme: phoneFontTheme));
      expect(t.renderObject<RenderParagraph>(find.text(_hint)).didExceedMaxLines, isFalse, reason: 'the hint was cut');
      expect(t.getSize(find.byType(SheenTextField)).height, greaterThan(withoutHint), reason: 'empty, the hint wraps');

      empty.text = 'Ahmed';
      await t.pumpAndSettle();
      expect(t.getSize(find.byType(SheenTextField)).height, withoutHint);
    });

    testWidgets('${look.name}: at the usual text size the hint keeps its one line', (t) async {
      await t.pumpWidget(host(_field(look), theme: phoneFontTheme));
      final hint = t.renderObject<RenderParagraph>(find.text(_hint));
      expect(hint.size.height, lessThan(hint.preferredLineHeight * 1.5));
      expect(t.widget<Text>(find.text(_hint)).maxLines, 1);
    });
  }
}
