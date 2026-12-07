import 'package:flutter/material.dart' show TextField;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// The largest text size of a phone's accessibility settings.
const _largest = 3.1;

/// A country code with its flag: seven glyphs of the test font, 369 wide at the largest text, wider than any row here.
const _code = '🇦🇪 +971';

/// A country code alone: 211 wide at the largest text, narrow enough for a line of its own.
const _short = '+971';

/// A trailing button's room.
const _end = ValueKey('end');

/// The value's text size at the largest text: one glyph of the test font.
const _valueSize = 17 * _largest;

/// The space between the leading piece and the value, across and down.
const _gap = 8.0;

/// The field widths a phone gives a field: a narrow card, a 375 phone in a card, a 375 phone's page, a field with no
/// page padding.
const _widths = [265.0, 315.0, 343.0, 375.0];

/// The field's box: the first decorated box with a shape inside the field.
Finder get _box => find
    .descendant(
      of: find.byType(SheenTextField),
      matching: find.byWidgetPredicate((w) => w is DecoratedBox && w.decoration is ShapeDecoration),
    )
    .first;

/// The skeleton block standing for the widget [of] finds: the nearest block above it.
Finder _blockOf(Finder of) => find.ancestor(of: of, matching: find.byKey(const ValueKey('sheen-skeleton-block'))).first;

/// The padding at the sides of the box of [look].
double _side(SheenFieldLook look) => look == SheenFieldLook.inset ? 16 : 14;

Widget _field({
  required SheenFieldLook look,
  double width = 343,
  String leading = _code,
  bool trailing = false,
  TextDirection direction = TextDirection.ltr,
  TextDirection? fieldDirection,
  double textScale = _largest,
  bool skeleton = false,
  FocusNode? focusNode,
  bool intrinsicHeight = false,
}) {
  final Widget field = SheenTextField(
    label: 'Mobile',
    placeholder: '50 000 0000',
    look: look,
    textDirection: fieldDirection,
    focusNode: focusNode,
    leading: Text(leading),
    trailing: trailing ? const SizedBox(key: _end, width: 44, height: 44) : null,
  );
  final sized = SizedBox(
    width: width,
    child: intrinsicHeight ? IntrinsicHeight(child: field) : field,
  );
  return host(
    skeleton ? SheenSkeletonScope(label: 'Loading', child: sized) : sized,
    direction: direction,
    textScale: textScale,
  );
}

/// [inner] lies inside [outer].
void _expectInside(Rect outer, Rect inner, String what) {
  const e = .01;
  expect(inner.left, greaterThanOrEqualTo(outer.left - e), reason: '$what: left');
  expect(inner.top, greaterThanOrEqualTo(outer.top - e), reason: '$what: top');
  expect(inner.right, lessThanOrEqualTo(outer.right + e), reason: '$what: right');
  expect(inner.bottom, lessThanOrEqualTo(outer.bottom + e), reason: '$what: bottom');
}

/// The paragraph of the text [text] draws.
RenderParagraph _paragraph(WidgetTester t, String text) =>
    t.renderObject<RenderParagraph>(find.descendant(of: find.text(text), matching: find.byType(RichText)));

/// Every glyph of [text] lies inside its paragraph: nothing is cut or clipped. A space that ends a wrapped line hangs
/// past the line's end, unseen, so spaces are left out.
void _expectWhole(WidgetTester t, String text) {
  final p = _paragraph(t, text);
  expect(p.didExceedMaxLines, isFalse);
  var i = 0;
  for (final rune in text.runes) {
    final units = rune > 0xFFFF ? 2 : 1;
    if (rune != 0x20) {
      for (final b in p.getBoxesForSelection(TextSelection(baseOffset: i, extentOffset: i + units))) {
        _expectInside(Offset.zero & p.size, b.toRect(), 'glyph box $i of $text');
      }
    }
    i += units;
  }
}

/// The leading piece sits at the start edge of the box of [look].
void _expectAtStart(Rect box, Rect leading, SheenFieldLook look, TextDirection direction) {
  if (direction == TextDirection.ltr) {
    expect(leading.left, moreOrLessEquals(box.left + _side(look), epsilon: .01));
  } else {
    expect(leading.right, moreOrLessEquals(box.right - _side(look), epsilon: .01));
  }
}

/// Every semantics node from [node] down, in the order a screen reader reads them.
List<SemanticsNode> _inOrder(SemanticsNode node) => [
  node,
  for (final child in node.debugListChildrenInOrder(DebugSemanticsDumpOrder.traversalOrder)) ..._inOrder(child),
];

