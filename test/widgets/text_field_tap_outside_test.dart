import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// A number pad and a notes keyboard have no key that closes them, so a tap anywhere outside the field does it, on every
/// platform and with a finger as with a mouse.
Widget _page(FocusNode node, {int? maxLines = 1, TextInputType? keyboard}) => host(
  Column(
    children: [
      Padding(
        padding: const EdgeInsets.all(20),
        child: SizedBox(
          width: 360,
          child: SheenTextField(label: 'Note', focusNode: node, maxLines: maxLines, keyboardType: keyboard),
        ),
      ),
      const SizedBox(key: Key('outside'), width: 360, height: 300),
    ],
  ),
);

void main() {
  for (final (name, lines, keyboard) in [('a notes field', null, null), ('a number field', 1, TextInputType.number)]) {
    testWidgets(
      '$name lets go of the keyboard when a finger taps outside it',
      (tester) async {
        final node = FocusNode();
        addTearDown(node.dispose);
        await tester.pumpWidget(_page(node, maxLines: lines, keyboard: keyboard));
        await tester.tap(find.byType(EditableText));
        await tester.pump();
        expect(node.hasFocus, isTrue);

        await tester.tap(find.byKey(const Key('outside')));
        await tester.pump();

        expect(node.hasFocus, isFalse);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );
  }
}
