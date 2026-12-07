import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

// The test window is 800 x 600 with no safe area: the content of a page without a title starts at 64, under the bar.
const double _top = 64;

/// The room a refreshing page holds open under its bar: [SheenSpace.hit] with [SheenSpace.s] above and below.
const double _room = SheenSpace.hit + 2 * SheenSpace.s;

List<Widget> _rows(int n) => [for (var i = 0; i < n; i++) SizedBox(height: 50, child: Text('row $i'))];

double _rowTop(WidgetTester t) => t.getRect(find.text('row 0')).top;

/// Drags down by [by] from the middle of the window in steps of 10, a frame each, and keeps the finger down.
Future<TestGesture> _pull(WidgetTester t, double by) async {
  final g = await t.startGesture(const Offset(400, 300));
  for (var moved = 0.0; moved < by; moved += 10) {
    await g.moveBy(const Offset(0, 10));
    await t.pump();
  }
  return g;
}

/// Pulls by [by] and lets go.
Future<void> _pullAndRelease(WidgetTester t, double by) async {
  final g = await _pull(t, by);
  await g.up();
}

/// About a second of frames: the spinner turns for ever, so pumpAndSettle would not end while a page refreshes.
Future<void> _frames(WidgetTester t, [int count = 60]) async {
  for (var i = 0; i < count; i++) {
    await t.pump(const Duration(milliseconds: 16));
  }
}

const _refreshAction = CustomSemanticsAction(label: 'Refresh');

SemanticsFinder _withAction(CustomSemanticsAction action) => find.semantics.byPredicate(
  (n) => n.getSemanticsData().customSemanticsActionIds?.contains(CustomSemanticsAction.getIdentifier(action)) ?? false,
);