void main() {
  for (final look in SheenFieldLook.values) {
    group('$look', () {
      for (final dir in TextDirection.values) {
        for (final width in _widths) {
          for (final trailing in [false, true]) {
            final name = '$dir, $width wide, ${trailing ? 'with' : 'no'} trailing';
            testWidgets('at the largest text a leading piece too wide to sit beside the value moves above it ($name)', (
              t,
            ) async {
              await t.pumpWidget(_field(look: look, width: width, trailing: trailing, direction: dir));
              expect(t.takeException(), isNull);
              final box = t.getRect(_box);
              final lead = t.getRect(find.text(_code));
              final value = t.getRect(find.byType(TextField));
              _expectInside(box, lead, 'leading');
              _expectInside(box, value, 'value');
              _expectWhole(t, _code);
              _expectAtStart(box, lead, look, dir);
              // the value takes the line under it, less the trailing button
              expect(value.top - lead.bottom, moreOrLessEquals(_gap, epsilon: .01));
              final inner = box.width - 2 * _side(look);
              expect(value.width, moreOrLessEquals(trailing ? inner - _gap - 44 : inner, epsilon: .01));
              if (trailing) {
                final end = t.getRect(find.byKey(_end));
                _expectInside(box, end, 'trailing');
                expect(end.top, greaterThanOrEqualTo(lead.bottom));
                if (dir == TextDirection.ltr) {
                  expect(end.right, moreOrLessEquals(box.right - _side(look), epsilon: .01));
                  expect(end.left - value.right, moreOrLessEquals(_gap, epsilon: .01));
                } else {
                  expect(end.left, moreOrLessEquals(box.left + _side(look), epsilon: .01));
                  expect(value.left - end.right, moreOrLessEquals(_gap, epsilon: .01));
                }
              }
            });
          }
        }
      }

      for (final dir in TextDirection.values) {
        testWidgets('a phone field reads left to right in any page; its code moves above at the largest text ($dir)', (
          t,
        ) async {
          await t.pumpWidget(_field(look: look, direction: dir, fieldDirection: TextDirection.ltr));
          expect(t.takeException(), isNull);
          final box = t.getRect(_box);
          final lead = t.getRect(find.text(_code));
          _expectInside(box, lead, 'leading');
          _expectWhole(t, _code);
          _expectAtStart(box, lead, look, TextDirection.ltr);
          expect(t.getRect(find.byType(TextField)).top, greaterThan(lead.bottom));
        });

        testWidgets('a leading piece that fits a line keeps one line above the value ($dir)', (t) async {
          await t.pumpWidget(_field(look: look, width: 315, leading: _short, direction: dir));
          expect(t.takeException(), isNull);
          final box = t.getRect(_box);
          final lead = t.getRect(find.text(_short));
          final value = t.getRect(find.byType(TextField));
          // its own width, on one line
          final p = _paragraph(t, _short);
          expect(lead.width, p.getMaxIntrinsicWidth(double.infinity));
          expect(lead.width, moreOrLessEquals(_short.length * _valueSize, epsilon: .5));
          final glyphs = p.getBoxesForSelection(const TextSelection(baseOffset: 0, extentOffset: _short.length));
          expect(glyphs.map((b) => b.top).toSet(), hasLength(1));
          _expectAtStart(box, lead, look, dir);
          expect(value.top - lead.bottom, moreOrLessEquals(_gap, epsilon: .01));
          expect(value.width, moreOrLessEquals(box.width - 2 * _side(look), epsilon: .01));
        });

        // one glyph (53) and the value's least room (211) fit a 315 field's row; with a 44 trailing button only a 375
        // field's row has room for all three
        for (final width in [315.0, 343.0, 375.0]) {
          final trailing = width == 375;
          testWidgets('at the largest text a leading piece with room beside the value stays there ($dir, $width wide, '
              'trailing $trailing)', (t) async {
            await t.pumpWidget(_field(look: look, width: width, leading: '+', direction: dir, trailing: trailing));
            expect(t.takeException(), isNull);
            _expectRow(t, look, dir, '+', trailing: trailing);
          });
        }

        for (final width in _widths) {
          for (final trailing in [false, true]) {
            testWidgets('at the default text size the row keeps its layout ($dir, $width wide, trailing $trailing)', (
              t,
            ) async {
              await t.pumpWidget(
                _field(look: look, width: width, leading: _short, textScale: 1, direction: dir, trailing: trailing),
              );
              expect(t.takeException(), isNull);
              _expectRow(t, look, dir, _short, trailing: trailing);
              if (look == SheenFieldLook.above) expect(t.getSize(_box).height, 50);
            });
          }
        }
      }

      testWidgets('an IntrinsicHeight around the field gives it the height it lays out to', (t) async {
        await t.pumpWidget(_field(look: look, trailing: true));
        final height = t.getSize(find.byType(SheenTextField)).height;
        final lead = t.getRect(find.text(_code));
        await t.pumpWidget(_field(look: look, trailing: true, intrinsicHeight: true));
        expect(t.takeException(), isNull);
        expect(t.getSize(find.byType(SheenTextField)).height, moreOrLessEquals(height, epsilon: .01));
        expect(t.getRect(find.text(_code)), lead);
      });

      // at the default text size Flutter's TextField reports an intrinsic height of about 48, over the line it lays out
      // to (an inset field of one line lays out 67 high and measures 89); at twice the text size the value's line is
      // taller than that, so the measure is the row's own
      testWidgets('an IntrinsicHeight around a row that fits gives it the height it lays out to', (t) async {
        Widget field({bool intrinsic = false}) =>
            _field(look: look, width: 375, leading: _short, trailing: true, textScale: 2, intrinsicHeight: intrinsic);
        await t.pumpWidget(field());
        _expectRow(t, look, TextDirection.ltr, _short, trailing: true);
        final height = t.getSize(find.byType(SheenTextField)).height;
        await t.pumpWidget(field(intrinsic: true));
        expect(t.takeException(), isNull);
        expect(t.getSize(find.byType(SheenTextField)).height, moreOrLessEquals(height, epsilon: .01));
      });

      testWidgets('a screen reader reads the leading piece, then the field', (t) async {
        final h = t.ensureSemantics();
        await t.pumpWidget(_field(look: look));
        var root = t.getSemantics(find.byType(EditableText));
        while (root.parent != null) {
          root = root.parent!;
        }
        final nodes = _inOrder(root);
        final lead = nodes.indexWhere((n) => n.label.contains(_short));
        final field = nodes.indexWhere((n) => n.getSemanticsData().flagsCollection.isTextField);
        expect(lead, isNonNegative);
        expect(field, greaterThan(lead));
        h.dispose();
      });
    });
  }

  group('SheenFieldLook.inset at the largest text', () {
    testWidgets('a tap on the leading piece above the value focuses the field', (t) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await t.pumpWidget(_field(look: SheenFieldLook.inset, focusNode: node));
      await t.tap(find.text(_code));
      await t.pump();
      expect(node.hasFocus, isTrue);
    });

    for (final dir in TextDirection.values) {
      for (final width in _widths) {
        testWidgets('inside a SheenSkeletonScope the pieces keep their places and shapes ($dir, $width wide)', (
          t,
        ) async {
          await t.pumpWidget(_field(look: SheenFieldLook.inset, width: width, trailing: true, direction: dir));
          final lead = t.getRect(find.text(_code));
          final value = t.getRect(find.byType(TextField));
          final end = t.getRect(find.byKey(_end));
          final whole = t.getRect(find.byType(SheenTextField));
          await t.pumpWidget(
            _field(look: SheenFieldLook.inset, width: width, trailing: true, direction: dir, skeleton: true),
          );
          expect(t.takeException(), isNull);
          expect(t.getRect(find.byType(SheenTextField)), whole);
          // the leading piece a block of its own size, the value a line as wide as its room, the trailing button hidden
          // in its room
          expect(t.getRect(_blockOf(find.text(_code))), lead);
          expect(t.getRect(_blockOf(find.byType(TextField))), value);
          expect(t.getRect(find.byKey(_end)), end);
          final hidden = find.ancestor(of: find.byKey(_end), matching: find.byType(Visibility)).first;
          expect(t.widget<Visibility>(hidden).visible, isFalse);
        });
      }
    }
  });
}

