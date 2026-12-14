import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';
import 'package:sheen/social.dart';

import '../helpers.dart';

const _block = ValueKey('sheen-skeleton-block');

/// The skeleton block standing for the widget [of] finds: the nearest block above it.
Finder _blockOf(Finder of) => find.ancestor(of: of, matching: find.byKey(_block)).first;

ShapeDecoration _decorationOf(WidgetTester t, Finder block) =>
    t.widget<DecoratedBox>(find.descendant(of: block, matching: find.byType(DecoratedBox)).first).decoration
        as ShapeDecoration;

/// The 7-point corners of a block that keeps no shape of its own.
final _corners = RoundedRectangleBorder(borderRadius: BorderRadius.circular(7));

/// Checks that [block] is drawn in the track colour with [shape], and that what it stands for is hidden.
void _expectBlock(WidgetTester t, Finder block, ShapeBorder shape) {
  final d = _decorationOf(t, block);
  expect(d.color, SheenColors.light().track);
  expect(d.shape, shape);
  expect(t.widget<Visibility>(find.descendant(of: block, matching: find.byType(Visibility)).first).visible, isFalse);
}

/// Checks that no node a screen reader reaches carries [text], and that the scope says its label.
void _expectSilent(String text) {
  expect(find.semantics.byPredicate((n) => n.label.contains(text)), findsNothing, reason: text);
  expect(find.semantics.byLabel('Loading'), findsOneWidget);
}

Widget _scoped(Widget child) => host(SheenSkeletonScope(label: 'Loading', child: child));

/// An image that never arrives.
class _PendingImage extends ImageProvider<_PendingImage> {
  const _PendingImage();

  @override
  Future<_PendingImage> obtainKey(ImageConfiguration configuration) => SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(_PendingImage key, ImageDecoderCallback decode) =>
      OneFrameImageStreamCompleter(Completer<ImageInfo>().future);
}

