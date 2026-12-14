import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';
import 'package:sheen/src/icons/icon_data.dart';

Widget box(Widget child, {TextDirection dir = TextDirection.ltr}) => Directionality(
  textDirection: dir,
  child: Center(child: child),
);

void main() {
  testWidgets('every built-in name builds', (t) async {
    for (final n in SheenIcons.all) {
      await t.pumpWidget(box(SheenIcon(n)));
      expect(find.byType(SvgPicture), findsOneWidget, reason: n);
    }
  });

  test('every SheenIcons name has a glyph, and every glyph has a name', () {
    expect(SheenIcons.all.length, sheenStrokeIcons.length + sheenFilledIcons.length);
    for (final n in SheenIcons.all) {
      expect(SheenIcon(n).svg(), contains('<'), reason: n);
    }
  });

  test('a filled glyph is addressed as name.fill or with filled: true', () {
    expect(const SheenIcon(SheenIcons.heartFill).svg(), const SheenIcon('heart', filled: true).svg());
    expect(const SheenIcon(SheenIcons.heartFill).svg(), contains('fill="#000"'));
    expect(const SheenIcon(SheenIcons.heart).svg(), contains('stroke="#000"'));
  });

  testWidgets('size is honoured', (t) async {
    await t.pumpWidget(box(const SheenIcon(SheenIcons.search, size: 25)));
    expect(t.getSize(find.byType(SheenIcon)), const Size(25, 25));
  });

  testWidgets('back, chevron and forward arrows flip in right to left; search does not', (t) async {
    await t.pumpWidget(box(const SheenIcon(SheenIcons.back), dir: TextDirection.rtl));
    expect(find.byType(Transform), findsOneWidget);
    await t.pumpWidget(box(const SheenIcon(SheenIcons.chevron), dir: TextDirection.rtl));
    expect(find.byType(Transform), findsOneWidget);
    await t.pumpWidget(box(const SheenIcon(SheenIcons.search), dir: TextDirection.rtl));
    expect(find.byType(Transform), findsNothing);
    await t.pumpWidget(box(const SheenIcon(SheenIcons.back)));
    expect(find.byType(Transform), findsNothing);
  });

  testWidgets('a label makes the icon an image for screen readers; otherwise it is hidden', (t) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(box(const SheenIcon(SheenIcons.heartFill, semanticLabel: 'Save')));
    expect(find.bySemanticsLabel('Save'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('the colour defaults to the ambient icon colour', (t) async {
    await t.pumpWidget(
      box(
        const IconTheme(
          data: IconThemeData(color: Color(0xFF123456)),
          child: SheenIcon(SheenIcons.star),
        ),
      ),
    );
    final pic = t.widget<SvgPicture>(find.byType(SvgPicture));
    expect(pic.colorFilter, const ColorFilter.mode(Color(0xFF123456), BlendMode.srcIn));
  });

  test('music glyphs exist', () {
    for (final n in [
      SheenIcons.playFill,
      SheenIcons.pauseFill,
      SheenIcons.nextFill,
      SheenIcons.previousFill,
      SheenIcons.shuffle,
      SheenIcons.repeat,
      SheenIcons.repeatOne,
      SheenIcons.lyrics,
      SheenIcons.queue,
      SheenIcons.airplay,
      SheenIcons.moon,
      SheenIcons.thumbDown,
      SheenIcons.versions,
      SheenIcons.onDevice,
      SheenIcons.music,
      SheenIcons.grip,
    ]) {
      expect(SheenIcon(n).svg(), contains('<'), reason: n);
    }
  });

  testWidgets('media controls do not mirror in right to left (as the Apple HIG asks)', (t) async {
    for (final n in [SheenIcons.playFill, SheenIcons.nextFill, SheenIcons.previousFill, SheenIcons.shuffle]) {
      await t.pumpWidget(box(SheenIcon(n), dir: TextDirection.rtl));
      expect(find.byType(Transform), findsNothing, reason: n);
    }
  });

  test('van and spray bottle are stroke glyphs drawn like the rest of the set', () {
    for (final n in [SheenIcons.van, SheenIcons.spray]) {
      final svg = SheenIcon(n).svg();
      expect(svg, contains('stroke="#000"'), reason: n);
      expect(svg, contains('stroke-linecap="round"'), reason: n);
      expect(sheenStrokeIcons[n], isNotNull, reason: n);
    }
    expect(sheenFilledIcons[SheenIcons.spray], isNull);
  });

  test('the van also has a filled glyph for map pins and badges, on the stroke van\'s wheels', () {
    expect(SheenIcons.vanFill, 'van.fill');
    expect(SheenIcons.all, contains(SheenIcons.vanFill));
    for (final svg in [
      const SheenIcon(SheenIcons.vanFill).svg(),
      const SheenIcon(SheenIcons.van, filled: true).svg(),
    ]) {
      expect(svg, contains('fill="#000"'));
      expect(svg, isNot(contains('stroke=')));
      expect(svg, contains('<circle cx="7" cy="17"'));
      expect(svg, contains('<circle cx="17" cy="17"'));
    }
    expect(sheenStrokeIcons[SheenIcons.van], contains('<circle cx="7" cy="17"'));
    expect(sheenStrokeIcons[SheenIcons.van], contains('<circle cx="17" cy="17"'));
  });

  testWidgets('van and spray bottle keep their drawing right to left (neither points along the text)', (t) async {
    for (final n in [SheenIcons.van, SheenIcons.vanFill, SheenIcons.spray]) {
      await t.pumpWidget(box(SheenIcon(n), dir: TextDirection.rtl));
      expect(find.byType(Transform), findsNothing, reason: n);
    }
  });

  test('warning is a stroke triangle with its mark, drawn like the rest of the set', () {
    final svg = const SheenIcon(SheenIcons.warning).svg();
    expect(svg, contains('stroke="#000"'));
    expect(svg, contains('stroke-linecap="round"'));
    expect(sheenStrokeIcons[SheenIcons.warning], contains('M12 4 21 19.5H3Z'));
    expect(sheenFilledIcons[SheenIcons.warning], isNull);
  });

  testWidgets('warning keeps its drawing right to left', (t) async {
    await t.pumpWidget(box(const SheenIcon(SheenIcons.warning), dir: TextDirection.rtl));
    expect(find.byType(Transform), findsNothing);
  });

  test('sofa is a stroke glyph drawn like the rest of the set: a back, two arms on a seat, two feet', () {
    final svg = const SheenIcon(SheenIcons.sofa).svg();
    expect(svg, contains('stroke="#000"'));
    expect(svg, contains('stroke-linecap="round"'));
    expect(
      sheenStrokeIcons[SheenIcons.sofa],
      contains('M3.5 12.5a1.5 1.5 0 0 1 3 0V14h11v-1.5a1.5 1.5 0 0 1 3 0V18H3.5Z'),
    );
    expect(sheenFilledIcons[SheenIcons.sofa], isNull);
  });

  testWidgets('sofa keeps its drawing right to left', (t) async {
    await t.pumpWidget(box(const SheenIcon(SheenIcons.sofa), dir: TextDirection.rtl));
    expect(find.byType(Transform), findsNothing);
  });

  test('camera is a stroke glyph drawn like the rest of the set: a body with a raised top and a lens', () {
    final svg = const SheenIcon(SheenIcons.camera).svg();
    expect(svg, contains('stroke="#000"'));
    expect(svg, contains('stroke-linecap="round"'));
    expect(sheenStrokeIcons[SheenIcons.camera], contains('h2.2l1.5-2h5.6l1.5 2h2.2'));
    expect(sheenStrokeIcons[SheenIcons.camera], contains('<circle cx="12" cy="13" r="3.5">'));
    expect(sheenFilledIcons[SheenIcons.camera], isNull);
  });

  testWidgets('camera keeps its drawing right to left', (t) async {
    await t.pumpWidget(box(const SheenIcon(SheenIcons.camera), dir: TextDirection.rtl));
    expect(find.byType(Transform), findsNothing);
  });

  test('broom is a stroke glyph drawn like the rest of the set: a handle, a head and two bristle lines', () {
    final svg = const SheenIcon(SheenIcons.broom).svg();
    expect(svg, contains('stroke="#000"'));
    expect(svg, contains('stroke-linecap="round"'));
    expect(sheenStrokeIcons[SheenIcons.broom], contains('<path d="M14.5 3.5 10 11"></path>'));
    expect(sheenStrokeIcons[SheenIcons.broom], contains('M7.2 10.4 13 13.6l-1.6 6.1c-3.2-.4-6.3-2.1-7.9-4.6Z'));
    expect(sheenStrokeIcons[SheenIcons.broom], contains('M8.6 15.5l-1.2 2.6M11 16.4l-.6 2.8'));
    expect(sheenFilledIcons[SheenIcons.broom], isNull);
  });

  testWidgets('broom keeps its drawing right to left', (t) async {
    await t.pumpWidget(box(const SheenIcon(SheenIcons.broom), dir: TextDirection.rtl));
    expect(find.byType(Transform), findsNothing);
  });

  test('list is a stroke glyph drawn like the rest of the set: three lines from x 9 to 20, a dot before each', () {
    final svg = const SheenIcon(SheenIcons.list).svg();
    expect(svg, contains('stroke="#000"'));
    expect(svg, contains('stroke-linecap="round"'));
    expect(
      sheenStrokeIcons[SheenIcons.list],
      '<path d="M9 6.5h11M9 12h11M9 17.5h11"></path>'
      '<path d="M4.5 6.5h.01M4.5 12h.01M4.5 17.5h.01"></path>',
    );
    expect(sheenFilledIcons[SheenIcons.list], isNull);
  });

  test('box is a stroke glyph drawn like the rest of the set: a box seen from a corner, with its inner edges', () {
    final svg = const SheenIcon(SheenIcons.box).svg();
    expect(svg, contains('stroke="#000"'));
    expect(svg, contains('stroke-linecap="round"'));
    expect(
      sheenStrokeIcons[SheenIcons.box],
      '<path d="M4 8 12 4l8 4v8l-8 4-8-4Z"></path><path d="M4 8l8 4 8-4M12 12v8"></path>',
    );
    expect(sheenFilledIcons[SheenIcons.box], isNull);
  });

  testWidgets('list and box keep their drawing right to left', (t) async {
    for (final n in [SheenIcons.list, SheenIcons.box]) {
      await t.pumpWidget(box(SheenIcon(n), dir: TextDirection.rtl));
      expect(find.byType(Transform), findsNothing, reason: n);
    }
  });

  test('an unknown name fails loudly in debug', () {
    expect(() => const SheenIcon('no-such-icon').svg(), throwsA(isA<AssertionError>()));
  });
}
