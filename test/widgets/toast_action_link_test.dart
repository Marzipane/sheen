import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';
import 'package:sheen/src/widgets/capsule_action.dart';

import '../helpers.dart';

const _action = ValueKey('sheen-toast-action');

/// Opens a toast through [show] on a 360 by 800 phone, [direction] and [textScale] set, in [brightness].
Future<void> open(
  WidgetTester t,
  void Function(BuildContext c) show, {
  TextDirection direction = TextDirection.ltr,
  double textScale = 1,
  Brightness brightness = Brightness.light,
}) async {
  t.view.physicalSize = const Size(360, 800);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    host(
      Builder(
        builder: (c) => GestureDetector(onTap: () => show(c), child: const Text('show')),
      ),
      direction: direction,
      textScale: textScale,
      brightness: brightness,
    ),
  );
  await t.tap(find.text('show'));
  await t.pump();
  await t.pump(const Duration(milliseconds: 300));
}

void Function(BuildContext) undo({
  String message = 'Filters cleared',
  VoidCallback? onAction,
  SheenToastWidth width = SheenToastWidth.content,
}) =>
    (c) => SheenToast.show(
      c,
      message,
      tone: SheenTone.success,
      actionLabel: 'Undo',
      onAction: onAction ?? () {},
      action: SheenBannerAction.link,
      width: width,
    );

void main() {
  tearDown(SheenToast.hide);

  group('SheenToast.show action: SheenBannerAction.link', () {
    testWidgets('a text link: 13/600 in the accent text colour, no fill, 8 at its sides, light and dark', (t) async {
      for (final b in Brightness.values) {
        await open(t, undo(), brightness: b);
        final colors = b == Brightness.light ? SheenColors.light() : SheenColors.dark();
        expect(find.byType(SheenCapsuleAction), findsNothing, reason: '$b');
        final link = find.byKey(_action);
        expect(t.widget(link), isA<SheenTextLink>(), reason: '$b');
        final style = t.widget<Text>(find.text('Undo')).style!;
        expect((style.fontSize, style.fontWeight, style.color), (13, FontWeight.w600, colors.accentText), reason: '$b');
        // no capsule, no tonal fill under the label
        expect(
          find.descendant(of: link, matching: find.byType(DecoratedBox)),
          findsNothing,
          reason: '$b',
        );
        final pad = t.widget<Padding>(find.ancestor(of: find.text('Undo'), matching: find.byType(Padding)).first);
        expect(pad.padding, const EdgeInsets.symmetric(horizontal: 8), reason: '$b');
        SheenToast.hide();
        await t.pump();
      }
    });

    testWidgets('it takes taps in at least SheenSpace.hit around its label', (t) async {
      await open(t, undo());
      final target = find.descendant(of: find.byKey(_action), matching: find.byType(SheenPressable));
      expect(t.getSize(target).height, greaterThanOrEqualTo(SheenSpace.hit));
      expect(t.getSize(target).width, greaterThanOrEqualTo(SheenSpace.hit));
      SheenToast.hide();
    });

    testWidgets('a tap on it closes the toast and calls the action once', (t) async {
      var acted = 0;
      await open(t, undo(onAction: () => acted++));
      await t.tap(find.text('Undo'));
      await t.pump();
      expect(acted, 1);
      expect(find.text('Filters cleared'), findsNothing);
    });

    for (final dir in TextDirection.values) {
      testWidgets('it stays in the row after the message on a 360 phone (${dir.name})', (t) async {
        await open(t, undo(), direction: dir);
        final link = t.getRect(find.text('Undo'));
        final message = t.getRect(find.text('Filters cleared'));
        expect(link.top, lessThan(message.bottom));
        expect(dir == TextDirection.ltr ? link.left > message.right : link.right < message.left, isTrue);
        SheenToast.hide();
      });

      testWidgets('at 300 % text it moves under the message, at the end (${dir.name})', (t) async {
        await open(t, undo(message: 'Every filter was cleared from the list'), direction: dir, textScale: 3);
        expect(t.takeException(), isNull);
        final toast = t.getRect(find.byKey(const ValueKey('sheen-toast')));
        final link = t.getRect(find.byKey(_action));
        final message = t.getRect(find.text('Every filter was cleared from the list'));
        expect(link.top, greaterThanOrEqualTo(message.bottom));
        expect(link.bottom, lessThanOrEqualTo(toast.bottom));
        if (dir == TextDirection.ltr) {
          expect(toast.right - link.right, lessThan(toast.width / 4));
        } else {
          expect(link.left - toast.left, lessThan(toast.width / 4));
        }
        SheenToast.hide();
      });
    }

    testWidgets('in a toast across the page the link ends 14 from its end, as the web toast pads it', (t) async {
      await open(t, undo(width: SheenToastWidth.fill));
      final toast = t.getRect(find.byKey(const ValueKey('sheen-toast')));
      final link = t.getRect(find.byKey(_action));
      expect(toast.right - link.right, 14);
      expect(t.getRect(find.text('Undo')).right, link.right - 8);
      SheenToast.hide();
    });

    testWidgets('a screen reader hears the message and the link as its own button', (t) async {
      final handle = t.ensureSemantics();
      await open(t, undo());
      expect(find.bySemanticsLabel('Filters cleared'), findsOneWidget);
      expect(
        t.getSemantics(find.descendant(of: find.byKey(_action), matching: find.byType(SheenPressable))),
        matchesSemantics(label: 'Undo', isButton: true, hasEnabledState: true, isEnabled: true, hasTapAction: true),
      );
      SheenToast.hide();
      handle.dispose();
    });
  });

  testWidgets('the capsule stays the default action', (t) async {
    await open(t, (c) => SheenToast.show(c, 'No connection', actionLabel: 'Retry', onAction: () {}));
    expect(find.byType(SheenCapsuleAction), findsOneWidget);
    expect(find.byType(SheenTextLink), findsNothing);
    SheenToast.hide();
    await open(
      t,
      (c) =>
          SheenToast.show(c, 'No connection', actionLabel: 'Retry', onAction: () {}, action: SheenBannerAction.button),
    );
    expect(find.byType(SheenCapsuleAction), findsOneWidget);
    SheenToast.hide();
  });
}
