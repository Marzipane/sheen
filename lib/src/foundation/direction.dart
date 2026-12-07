import 'package:flutter/widgets.dart';

final _letter = RegExp(r'\p{L}', unicode: true);

/// The first and last isolate initiators of Unicode's bidi algorithm: LRI (U+2066), RLI (U+2067) and FSI (U+2068).
const int _firstIsolate = 0x2066, _lastIsolate = 0x2068;

/// PDI (U+2069), the end of an isolate.
const int _isolateEnd = 0x2069;

/// The left-to-right mark (LRM, U+200E) and the right-to-left mark (RLM, U+200F).
const int _leftToRightMark = 0x200E, _rightToLeftMark = 0x200F;

/// The direction [text] reads in, from its first letter outside bidi isolates: right to left for Hebrew and Arabic
/// scripts, left to right for any other; null when it has no such letter (the app's direction then applies).
///
/// For names as someone wrote them: an English hotel or cruise title in an Arabic app keeps its order ("9-day Greek
/// Isles", not "day Greek Isles-9") and is cut at its own end.
///
/// As rule P2 of Unicode's bidi algorithm (UAX #9) does for a paragraph, it skips the text inside a bidi isolate, from
/// LRI, RLI or FSI (U+2066 to U+2068) to its matching PDI (U+2069), nested isolates counted, or to the end of [text]
/// when none matches. So an Arabic line that isolates each Latin name (`'\u2068Maria\u2069 و \u2068Joy\u2069'`) reads
/// right to left, its first name at the right. A right-to-left mark (U+200F) counts as a right-to-left letter and a
/// left-to-right mark (U+200E) as a left-to-right one. A text whose letters all sit inside isolates gets null, as a
/// text with no letter.
///
/// {@category Foundation}
TextDirection? sheenTextDirectionOf(String? text) {
  var isolates = 0;
  for (final c in (text ?? '').runes) {
    if (c >= _firstIsolate && c <= _lastIsolate) {
      isolates++;
    } else if (c == _isolateEnd) {
      // a PDI with no isolate open is skipped
      if (isolates > 0) isolates--;
    } else if (isolates > 0) {
      continue;
    } else if (c == _rightToLeftMark ||
        (c >= 0x0590 && c <= 0x08FF) ||
        (c >= 0xFB1D && c <= 0xFDFF) ||
        (c >= 0xFE70 && c <= 0xFEFF)) {
      return TextDirection.rtl;
    } else if (c == _leftToRightMark || _letter.hasMatch(String.fromCharCode(c))) {
      return TextDirection.ltr;
    }
  }
  return null;
}
