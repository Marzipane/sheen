import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// A phone with a home indicator: 393 by 852, 34 of safe area at the bottom.
const Size _phone = Size(393, 852);
const double _safeBottom = 34;

/// The bottom bar of the page: 72 high, 16 above the safe area, so its top is 122 above the screen's end.
const double _barHeight = 72;
const double _barTop = 852 - _safeBottom - 16 - _barHeight;

/// The content of the page: one tall block of a colour no theme uses.
const Color _ink = Color(0xFFFF0000);

const _shot = ValueKey('shot');
const _barKey = ValueKey('bar');
const _contentKey = ValueKey('content');

void _phoneView(WidgetTester t) {
  t.view
    ..devicePixelRatio = 1
    ..physicalSize = _phone
    ..padding = const FakeViewPadding(top: 59, bottom: _safeBottom);
  addTearDown(t.view.reset);
}

Widget _page(
  ScrollController controller, {
  SheenScrollEdgeLook? bottomEdge,
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
  bool reduceTransparency = false,
}) {
  const content = [ColoredBox(key: _contentKey, color: _ink, child: SizedBox(height: 3000))];
  const bar = SizedBox(key: _barKey, height: _barHeight);
  return host(
    RepaintBoundary(
      key: _shot,
      child: bottomEdge == null
          ? SheenPage(controller: controller, bottom: bar, children: content)
          : SheenPage(controller: controller, bottom: bar, bottomEdge: bottomEdge, children: content),
    ),
    brightness: brightness,
    direction: direction,
    theme: reduceTransparency ? SheenThemeData.of(brightness, reduceTransparency: true) : null,
  );
}

/// The page as drawn, one pixel per point.
Future<(ByteData, int)> _capture(WidgetTester t) async {
  final boundary = t.renderObject<RenderRepaintBoundary>(find.byKey(_shot));
  final image = (await t.runAsync(() => boundary.toImage()))!;
  final bytes = (await t.runAsync(() => image.toByteData()))!;
  final width = image.width;
  image.dispose();
  return (bytes, width);
}

Color _pixel((ByteData, int) shot, double x, double y) {
  final (bytes, width) = shot;
  final i = (y.floor() * width + x.floor()) * 4;
  return Color.fromARGB(bytes.getUint8(i + 3), bytes.getUint8(i), bytes.getUint8(i + 1), bytes.getUint8(i + 2));
}

Color _background(WidgetTester t) => t.element(find.byType(SheenPage)).sheen.colors.background;

/// Scrolls to the end; the list knows its full length once it has laid out its end, so it jumps twice.
Future<void> _toEnd(WidgetTester t, ScrollController controller) async {
  for (var i = 0; i < 2; i++) {
    controller.jumpTo(controller.position.maxScrollExtent);
    await t.pump();
  }
}

LinearGradient _gradient(WidgetTester t, Finder edge) =>
    (t.widget<DecoratedBox>(find.descendant(of: edge, matching: find.byType(DecoratedBox))).decoration as BoxDecoration)
            .gradient!
        as LinearGradient;

final _bottomEdge = find.byWidgetPredicate((w) => w is SheenScrollEdge && !w.top);
final _topEdge = find.byWidgetPredicate((w) => w is SheenScrollEdge && w.top);

