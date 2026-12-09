import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';
import 'package:sheen/social.dart';

import '../helpers.dart';

/// The zero-width non-joiner that keeps two Arabic initials apart.
const _zwnj = '\u200C';

/// The fill of the circle behind the initials.
Color _fill(WidgetTester t) => t
    .widgetList<DecoratedBox>(find.descendant(of: find.byType(SheenAvatar), matching: find.byType(DecoratedBox)))
    .map((b) => (b.decoration as BoxDecoration).color)
    .whereType<Color>()
    .first;

void main() {
  group('SheenAvatar.initialsOf', () {
    test('two letters by default: the first letters of the first two words, as before', () {
      expect(SheenAvatar.initialsOf('Maria Santos'), 'MS');
      expect(SheenAvatar.initialsOf('Maria Santos', initials: SheenInitials.two), 'MS');
      expect(SheenAvatar.initialsOf('Øyvind Šimek'), 'ØŠ');
    });

    test('one letter: the first letter of the first word', () {
      expect(SheenAvatar.initialsOf('Maria Santos', initials: SheenInitials.one), 'M');
      expect(SheenAvatar.initialsOf('joy reyes', initials: SheenInitials.one), 'J');
      expect(SheenAvatar.initialsOf('Øyvind Šimek', initials: SheenInitials.one), 'Ø');
    });

    test('a one-word name gives one letter either way', () {
      expect(SheenAvatar.initialsOf('Plato'), 'P');
      expect(SheenAvatar.initialsOf('Plato', initials: SheenInitials.one), 'P');
    });

    test('extra spaces, tabs and line breaks are not words', () {
      expect(SheenAvatar.initialsOf('  maria \t  santos\n'), 'MS');
      expect(SheenAvatar.initialsOf('   maria   santos ', initials: SheenInitials.one), 'M');
      expect(SheenAvatar.initialsOf('   '), '');
      expect(SheenAvatar.initialsOf('', initials: SheenInitials.one), '');
    });

    test('Arabic: one letter as it is, two kept apart by a zero-width non-joiner so they do not join into a word', () {
      expect(SheenAvatar.initialsOf('مريم سعيد', initials: SheenInitials.one), 'م');
      expect(SheenAvatar.initialsOf('مريم سعيد'), 'م$_zwnjس');
      expect(SheenAvatar.initialsOf('  مريم   سعيد  '), 'م$_zwnjس');
      expect(SheenAvatar.initialsOf('مريم'), 'م');
      // a Latin name keeps its plain two letters
      expect(SheenAvatar.initialsOf('Maria Santos'), isNot(contains(_zwnj)));
    });

    test('emoji are not letters: a word of emoji is skipped, a word that starts with one gives its first letter', () {
      expect(SheenAvatar.initialsOf('👩‍🔧 Maria Santos'), 'MS');
      expect(SheenAvatar.initialsOf('Maria 🌸 Santos'), 'MS');
      expect(SheenAvatar.initialsOf('🌸Maria Santos', initials: SheenInitials.one), 'M');
      expect(SheenAvatar.initialsOf('🇦🇪 Team'), 'T');
      expect(SheenAvatar.initialsOf('🦊'), '');
      expect(SheenAvatar.initialsOf('🦊 🌸', initials: SheenInitials.one), '');
    });

    test('a letter with a combining mark stays whole', () {
      // "Åsa Berg" with the ring as a separate combining mark
      expect(SheenAvatar.initialsOf('Åsa Berg'), 'ÅB');
      expect(SheenAvatar.initialsOf('Åsa Berg', initials: SheenInitials.one), 'Å');
    });
  });

  group('SheenAvatar.initials', () {
    testWidgets('two letters by default, one with SheenInitials.one', (t) async {
      await t.pumpWidget(host(const SheenAvatar(name: 'Maria Santos', size: SheenAvatarSize.small)));
      expect(find.text('MS'), findsOneWidget);
      await t.pumpWidget(
        host(const SheenAvatar(name: 'Maria Santos', size: SheenAvatarSize.small, initials: SheenInitials.one)),
      );
      expect(find.text('M'), findsOneWidget);
      expect(find.text('MS'), findsNothing);
    });

    testWidgets('a screen reader hears the whole name with one letter shown, as with two', (t) async {
      final handle = t.ensureSemantics();
      for (final initials in SheenInitials.values) {
        await t.pumpWidget(host(SheenAvatar(name: 'Maria Santos', initials: initials)));
        expect(
          t.getSemantics(find.byType(SheenAvatar)),
          matchesSemantics(label: 'Maria Santos', isImage: true),
          reason: '$initials',
        );
      }
      handle.dispose();
    });

    testWidgets('the same tint for the same name, whatever the letters', (t) async {
      await t.pumpWidget(host(const SheenAvatar(name: 'Maria Santos', initials: SheenInitials.one)));
      expect(_fill(t), SheenAvatar.tintOf('Maria Santos'));
    });

    testWidgets('right to left the one letter sits in the middle of the circle', (t) async {
      await t.pumpWidget(
        host(
          const SheenAvatar(name: 'Maria Santos', size: SheenAvatarSize.small, initials: SheenInitials.one),
          direction: TextDirection.rtl,
        ),
      );
      expect(find.text('M'), findsOneWidget);
      final circle = t.getCenter(find.byType(SheenAvatar)), letter = t.getCenter(find.text('M'));
      expect((letter - circle).distance, lessThan(.5));
      expect(t.getSize(find.byType(SheenAvatar)), const Size.square(SheenAvatarSize.small));
    });

    testWidgets('an Arabic name shows its first letter alone', (t) async {
      await t.pumpWidget(
        host(
          const SheenAvatar(name: 'مريم سعيد', initials: SheenInitials.one),
          direction: TextDirection.rtl,
        ),
      );
      expect(find.text('م'), findsOneWidget);
    });

    testWidgets('a name of emoji only shows the person glyph on the track, as no name does', (t) async {
      await t.pumpWidget(host(const SheenAvatar(name: '🦊')));
      expect(find.byType(Text), findsNothing);
      expect(find.byWidgetPredicate((w) => w is SheenIcon && w.name == SheenIcons.userFill), findsOneWidget);
      expect(_fill(t), t.element(find.byType(SheenAvatar)).sheen.colors.track);
      // a screen reader still hears the name
      final handle = t.ensureSemantics();
      await t.pump();
      expect(t.getSemantics(find.byType(SheenAvatar)), matchesSemantics(label: '🦊', isImage: true));
      handle.dispose();
    });
  });

  group('SheenAvatarStack.initials', () {
    testWidgets('two letters on each face by default, one with SheenInitials.one', (t) async {
      const names = ['Maria Santos', 'Joy Reyes'];
      await t.pumpWidget(host(const SheenAvatarStack(names: names, size: SheenAvatarSize.small)));
      expect(find.text('MS'), findsOneWidget);
      expect(find.text('JR'), findsOneWidget);
      await t.pumpWidget(
        host(const SheenAvatarStack(names: names, size: SheenAvatarSize.small, initials: SheenInitials.one)),
      );
      expect(find.text('M'), findsOneWidget);
      expect(find.text('J'), findsOneWidget);
      for (final face in t.widgetList<SheenAvatar>(find.byType(SheenAvatar))) {
        expect(face.initials, SheenInitials.one);
      }
    });

    testWidgets('the stack still reads every name', (t) async {
      final handle = t.ensureSemantics();
      await t.pumpWidget(
        host(const SheenAvatarStack(names: ['Maria Santos', 'Joy Reyes'], initials: SheenInitials.one)),
      );
      expect(find.bySemanticsLabel('Maria Santos, Joy Reyes'), findsOneWidget);
      expect(find.bySemanticsLabel('M'), findsNothing);
      handle.dispose();
    });
  });
}