void main() {
  testWidgets('a switch: a capsule of its own size in the track colour with no knob, no taps, nothing to read', (
    t,
  ) async {
    final h = t.ensureSemantics();
    var changes = 0;
    await t.pumpWidget(_scoped(SheenSwitch(value: true, onChanged: (_) => changes++, semanticLabel: 'Wi-Fi')));
    final block = _blockOf(find.byType(AnimatedContainer));
    expect(t.getSize(block), const Size(51, 31));
    _expectBlock(t, block, const StadiumBorder());
    await t.tap(find.byType(SheenSwitch), warnIfMissed: false);
    expect(changes, 0);
    _expectSilent('Wi-Fi');
    h.dispose();
  });

  testWidgets('chips: blocks of the capsule\'s size with 7-point corners, at either size and with a glyph alone', (
    t,
  ) async {
    final h = t.ensureSemantics();
    var taps = 0;
    await t.pumpWidget(
      _scoped(
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SheenChip(label: 'Today', selected: true, onTap: () => taps++),
            SheenChip(
              label: 'Price',
              icon: SheenIcons.sliders,
              menu: true,
              selected: false,
              size: SheenChipSize.small,
              onTap: () => taps++,
            ),
            SheenChip.iconOnly(
              icon: SheenIcons.sliders,
              semanticLabel: 'Filters',
              selected: false,
              onTap: () => taps++,
            ),
            const SheenChip(label: 'Closed', selected: false, onTap: null),
          ],
        ),
      ),
    );
    final faces = find.byKey(const ValueKey('sheen-chip-face'));
    expect(faces, findsNWidgets(4));
    final heights = <double>[];
    for (var i = 0; i < 4; i++) {
      final block = _blockOf(faces.at(i));
      expect(t.getRect(block), t.getRect(faces.at(i)), reason: 'chip $i');
      _expectBlock(t, block, _corners);
      heights.add(t.getSize(block).height);
    }
    expect(heights, [36, 34, 36, 36]);
    expect(t.getSize(_blockOf(faces.at(2))).width, 38);
    // a disabled chip's block is not dimmed
    for (final o in t.widgetList<Opacity>(find.ancestor(of: faces.at(3), matching: find.byType(Opacity)))) {
      expect(o.opacity, 1);
    }
    for (var i = 0; i < 3; i++) {
      await t.tap(faces.at(i), warnIfMissed: false);
    }
    expect(taps, 0);
    for (final label in ['Today', 'Price', 'Filters', 'Closed']) {
      _expectSilent(label);
    }
    h.dispose();
  });

  testWidgets('an avatar: a circle of its size in the track colour, no initials, nothing to read', (t) async {
    final h = t.ensureSemantics();
    await t.pumpWidget(_scoped(const SheenAvatar(name: 'Sam Lee', size: 40)));
    final block = _blockOf(find.text('SL'));
    expect(t.getSize(block), const Size.square(40));
    _expectBlock(t, block, const CircleBorder());
    _expectSilent('Sam Lee');
    h.dispose();
  });

  testWidgets('an avatar stack: each face and the count a circle, the stack says nothing', (t) async {
    final h = t.ensureSemantics();
    await t.pumpWidget(
      _scoped(
        SheenAvatarStack(
          names: const ['Sam Lee', 'Ana Ruiz', 'Lea Kim'],
          size: SheenAvatarSize.small,
          max: 2,
          moreLabel: (n) => '+$n',
        ),
      ),
    );
    final face = _blockOf(find.text('SL')), more = _blockOf(find.text('+2'));
    for (final block in [face, more]) {
      expect(t.getSize(block), const Size.square(SheenAvatarSize.small));
      _expectBlock(t, block, const CircleBorder());
    }
    _expectSilent('Sam Lee');
    h.dispose();
  });

  for (final look in SheenFieldLook.values) {
    testWidgets('a text field ($look): the box a block or, inset, lines in it; no focus, no taps, nothing to read', (
      t,
    ) async {
      final h = t.ensureSemantics();
      final focus = FocusNode();
      addTearDown(focus.dispose);
      final text = TextEditingController(text: 'name@example.com');
      addTearDown(text.dispose);
      var taps = 0;
      Widget field() => SizedBox(
        width: 320,
        child: SheenTextField(
          label: 'Email',
          controller: text,
          focusNode: focus,
          look: look,
          error: 'Required',
          onTap: () => taps++,
        ),
      );
      await t.pumpWidget(host(field()));
      final live = t.getRect(find.byType(SheenTextField));
      await t.pumpWidget(_scoped(field()));
      final whole = t.getRect(find.byType(SheenTextField));
      expect(whole, live, reason: 'a skeleton field keeps the field\'s size');
      // above, the box is a block of its size; inset, the box stays drawn with its lines in it
      // (skeleton_inset_field_test.dart)
      final box = switch (look) {
        SheenFieldLook.above => _blockOf(find.byType(EditableText)),
        SheenFieldLook.inset =>
          find.descendant(of: find.byType(SheenTextField), matching: find.byType(DecoratedBox)).first,
      };
      if (look == SheenFieldLook.above) _expectBlock(t, box, _corners);
      expect(t.getSize(box).width, 320);
      expect(t.getSize(box).height, greaterThanOrEqualTo(50));
      // the error under the box: a line as wide as the field
      final error = _blockOf(find.text('Required'));
      expect(t.getRect(error).width, 320);
      expect(t.getRect(error).top, t.getRect(box).bottom + 6);
      if (look == SheenFieldLook.above) {
        // the label over the box: a line as wide as the field, 6 over the box
        final label = _blockOf(find.text('Email'));
        expect(t.getRect(label).width, 320);
        expect(t.getSize(label).height, t.getSize(find.text('Email')).height);
        expect(t.getRect(box).top, t.getRect(label).bottom + 6);
        _expectBlock(t, label, _corners);
      } else {
        // the box is no block; the label is a line 10 inside its top
        expect(t.getRect(box).top, whole.top);
        expect(find.ancestor(of: box, matching: find.byKey(_block)), findsNothing);
        final label = _blockOf(find.text('Email'));
        expect(t.getRect(label).top, t.getRect(box).top + 10);
        _expectBlock(t, label, _corners);
      }
      await t.tap(find.byType(EditableText), warnIfMissed: false);
      focus.requestFocus();
      await t.pump();
      expect(focus.hasFocus, isFalse);
      expect(taps, 0);
      _expectSilent('Email');
      _expectSilent('Required');
      h.dispose();
    });
  }

  testWidgets('a password field: the box a block, its eye button hidden inside it and inert', (t) async {
    final h = t.ensureSemantics();
    final text = TextEditingController(text: 'secret');
    addTearDown(text.dispose);
    await t.pumpWidget(
      _scoped(
        SizedBox(
          width: 320,
          child: SheenPasswordField(label: 'Password', controller: text),
        ),
      ),
    );
    final eye = find.byWidgetPredicate((w) => w is SheenIcon && w.name == SheenIcons.eye);
    final box = _blockOf(eye);
    expect(t.element(box), same(t.element(_blockOf(find.byType(EditableText)))));
    _expectBlock(t, box, _corners);
    await t.tap(eye, warnIfMissed: false);
    await t.pump();
    expect(t.widget<EditableText>(find.byType(EditableText)).obscureText, isTrue);
    _expectSilent('Password');
    _expectSilent(const SheenStrings().showPassword);
    h.dispose();
  });

  for (final dir in TextDirection.values) {
    testWidgets('a key-value card: labels and values blocks of their own size, the values at the end ($dir)', (
      t,
    ) async {
      final h = t.ensureSemantics();
      var taps = 0;
      Widget card() => SizedBox(
        width: 360,
        child: SheenKeyValueCard(
          rows: [
            const SheenKeyValue('Reference', 'RT-20418'),
            SheenKeyValue('Total', '120.00', was: '150.00', onTap: () => taps++),
          ],
        ),
      );
      await t.pumpWidget(host(card(), direction: dir));
      // the far side of the row: the label's inset, mirrored
      final edge = t.getRect(find.byType(SheenKeyValueCard));
      final label = t.getRect(find.text('Reference'));
      final end = dir == TextDirection.ltr
          ? edge.right - (label.left - edge.left)
          : edge.left + (edge.right - label.right);
      final live = t.getSize(find.byType(SheenKeyValueCard));
      await t.pumpWidget(
        host(
          SheenSkeletonScope(label: 'Loading', child: card()),
          direction: dir,
        ),
      );
      expect(t.getSize(find.byType(SheenKeyValueCard)), live);
      for (final text in ['Reference', 'Total', 'RT-20418', '120.00', '150.00']) {
        final block = _blockOf(find.text(text));
        expect(t.getSize(block), t.getSize(find.text(text)), reason: text);
        _expectBlock(t, block, _corners);
      }
      for (final value in ['RT-20418', '120.00', '150.00']) {
        final block = t.getRect(_blockOf(find.text(value)));
        // the value's own width, not the row's
        expect(block.width, lessThan(edge.width / 2), reason: value);
        expect(dir == TextDirection.ltr ? block.right : block.left, end, reason: value);
      }
      await t.tap(find.text('120.00'), warnIfMissed: false);
      expect(taps, 0);
      _expectSilent('Reference');
      _expectSilent('Total');
      h.dispose();
    });
  }

  testWidgets('a choice group: rows as skeletons with no check, and no radio for a screen reader', (t) async {
    final h = t.ensureSemantics();
    var picks = 0;
    await t.pumpWidget(
      _scoped(
        SizedBox(
          width: 360,
          child: SheenChoiceGroup<String>(
            current: 'card',
            choices: const [
              SheenChoice(value: 'card', title: 'Card', icon: SheenIcons.card),
              SheenChoice(value: 'cash', title: 'Cash'),
            ],
            onPick: (_) => picks++,
          ),
        ),
      ),
    );
    expect(t.getSize(_blockOf(find.text('Card'))).height, t.getSize(find.text('Card')).height);
    final check = find.byWidgetPredicate((w) => w is SheenIcon && w.name == SheenIcons.check);
    expect(t.widget<Visibility>(find.ancestor(of: check, matching: find.byType(Visibility)).first).visible, isFalse);
    await t.tap(find.text('Card'), warnIfMissed: false);
    expect(picks, 0);
    expect(
      find.semantics.byPredicate((n) => n.getSemanticsData().flagsCollection.isInMutuallyExclusiveGroup),
      findsNothing,
    );
    expect(find.semantics.byPredicate((n) => n.getSemanticsData().role == SemanticsRole.radioGroup), findsNothing);
    _expectSilent('Card');
    h.dispose();
  });

  testWidgets('a stat row: each figure a block as wide as its tile, the labels stay, the tiles say nothing', (t) async {
    final h = t.ensureSemantics();
    await t.pumpWidget(
      _scoped(
        const SizedBox(
          width: 360,
          child: SheenStatRow(
            stats: [
              SheenStat(value: '12', label: 'Done'),
              SheenStat(value: '3', label: 'Left'),
            ],
          ),
        ),
      ),
    );
    final tiles = find.byKey(const ValueKey('sheen-stat-tile'));
    for (final (i, value) in ['12', '3'].indexed) {
      final tile = t.getRect(tiles.at(i)), block = _blockOf(find.text(value));
      expect(t.getRect(block).left, tile.left + SheenSpace.m);
      expect(t.getRect(block).width, tile.width - 2 * SheenSpace.m);
      expect(t.getSize(block).height, t.getSize(find.text(value)).height);
      _expectBlock(t, block, _corners);
    }
    for (final label in ['Done', 'Left']) {
      expect(find.ancestor(of: find.text(label), matching: find.byKey(_block)), findsNothing);
    }
    _expectSilent('Done');
    h.dispose();
  });

  testWidgets('a photo card: a block of its size with the photo\'s corners, no caption, no taps', (t) async {
    final h = t.ensureSemantics();
    var taps = 0;
    await t.pumpWidget(
      _scoped(
        SizedBox(
          width: 320,
          child: SheenPhotoCard(image: const _PendingImage(), title: 'Living room', onTap: () => taps++),
        ),
      ),
    );
    final block = _blockOf(find.text('Living room'));
    expect(t.getSize(block), const Size(320, 120));
    _expectBlock(t, block, RoundedRectangleBorder(borderRadius: BorderRadius.circular(SheenRadius.photo)));
    await t.tap(find.byType(SheenPhotoCard), warnIfMissed: false);
    expect(taps, 0);
    _expectSilent('Living room');
    h.dispose();
  });

  testWidgets('a day calendar: weekday heads blocks as wide as their columns, the days drawn but inert', (t) async {
    final h = t.ensureSemantics();
    final days = <DateTime>[];
    await t.pumpWidget(
      _scoped(
        SizedBox(
          width: 340,
          child: SheenDayCalendar(
            month: DateTime(2026, 10),
            picked: DateTime(2026, 10, 12),
            weekdayLabels: const ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
            onDay: days.add,
          ),
        ),
      ),
    );
    final day = find.byKey(const ValueKey('sheen-day-calendar-12'));
    final head = _blockOf(find.text('M'));
    expect(t.getRect(head).width, t.getRect(day).width);
    expect(t.getSize(head).height, t.getSize(find.text('M')).height);
    _expectBlock(t, head, _corners);
    expect(find.ancestor(of: find.text('12'), matching: find.byKey(_block)), findsNothing);
    await t.tap(day, warnIfMissed: false);
    expect(days, isEmpty);
    expect(find.semantics.byLabel('12'), findsNothing);
    expect(find.semantics.byLabel('Loading'), findsOneWidget);
    h.dispose();
  });

  testWidgets('a check box: a block of its box with 7-point corners, undimmed, no taps, nothing to read', (t) async {
    final h = t.ensureSemantics();
    var changes = 0;
    await t.pumpWidget(
      _scoped(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SheenCheckBox(value: true, onChanged: (_) => changes++, semanticLabel: 'Photos'),
            const SheenCheckBox(value: false, onChanged: null, semanticLabel: 'Video'),
          ],
        ),
      ),
    );
    final boxes = find.byKey(const ValueKey('sheen-check-box'));
    for (var i = 0; i < 2; i++) {
      final block = _blockOf(boxes.at(i));
      expect(t.getSize(block), const Size.square(SheenControlSize.check));
      expect(t.getRect(block).center, t.getRect(find.byType(SheenCheckBox).at(i)).center);
      _expectBlock(t, block, RoundedRectangleBorder(borderRadius: BorderRadius.circular(SheenRadius.check)));
      for (final o in t.widgetList<Opacity>(find.ancestor(of: block, matching: find.byType(Opacity)))) {
        expect(o.opacity, 1);
      }
    }
    await t.tap(find.byType(SheenCheckBox).first, warnIfMissed: false);
    expect(changes, 0);
    _expectSilent('Photos');
    _expectSilent('Video');
    h.dispose();
  });

  for (final hero in SheenStatusHero.values) {
    testWidgets('a status header ($hero): the glyph\'s shape a block, the title and message blocks of their size', (
      t,
    ) async {
      final h = t.ensureSemantics();
      await t.pumpWidget(
        _scoped(
          SizedBox(
            width: 360,
            child: SheenStatusHeader(
              icon: SheenIcons.check,
              hero: hero,
              title: 'Request sent',
              message: 'We reply within a day.',
            ),
          ),
        ),
      );
      final glyph = _blockOf(find.byType(SheenIcon));
      final (side, shape) = switch (hero) {
        SheenStatusHero.circle => (72.0, const CircleBorder() as ShapeBorder),
        SheenStatusHero.tile => (96.0, RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
      };
      expect(t.getSize(glyph), Size.square(side));
      _expectBlock(t, glyph, shape);
      for (final text in ['Request sent', 'We reply within a day.']) {
        final block = _blockOf(find.text(text));
        expect(t.getSize(block), t.getSize(find.text(text)), reason: text);
        expect(t.getSize(block).width, lessThan(360 - 2 * SheenSpace.s), reason: text);
        expect(t.getRect(block).center.dx, moreOrLessEquals(t.getRect(glyph).center.dx), reason: text);
        _expectBlock(t, block, _corners);
      }
      _expectSilent('Request sent');
      _expectSilent('We reply');
      h.dispose();
    });
  }

  testWidgets('the new blocks pulse with the scope, as the others do', (t) async {
    final text = TextEditingController();
    addTearDown(text.dispose);
    await t.pumpWidget(
      _scoped(
        SizedBox(
          width: 320,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SheenSwitch(value: false, onChanged: (_) {}, semanticLabel: 'Wi-Fi'),
              SheenChip(label: 'Today', selected: false, onTap: () {}),
              const SheenAvatar(name: 'Sam Lee'),
              SheenTextField(label: 'Email', controller: text),
              const SheenStatusPill(label: 'Booked'),
            ],
          ),
        ),
      ),
    );
    final pulses = {for (final f in t.widgetList<FadeTransition>(find.byKey(_block))) f.opacity};
    expect(pulses, hasLength(1), reason: 'every block fades with the one pulse of the scope');
    await t.pump(const Duration(milliseconds: 700));
    expect(pulses.single.value, moreOrLessEquals(.55, epsilon: .001));
  });
}
