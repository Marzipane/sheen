import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// Two Latin names joined by the Arabic "and", each name in a bidi isolate (U+2068 to U+2069), as an app isolates the
/// names it sets in a translated line.
const _team = '\u2068Maria\u2069 و \u2068Joy\u2069';

/// Two Arabic names joined by "and", each in an isolate.
const _arabicTeam = '\u2068سارة\u2069 and \u2068علي\u2069';

/// Where [part] of the value [text] draws on the screen.
Rect _rectOf(WidgetTester t, String text, String part) {
  final paragraph = t.renderObject<RenderParagraph>(find.text(text));
  final start = text.indexOf(part);
  final boxes = paragraph.getBoxesForSelection(TextSelection(baseOffset: start, extentOffset: start + part.length));
  final local = boxes.map((b) => b.toRect()).reduce((a, b) => a.expandToInclude(b));
  return local.shift(paragraph.localToGlobal(Offset.zero));
}

Widget _card(String label, String value) =>
    SizedBox(width: 360, child: SheenKeyValueCard(rows: [SheenKeyValue(label, value)]));

void main() {
  testWidgets('a value that isolates each Latin name reads right to left in an Arabic page, its first name at the '
      'right', (t) async {
    await t.pumpWidget(host(_card('الفريق', _team), direction: TextDirection.rtl));
    expect(t.widget<Text>(find.text(_team)).textDirection, TextDirection.rtl);
    expect(_rectOf(t, _team, 'Maria').left, greaterThan(_rectOf(t, _team, 'Joy').right));
    // the value keeps to the value side, the left in an Arabic page
    expect(_rectOf(t, _team, 'Joy').left, lessThan(t.getRect(find.text('الفريق')).left));
  });

  testWidgets('a value that isolates each Arabic name reads left to right in an English page, its first name at the '
      'left', (t) async {
    await t.pumpWidget(host(_card('Team', _arabicTeam)));
    expect(t.widget<Text>(find.text(_arabicTeam)).textDirection, TextDirection.ltr);
    expect(_rectOf(t, _arabicTeam, 'سارة').right, lessThan(_rectOf(t, _arabicTeam, 'علي').left));
  });
}
