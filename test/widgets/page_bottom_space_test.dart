import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

// The test window is 800 x 600 with no safe area.
const double _window = 600;

/// The bottom bar's place: 16 above the bottom of the safe area.
const double _barMargin = 16;

const _barKey = ValueKey('bar');

List<Widget> _rows() => [for (var i = 0; i < 40; i++) SizedBox(height: 50, child: Text('row $i'))];

Widget _page(ScrollController controller, Widget? bottom, {Future<void> Function()? onRefresh}) =>
    host(SheenPage(title: 'Orders', controller: controller, bottom: bottom, onRefresh: onRefresh, children: _rows()));

/// Scrolls to the end and gives the bottom of the last row. The list knows its full length once it has laid out its
/// last rows, so it jumps twice.
Future<double> _lastRowBottom(WidgetTester t, ScrollController controller) async {
  for (var i = 0; i < 2; i++) {
    controller.jumpTo(controller.position.maxScrollExtent);
    await t.pump();
  }
  return t.getRect(find.text('row 39')).bottom;
}

double _fade(WidgetTester t) =>
    t.widget<SheenScrollEdge>(find.byWidgetPredicate((w) => w is SheenScrollEdge && !w.top)).height;

double _space(WidgetTester t) => t.widget<SheenBottomBarSpace>(find.byType(SheenBottomBarSpace)).height;

void main() {
  late ScrollController controller;
  setUp(() => controller = ScrollController());
  tearDown(() => controller.dispose());

  group('SheenPage bottom space', () {
    test('the bar space of a bar up to 72 high: 16 under it, 72, and 12 over it', () {
      expect(SheenBottomBarSpace.bar, _barMargin + 72 + 12);
    });

    for (final height in [52.0, 72.0]) {
      testWidgets('a bar $height high keeps the end space of 112, the fade of 100 and the bar space', (t) async {
        await t.pumpWidget(_page(controller, SizedBox(key: _barKey, height: height)));
        await t.pump();
        expect(await _lastRowBottom(t, controller), _window - 112);
        expect(_fade(t), 100);
        expect(_space(t), SheenBottomBarSpace.bar);
      });
    }

    testWidgets('a bar 120 high: the last row ends 24 over it and clear of the fade, which starts 12 over it', (
      t,
    ) async {
      await t.pumpWidget(_page(controller, const SizedBox(key: _barKey, height: 120)));
      await t.pump();
      final bar = t.getRect(find.byKey(_barKey));
      expect(bar.bottom, _window - _barMargin);
      expect(await _lastRowBottom(t, controller), bar.top - 24);
      expect(_fade(t), _window - (bar.top - 12));
      expect(_space(t), _barMargin + 120 + 12);
    });

    testWidgets('an action bar whose label wraps: the last row ends 24 over it', (t) async {
      // a phone-wide window, 360 x 600, where the label takes two lines
      t.view.physicalSize = const Size(1080, 1800);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        _page(
          controller,
          SheenActionBar(
            actionLabel: 'Continue to the payment details',
            onAction: () {},
            labelLines: SheenLabelLines.two,
          ),
        ),
      );
      await t.pump();
      final bar = t.getRect(find.byType(SheenActionBar));
      expect(bar.height, greaterThan(72));
      expect(await _lastRowBottom(t, controller), moreOrLessEquals(bar.top - 24));
      expect(_fade(t), moreOrLessEquals(_window - (bar.top - 12)));
    });

    testWidgets('a bar that grows after it is built: the page follows a frame later', (t) async {
      final height = ValueNotifier<double>(72);
      addTearDown(height.dispose);
      await t.pumpWidget(
        _page(
          controller,
          ValueListenableBuilder<double>(
            valueListenable: height,
            builder: (_, h, _) => SizedBox(key: _barKey, height: h),
          ),
        ),
      );
      await t.pump();
      expect(_space(t), SheenBottomBarSpace.bar);
      height.value = 130;
      await t.pump();
      await t.pump();
      expect(_space(t), _barMargin + 130 + 12);
      expect(_fade(t), _barMargin + 130 + 12);
      expect(await _lastRowBottom(t, controller), _window - _barMargin - 130 - 24);
      height.value = 60;
      await t.pump();
      await t.pump();
      expect(_space(t), SheenBottomBarSpace.bar);
      expect(await _lastRowBottom(t, controller), _window - 112);
    });

    testWidgets('no bar: 32 at the end, no fade and no bar space', (t) async {
      await t.pumpWidget(_page(controller, null));
      await t.pump();
      expect(await _lastRowBottom(t, controller), _window - 32);
      expect(find.byWidgetPredicate((w) => w is SheenScrollEdge && !w.top), findsNothing);
      expect(_space(t), 0);
    });

    testWidgets('a page that refreshes takes the same end space', (t) async {
      await t.pumpWidget(_page(controller, const SizedBox(key: _barKey, height: 120), onRefresh: () async {}));
      await t.pump();
      final bar = t.getRect(find.byKey(_barKey));
      expect(await _lastRowBottom(t, controller), bar.top - 24);
    });
  });
}