/// The value row of the field laid out as one line: [leading] at the start edge, the value 8 after it up to the end
/// edge or 8 before the trailing button at the end edge, all of them centred on the row.
void _expectRow(WidgetTester t, SheenFieldLook look, TextDirection dir, String leading, {required bool trailing}) {
  final box = t.getRect(_box);
  final side = _side(look);
  final lead = t.getRect(find.text(leading));
  final value = t.getRect(find.byType(TextField));
  final end = trailing ? t.getRect(find.byKey(_end)) : null;
  final ltr = dir == TextDirection.ltr;
  Matcher same(double v) => moreOrLessEquals(v, epsilon: 1e-9);
  // across
  expect(ltr ? lead.left - box.left : box.right - lead.right, same(side));
  expect(ltr ? value.left - lead.right : lead.left - value.right, same(_gap));
  if (end == null) {
    expect(ltr ? box.right - value.right : value.left - box.left, same(side));
  } else {
    expect(ltr ? end.left - value.right : value.left - end.right, same(_gap));
    expect(ltr ? box.right - end.right : end.left - box.left, same(side));
  }
  // one line, its pieces centred on it
  final pieces = [lead, value, ?end];
  final line = pieces.map((r) => r.height).reduce((a, b) => a > b ? a : b);
  final top = pieces.map((r) => r.top).reduce((a, b) => a < b ? a : b);
  for (final r in pieces) {
    expect(r.center.dy, same(top + line / 2));
  }
}