void main() {
  group('SheenPage.onRefresh', () {
    testWidgets('null by default: the page keeps its list and its physics, and a short page does not move', (t) async {
      await t.pumpWidget(host(SheenPage(children: _rows(3))));
      expect(t.widget<SheenPage>(find.byType(SheenPage)).onRefresh, isNull);
      expect(t.widget<ListView>(find.byType(ListView)).physics, isNull);
      expect(find.byType(CustomScrollView), findsNothing);
      await _pullAndRelease(t, 300);
      await t.pumpAndSettle();
      expect(_rowTop(t), _top);
      expect(find.byType(SheenSpinner), findsNothing);

      await t.pumpWidget(host(SheenPage(centered: const Text('Nothing here'), children: _rows(1))));
      await t.pumpAndSettle();
      expect(t.widget<CustomScrollView>(find.byType(CustomScrollView)).physics, isNull);
    });

    testWidgets('a pull past the trigger calls onRefresh once and holds the spinner open until the future ends', (
      t,
    ) async {
      var calls = 0;
      var pending = Completer<void>();
      await t.pumpWidget(
        host(
          SheenPage(
            onRefresh: () {
              calls++;
              return pending.future;
            },
            children: _rows(3),
          ),
        ),
      );
      expect(_rowTop(t), _top);

      await _pullAndRelease(t, 30);
      await t.pumpAndSettle();
      expect(calls, 0, reason: 'a short pull does not refresh');
      expect(_rowTop(t), _top);

      final g = await _pull(t, 300);
      expect(calls, 1, reason: 'the pull refreshes once it passes the trigger, the finger still down');
      await g.moveBy(const Offset(0, 100));
      await t.pump();
      await g.up();
      await _frames(t);
      expect(calls, 1, reason: 'one call per pull');
      expect(_rowTop(t), moreOrLessEquals(_top + _room), reason: 'the content waits under the held room');
      expect(t.widget<SheenSpinner>(find.byType(SheenSpinner)).value, isNull, reason: 'it turns');

      await _pullAndRelease(t, 300);
      await _frames(t);
      expect(calls, 1, reason: 'a pull while it refreshes does not refresh again');

      pending.complete();
      await t.pumpAndSettle();
      expect(_rowTop(t), _top);
      expect(find.byType(SheenSpinner), findsNothing);

      pending = Completer<void>()..complete();
      await _pullAndRelease(t, 300);
      await t.pumpAndSettle();
      expect(calls, 2, reason: 'a new pull refreshes again');
    });

    testWidgets(
      'a short page and the centered slot pull too',
      (t) async {
        for (final centered in [null, const Text('Nothing here')]) {
          var calls = 0;
          await t.pumpWidget(host(SheenPage(onRefresh: () async => calls++, centered: centered, children: _rows(1))));
          await t.pumpAndSettle();
          expect(
            t.widget<CustomScrollView>(find.byType(CustomScrollView)).physics,
            isA<AlwaysScrollableScrollPhysics>().having((p) => p.parent, 'parent', isA<BouncingScrollPhysics>()),
          );
          await _pullAndRelease(t, 300);
          await t.pumpAndSettle();
          expect(calls, 1, reason: '$defaultTargetPlatform, centered: ${centered != null}');
          expect(_rowTop(t), _top);
        }
      },
      variant: const TargetPlatformVariant({TargetPlatform.android, TargetPlatform.iOS}),
    );

    testWidgets('the spinner draws under the bar and never over the content; the large title does not collapse', (
      t,
    ) async {
      final pending = Completer<void>();
      await t.pumpWidget(host(SheenPage(title: 'Inbox', onRefresh: () => pending.future, children: _rows(3))));
      double small() => t.widget<AnimatedOpacity>(find.byKey(const ValueKey('sheen-page-title'))).opacity;
      final title = t.getRect(find.text('Inbox').first).top;

      final g = await _pull(t, 150);
      final ring = t.getRect(find.byType(SheenSpinner));
      final pulled = t.getRect(find.text('Inbox').first).top - title;
      expect(pulled, greaterThan(40), reason: 'pulled, short of the trigger');
      expect(ring.top, greaterThanOrEqualTo(SheenPage.barBottom), reason: 'under the bar');
      expect(ring.top, greaterThanOrEqualTo(_top), reason: 'under the bar and its edge');
      expect(ring.bottom, lessThanOrEqualTo(t.getRect(find.text('Inbox').first).top), reason: 'over no content');
      expect(t.widget<SheenSpinner>(find.byType(SheenSpinner)).value, closeTo(pulled / 100 * SheenSpinner.arc, .01));
      expect(small(), 0, reason: 'a pull does not collapse the large title');

      await g.moveBy(const Offset(0, 200));
      await t.pump();
      await g.up();
      await _frames(t);
      expect(t.getRect(find.byType(SheenSpinner)).center.dy, moreOrLessEquals(_top + _room / 2), reason: 'held room');
      expect(t.getRect(find.text('Inbox').first).top, moreOrLessEquals(title + _room));
      expect(small(), 0);
      pending.complete();
      await t.pumpAndSettle();
    });

    for (final dir in TextDirection.values) {
      testWidgets('the spinner sits in the middle of the window ($dir)', (t) async {
        final pending = Completer<void>();
        await t.pumpWidget(
          host(
            SheenPage(onRefresh: () => pending.future, children: _rows(3)),
            direction: dir,
          ),
        );
        final g = await _pull(t, 150);
        expect(t.getRect(find.byType(SheenSpinner)).center.dx, moreOrLessEquals(400));
        await g.moveBy(const Offset(0, 200));
        await g.up();
        await _frames(t);
        expect(t.getRect(find.byType(SheenSpinner)).center.dx, moreOrLessEquals(400));
        pending.complete();
        await t.pumpAndSettle();
      });
    }

    testWidgets('after the future the room springs closed and the spinner fades', (t) async {
      final pending = Completer<void>();
      await t.pumpWidget(host(SheenPage(onRefresh: () => pending.future, children: _rows(3))));
      await _pullAndRelease(t, 300);
      await _frames(t);
      expect(_rowTop(t), moreOrLessEquals(_top + _room));
      pending.complete();
      final seen = <double>[];
      for (var i = 0; i < 40; i++) {
        await t.pump(const Duration(milliseconds: 16));
        seen.add(_rowTop(t));
      }
      expect(seen.any((y) => y > _top + 1 && y < _top + _room - 1), isTrue, reason: 'it moves back: $seen');
      await t.pumpAndSettle();
      expect(_rowTop(t), _top);
      expect(find.byType(SheenSpinner), findsNothing);
    });

    testWidgets('with Reduce Motion the spinner still turns, then fades, and the room closes in one step', (t) async {
      final pending = Completer<void>();
      await t.pumpWidget(host(SheenPage(onRefresh: () => pending.future, children: _rows(3)), reduceMotion: true));
      await _pullAndRelease(t, 300);
      await _frames(t);
      expect(_rowTop(t), moreOrLessEquals(_top + _room));
      final turns = find.descendant(of: find.byType(SheenSpinner), matching: find.byType(RotationTransition));
      final before = t.widget<RotationTransition>(turns).turns.value;
      await t.pump(const Duration(milliseconds: 100));
      expect(t.widget<RotationTransition>(turns).turns.value, isNot(before), reason: 'the turning is the message');

      pending.complete();
      final seen = <double>[];
      var faded = false;
      for (var i = 0; i < 40; i++) {
        await t.pump(const Duration(milliseconds: 16));
        seen.add(_rowTop(t));
        final fade = find.ancestor(of: find.byType(SheenSpinner), matching: find.byType(AnimatedOpacity));
        if (fade.evaluate().isNotEmpty && t.widget<AnimatedOpacity>(fade).opacity == 0) faded = true;
      }
      expect(faded, isTrue, reason: 'the spinner fades');
      expect(seen.every((y) => y == _top || (y - (_top + _room)).abs() < .01), isTrue, reason: 'no spring: $seen');
      expect(seen.last, _top);
      expect(find.byType(SheenSpinner), findsNothing);
      expect(t.hasRunningAnimations, isFalse);
    });

    testWidgets('a screen reader refreshes with an action and hears that the page refreshes', (t) async {
      final semantics = t.ensureSemantics();
      var calls = 0;
      final pending = Completer<void>();
      await t.pumpWidget(
        host(
          SheenPage(
            onRefresh: () {
              calls++;
              return pending.future;
            },
            children: _rows(3),
          ),
        ),
      );
      expect(_withAction(_refreshAction), findsOne);

      final g = await _pull(t, 60);
      expect(find.byType(SheenSpinner), findsOneWidget);
      expect(find.bySemanticsLabel('Refreshing'), findsNothing, reason: 'a pull is not announced');
      await g.up();
      await t.pumpAndSettle();
      expect(calls, 0);

      t.semantics.customAction(_withAction(_refreshAction), _refreshAction);
      await t.pump();
      expect(calls, 1);
      await t.pump();
      expect(_rowTop(t), moreOrLessEquals(_top + _room), reason: 'the room opens to show the spinner');
      expect(t.getSemantics(find.byType(SheenSpinner)), matchesSemantics(label: 'Refreshing', isLiveRegion: true));
      t.semantics.customAction(_withAction(_refreshAction), _refreshAction);
      await t.pump();
      expect(calls, 1, reason: 'not while it refreshes');

      pending.complete();
      await t.pumpAndSettle();
      expect(find.bySemanticsLabel('Refreshing'), findsNothing);
      expect(_rowTop(t), _top);
      semantics.dispose();
    });

    testWidgets('the words come from SheenStrings', (t) async {
      final semantics = t.ensureSemantics();
      final pending = Completer<void>();
      const reload = CustomSemanticsAction(label: 'Reload');
      await t.pumpWidget(
        host(
          SheenPage(onRefresh: () => pending.future, children: _rows(3)),
          strings: const SheenStrings(refresh: 'Reload', refreshing: 'Reloading'),
        ),
      );
      expect(_withAction(_refreshAction), findsNothing);
      t.semantics.customAction(_withAction(reload), reload);
      await t.pump();
      await t.pump();
      expect(t.getSemantics(find.byType(SheenSpinner)), matchesSemantics(label: 'Reloading', isLiveRegion: true));
      pending.complete();
      await t.pumpAndSettle();
      semantics.dispose();
    });

    testWidgets('the English words by default', (t) async {
      expect(const SheenStrings().refresh, 'Refresh');
      expect(const SheenStrings().refreshing, 'Refreshing');
      expect(const SheenStrings().copyWith(refresh: 'Reload').refresh, 'Reload');
      expect(const SheenStrings(refreshing: 'Reloading'), isNot(const SheenStrings()));
    });

    testWidgets('no refresh inside a SheenSkeletonScope', (t) async {
      final semantics = t.ensureSemantics();
      var calls = 0;
      await t.pumpWidget(
        host(
          SheenSkeletonScope(
            label: 'Loading',
            child: SheenPage(onRefresh: () async => calls++, children: _rows(3)),
          ),
        ),
      );
      expect(find.byType(ListView), findsOneWidget);
      expect(_withAction(_refreshAction), findsNothing);
      await _pullAndRelease(t, 300);
      await t.pump(const Duration(seconds: 1));
      expect(calls, 0);
      expect(find.byType(SheenSpinner), findsNothing);
      semantics.dispose();
    });

    testWidgets('a controller still collapses the title, and the bottom bar keeps its place', (t) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await t.pumpWidget(
        host(
          SheenPage(
            title: 'Inbox',
            onRefresh: () async {},
            controller: controller,
            bottom: SheenPrimaryButton(label: 'Compose', expand: true, onPressed: () {}),
            children: _rows(40),
          ),
        ),
      );
      double small() => t.widget<AnimatedOpacity>(find.byKey(const ValueKey('sheen-page-title'))).opacity;
      expect(t.getRect(find.byType(SheenPrimaryButton)).bottom, lessThanOrEqualTo(600 - 16));
      controller.jumpTo(300);
      await t.pumpAndSettle();
      expect(small(), 1);
      controller.jumpTo(0);
      await t.pumpAndSettle();
      expect(small(), 0);
      expect(SheenBottomBarSpace.of(t.element(find.text('row 0'))), SheenBottomBarSpace.bar);
    });

    testWidgets('a future that fails still closes the room; the error is reported, not swallowed', (t) async {
      await t.pumpWidget(host(SheenPage(onRefresh: () async => throw StateError('offline'), children: _rows(3))));
      await _pullAndRelease(t, 300);
      await _frames(t, 10);
      expect(t.takeException(), isA<StateError>());
      await t.pumpAndSettle();
      expect(_rowTop(t), _top);
      expect(find.byType(SheenSpinner), findsNothing);
    });
  });
}