void main() {
  late ScrollController controller;
  setUp(() => controller = ScrollController());
  tearDown(() => controller.dispose());

  group('SheenScrollEdgeLook', () {
    testWidgets('soft stays the default of a scroll edge, with its fade as before', (t) async {
      await t.pumpWidget(host(const Stack(children: [SheenScrollEdge.bottom(height: 100)])));
      final bg = t.element(find.byType(SheenScrollEdge)).sheen.colors.background;
      expect(t.widget<SheenScrollEdge>(find.byType(SheenScrollEdge)).look, SheenScrollEdgeLook.soft);
      final g = _gradient(t, find.byType(SheenScrollEdge));
      expect(g.colors, [bg.withValues(alpha: 0), bg.withValues(alpha: .72), bg.withValues(alpha: .94)]);
      expect(g.stops, [0, .45, 1]);
    });

    for (final brightness in Brightness.values) {
      testWidgets('a hard bottom edge is the background, opaque, under a 12-point fade at its top ($brightness)', (
        t,
      ) async {
        await t.pumpWidget(
          host(
            const Stack(children: [SheenScrollEdge.bottom(height: 100, look: SheenScrollEdgeLook.hard)]),
            brightness: brightness,
          ),
        );
        final bg = t.element(find.byType(SheenScrollEdge)).sheen.colors.background;
        final g = _gradient(t, find.byType(SheenScrollEdge));
        expect(g.begin, Alignment.topCenter);
        expect(g.colors, [bg.withValues(alpha: 0), bg, bg]);
        expect(g.stops, [0, .12, 1]);
      });
    }

    testWidgets('a hard top edge is opaque from the top down to a 12-point fade at its bottom', (t) async {
      await t.pumpWidget(
        host(const Stack(children: [SheenScrollEdge.top(height: 100, look: SheenScrollEdgeLook.hard)])),
      );
      final bg = t.element(find.byType(SheenScrollEdge)).sheen.colors.background;
      final g = _gradient(t, find.byType(SheenScrollEdge));
      expect(g.colors, [bg, bg, bg.withValues(alpha: 0)]);
      expect(g.stops, [0, .88, 1]);
    });

    testWidgets('a hard edge shorter than its fade fades over its whole height', (t) async {
      await t.pumpWidget(
        host(const Stack(children: [SheenScrollEdge.bottom(height: 8, look: SheenScrollEdgeLook.hard)])),
      );
      expect(_gradient(t, find.byType(SheenScrollEdge)).stops, [0, 1, 1]);
    });
  });

  group('SheenPage.bottomEdge', () {
    test('hard by default', () {
      expect(const SheenPage(children: []).bottomEdge, SheenScrollEdgeLook.hard);
    });

    testWidgets('the bottom edge takes the look and the top edge stays soft', (t) async {
      _phoneView(t);
      await t.pumpWidget(_page(controller));
      expect(t.widget<SheenScrollEdge>(_bottomEdge).look, SheenScrollEdgeLook.hard);
      expect(t.widget<SheenScrollEdge>(_topEdge).look, SheenScrollEdgeLook.soft);
      await t.pumpWidget(_page(controller, bottomEdge: SheenScrollEdgeLook.soft));
      expect(t.widget<SheenScrollEdge>(_bottomEdge).look, SheenScrollEdgeLook.soft);
    });

    testWidgets('the hard ground starts at the top of the bar and its fade 12 above it', (t) async {
      _phoneView(t);
      await t.pumpWidget(_page(controller));
      await t.pump();
      final bar = t.getRect(find.byKey(_barKey));
      expect(bar.top, _barTop);
      final edge = t.getRect(_bottomEdge);
      expect(edge.bottom, _phone.height);
      expect(edge.top, _barTop - 12);
      expect(_gradient(t, _bottomEdge).stops![1] * edge.height, closeTo(12, 1e-9));
    });

    for (final brightness in Brightness.values) {
      for (final direction in TextDirection.values) {
        testWidgets('mid-scroll nothing of the content shows under, behind or over the bar ($brightness, $direction)', (
          t,
        ) async {
          _phoneView(t);
          await t.pumpWidget(_page(controller, brightness: brightness, direction: direction));
          controller.jumpTo(600);
          await t.pump();
          final bg = _background(t);
          final shot = await _capture(t);
          final mid = _phone.width / 2;
          // the strip under the bar, down to the screen's end, and the middle of the bar, where a glass bar shows
          // what is behind it
          for (final y in [_barTop + 1, _barTop + _barHeight / 2, _barTop + _barHeight + 8, _phone.height - 2]) {
            expect(_pixel(shot, mid, y), bg, reason: 'at $y');
          }
          // above the fade the content shows as it is
          expect(_pixel(shot, mid, _barTop - 12 - 4), _ink);
          // in the fade it goes from the content to the background
          final fading = _pixel(shot, mid, _barTop - 6);
          expect(fading, isNot(bg));
          expect(fading, isNot(_ink));
        });
      }
    }

    testWidgets('with Reduce Transparency the ground under the bar is the same opaque background', (t) async {
      _phoneView(t);
      await t.pumpWidget(_page(controller, brightness: Brightness.dark, reduceTransparency: true));
      controller.jumpTo(600);
      await t.pump();
      final shot = await _capture(t);
      expect(_pixel(shot, _phone.width / 2, _barTop + _barHeight + 8), _background(t));
      expect(_pixel(shot, _phone.width / 2, _barTop + _barHeight / 2), _background(t));
    });

    testWidgets('soft keeps the fade of before: the content shows faintly under the bar', (t) async {
      _phoneView(t);
      await t.pumpWidget(_page(controller, bottomEdge: SheenScrollEdgeLook.soft));
      controller.jumpTo(600);
      await t.pump();
      final shot = await _capture(t);
      expect(_pixel(shot, _phone.width / 2, _barTop + _barHeight + 8), isNot(_background(t)));
    });

    for (final brightness in Brightness.values) {
      testWidgets('scrolled to the end, the content ends 24 above the bar, clear of the ground and its fade '
          '($brightness)', (t) async {
        _phoneView(t);
        await t.pumpWidget(_page(controller, brightness: brightness));
        await _toEnd(t, controller);
        final content = t.getRect(find.byKey(_contentKey));
        expect(content.bottom, _barTop - 24);
        expect(content.bottom, lessThan(t.getRect(_bottomEdge).top));
        final shot = await _capture(t);
        final mid = _phone.width / 2;
        expect(_pixel(shot, mid, content.bottom - 1), _ink);
        expect(_pixel(shot, mid, content.bottom + 4), _background(t));
        expect(_pixel(shot, mid, _barTop + _barHeight + 8), _background(t));
      });
    }
  });
}
