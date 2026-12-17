import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

String _label(int n) => '$n stars';

Widget _input({int value = 3, ValueChanged<int>? onChanged, int max = 5, double size = SheenControlSize.star}) =>
    SizedBox(
      width: 360,
      child: SheenStarInput(value: value, onChanged: onChanged, max: max, size: size, starLabel: _label),
    );

/// The stars' glyphs, first to last in reading order (the order they were built in).
List<SheenIcon> _glyphs(WidgetTester t) => t.widgetList<SheenIcon>(find.byType(SheenIcon)).toList();

List<Rect> _glyphRects(WidgetTester t) => [
  for (var i = 0; i < find.byType(SheenIcon).evaluate().length; i++) t.getRect(find.byType(SheenIcon).at(i)),
];

Finder _star(int n) => find.byKey(ValueKey('sheen-star-$n'));

List<String> _haptics(WidgetTester t) {
  final haptics = <String>[];
  t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'HapticFeedback.vibrate') haptics.add('${call.arguments}'.split('.').last);
    return null;
  });
  addTearDown(() => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
  return haptics;
}

void main() {
  testWidgets('five filled star glyphs of 40 points, 8 apart, centred in the width it is given', (t) async {
    for (final dir in TextDirection.values) {
      await t.pumpWidget(host(_input(onChanged: (_) {}), direction: dir));
      final glyphs = _glyphs(t);
      expect(glyphs, hasLength(5), reason: '$dir');
      expect(glyphs.every((g) => g.name == SheenIcons.star && g.filled && g.size == 40), isTrue, reason: '$dir');
      final rects = _glyphRects(t)..sort((a, b) => a.left.compareTo(b.left));
      for (var i = 1; i < rects.length; i++) {
        expect(rects[i].left - rects[i - 1].right, 8, reason: '$dir gap $i');
        expect(rects[i].top, rects[0].top, reason: '$dir row');
      }
      final box = t.getRect(find.byType(SheenStarInput));
      expect(box.width, 360, reason: '$dir');
      expect(rects.first.left - box.left, moreOrLessEquals(box.right - rects.last.right), reason: '$dir centred');
    }
  });

  testWidgets('the stars up to the value take the rating colour, the rest the track colour', (t) async {
    await t.pumpWidget(host(_input(onChanged: (_) {})));
    final colors = t.element(find.byType(SheenStarInput)).sheen.colors;
    expect(_glyphs(t).map((g) => g.color), [colors.rating, colors.rating, colors.rating, colors.track, colors.track]);
    await t.pumpWidget(host(_input(value: 0, onChanged: (_) {})));
    await t.pumpAndSettle();
    expect(_glyphs(t).map((g) => g.color), everyElement(colors.track));
  });

  testWidgets('the first star sits at the start: the left in English, the right in Arabic', (t) async {
    await t.pumpWidget(host(_input(value: 1, onChanged: (_) {})));
    final ltr = t.getRect(_star(1));
    expect(ltr.left, lessThan(t.getRect(_star(2)).left));
    await t.pumpWidget(host(_input(value: 1, onChanged: (_) {}), direction: TextDirection.rtl));
    final rtl = t.getRect(_star(1));
    expect(rtl.left, greaterThan(t.getRect(_star(2)).left));
    final colors = t.element(find.byType(SheenStarInput)).sheen.colors;
    expect(t.widget<SheenIcon>(find.descendant(of: _star(1), matching: find.byType(SheenIcon))).color, colors.rating);
  });

  testWidgets('each star takes a 44-point tap area around its glyph', (t) async {
    await t.pumpWidget(host(_input(onChanged: (_) {})));
    for (var n = 1; n <= 5; n++) {
      final area = t.getRect(_star(n));
      final glyph = t.getRect(find.descendant(of: _star(n), matching: find.byType(SheenIcon)));
      expect(area.width, greaterThanOrEqualTo(SheenSpace.hit), reason: 'star $n');
      expect(area.height, greaterThanOrEqualTo(SheenSpace.hit), reason: 'star $n');
      expect(area.center, glyph.center, reason: 'star $n');
    }
    expect(t.getSize(find.byType(SheenStarInput)).height, SheenSpace.hit);
  });

  testWidgets('a tap picks that star, even at the edge of its tap area, in both directions', (t) async {
    for (final dir in TextDirection.values) {
      final picks = <int>[];
      await t.pumpWidget(host(_input(value: 0, onChanged: picks.add), direction: dir));
      await t.tap(_star(4));
      final edge = t.getRect(_star(2));
      await t.tapAt(edge.topLeft + const Offset(1, 1));
      await t.tapAt(edge.bottomRight - const Offset(1, 1));
      expect(picks, [4, 2, 2], reason: '$dir');
    }
  });

  testWidgets('a change gives a light haptic; a tap on the star already picked changes nothing', (t) async {
    final haptics = _haptics(t);
    final picks = <int>[];
    await t.pumpWidget(host(_input(onChanged: picks.add)));
    await t.tap(_star(5));
    expect(picks, [5]);
    expect(haptics, ['lightImpact']);
    await t.tap(_star(3));
    expect(picks, [5]);
    expect(haptics, ['lightImpact']);
  });

  testWidgets('a screen reader hears a radio group: one radio button per star, named by starLabel', (t) async {
    final handle = t.ensureSemantics();
    final picks = <int>[];
    await t.pumpWidget(host(_input(onChanged: picks.add)));
    expect(t.takeException(), isNull);
    for (var n = 1; n <= 5; n++) {
      expect(
        t.getSemantics(_star(n)),
        isSemantics(
          label: '$n stars',
          isInMutuallyExclusiveGroup: true,
          hasCheckedState: true,
          isChecked: n == 3,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
        reason: 'star $n',
      );
    }
    final group = t.getSemantics(_star(1)).parent!;
    expect(group.getSemanticsData().role, SemanticsRole.radioGroup);
    t.semantics.tap(find.semantics.byLabel('4 stars'));
    expect(picks, [4]);
    handle.dispose();
  });

  testWidgets('with no value no star reads selected', (t) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(host(_input(value: 0, onChanged: (_) {})));
    for (var n = 1; n <= 5; n++) {
      expect(t.getSemantics(_star(n)), isSemantics(label: '$n stars', hasCheckedState: true, isChecked: false));
    }
    handle.dispose();
  });

  testWidgets('without onChanged the stars dim, read disabled and take no taps', (t) async {
    final handle = t.ensureSemantics();
    final haptics = _haptics(t);
    await t.pumpWidget(host(_input()));
    await t.tap(_star(5));
    expect(haptics, isEmpty);
    expect(
      t.widget<Opacity>(find.descendant(of: find.byType(SheenStarInput), matching: find.byType(Opacity)).first).opacity,
      SheenOpacity.disabled,
    );
    for (var n = 1; n <= 5; n++) {
      expect(
        t.getSemantics(_star(n)),
        isSemantics(label: '$n stars', hasEnabledState: true, isEnabled: false, hasTapAction: false),
        reason: 'star $n',
      );
    }
    handle.dispose();
  });

  testWidgets('a max of 3 and smaller stars: three stars, each still a 44-point tap area', (t) async {
    final picks = <int>[];
    await t.pumpWidget(host(_input(value: 1, max: 3, size: 24, onChanged: picks.add)));
    expect(_glyphs(t), hasLength(3));
    expect(_glyphs(t).every((g) => g.size == 24), isTrue);
    for (var n = 1; n <= 3; n++) {
      expect(t.getSize(_star(n)).width, greaterThanOrEqualTo(SheenSpace.hit));
    }
    await t.tap(_star(3));
    expect(picks, [3]);
  });

  testWidgets('at the largest text size the stars keep their size and fit a 320-point phone', (t) async {
    for (final dir in TextDirection.values) {
      await t.pumpWidget(
        host(
          SizedBox(
            width: 320 - 2 * SheenSpace.l,
            child: SheenStarInput(value: 2, onChanged: (_) {}, starLabel: _label),
          ),
          direction: dir,
          textScale: largestTextScale,
        ),
      );
      expect(t.takeException(), isNull, reason: '$dir');
      expect(_glyphs(t).every((g) => g.size == SheenControlSize.star), isTrue, reason: '$dir');
      expect(t.getSize(find.byType(SheenStarInput)).height, SheenSpace.hit, reason: '$dir');
    }
  });

  testWidgets('inside a SheenSkeletonScope every star keeps its shape in the track colour, with no tap or words', (
    t,
  ) async {
    final handle = t.ensureSemantics();
    final picks = <int>[];
    await t.pumpWidget(
      host(
        SheenSkeletonScope(
          label: 'Loading',
          child: _input(value: 4, onChanged: picks.add),
        ),
      ),
    );
    final colors = t.element(find.byType(SheenStarInput)).sheen.colors;
    expect(_glyphs(t).map((g) => g.color), everyElement(colors.track));
    await t.tap(_star(2), warnIfMissed: false);
    expect(picks, isEmpty);
    expect(find.semantics.byLabel('2 stars'), findsNothing);
    handle.dispose();
  });
}
