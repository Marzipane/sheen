import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

// the bidi isolates and marks of Unicode's bidi algorithm (UAX #9)
const _lri = '\u2066', _rli = '\u2067', _fsi = '\u2068', _pdi = '\u2069', _lrm = '\u200E', _rlm = '\u200F';

void main() {
  test('a text reads in the direction of its first letter; none when it has no letter', () {
    expect(sheenTextDirectionOf('9-day Greek Isles'), TextDirection.ltr);
    expect(sheenTextDirectionOf('«Atlantis»'), TextDirection.ltr);
    expect(sheenTextDirectionOf('٣ ليالٍ في دبي'), TextDirection.rtl);
    expect(sheenTextDirectionOf('שלום'), TextDirection.rtl);
    expect(sheenTextDirectionOf('Готель'), TextDirection.ltr);
    expect(sheenTextDirectionOf('2027 · 18,930'), isNull);
    expect(sheenTextDirectionOf(null), isNull);
  });

  group('isolates (UAX #9, rule P2)', () {
    test('an Arabic line that isolates each Latin name reads right to left, from its first letter outside them', () {
      expect(sheenTextDirectionOf('${_fsi}Maria$_pdi و ${_fsi}Joy$_pdi'), TextDirection.rtl);
      expect(sheenTextDirectionOf('${_lri}Maria$_pdi و ${_lri}Joy$_pdi'), TextDirection.rtl);
      // and an English line that isolates Arabic names reads left to right
      expect(sheenTextDirectionOf('$_fsiسارة$_pdi and $_rliعلي$_pdi'), TextDirection.ltr);
    });

    test('nested isolates count: the text up to the outer isolate\'s own end is skipped', () {
      expect(sheenTextDirectionOf('$_fsi${_fsi}Maria$_pdi Lee$_pdi و Joy'), TextDirection.rtl);
      expect(sheenTextDirectionOf('$_rli$_lriسارة$_pdi علي$_pdi and Joy'), TextDirection.ltr);
    });

    test('an isolate with no end skips to the end of the text; an end with no isolate is skipped over', () {
      expect(sheenTextDirectionOf('${_fsi}Maria و Joy'), isNull);
      expect(sheenTextDirectionOf('و ${_fsi}Maria'), TextDirection.rtl);
      expect(sheenTextDirectionOf('${_pdi}Maria و Joy'), TextDirection.ltr);
      expect(sheenTextDirectionOf('$_fsi${_fsi}Maria$_pdi و Joy'), isNull);
    });

    test('a text whose letters all sit inside isolates has no direction', () {
      expect(sheenTextDirectionOf('${_fsi}Maria$_pdi · ${_fsi}Joy$_pdi'), isNull);
      expect(sheenTextDirectionOf('$_rliسارة$_pdi 12'), isNull);
      expect(sheenTextDirectionOf('$_fsi$_pdi'), isNull);
    });
  });

  group('marks', () {
    test('a right-to-left mark reads right to left and a left-to-right mark left to right', () {
      expect(sheenTextDirectionOf('${_rlm}Maria و Joy'), TextDirection.rtl);
      expect(sheenTextDirectionOf('$_rlm 12 Maria'), TextDirection.rtl);
      expect(sheenTextDirectionOf('$_lrm٣ ليالٍ'), TextDirection.ltr);
      expect(sheenTextDirectionOf('12 $_lrmعلي'), TextDirection.ltr);
      // the Arabic letter mark
      expect(sheenTextDirectionOf('؜Maria'), TextDirection.rtl);
    });

    test('a mark inside an isolate is skipped as its letters are', () {
      expect(sheenTextDirectionOf('$_fsi$_rlm$_pdi Maria'), TextDirection.ltr);
      expect(sheenTextDirectionOf('$_fsi$_lrm$_pdi علي'), TextDirection.rtl);
      expect(sheenTextDirectionOf('$_fsi$_rlm$_pdi 12'), isNull);
    });
  });
}
