import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

/// Avatar sizes, for [SheenAvatar.size] and the stack of faces in `package:sheen/social.dart`
/// (`SheenAvatarStack.size` and `SheenAvatarStack.overlap`).
///
/// ```dart
/// SheenAvatarStack(names: crew, size: SheenAvatarSize.small, overlap: SheenAvatarSize.smallOverlap)
/// ```
///
/// {@category Content}
abstract final class SheenAvatarSize {
  /// 18 pt: the smallest faces, such as one or two people before a list row's second line
  /// ([SheenListRow.subtitleLeading]). An xs face sets its initials at 9 points, and an xs stack draws a 1.5-point
  /// ring and an 8-point count.
  static const double xs = 18;

  /// 7 pt: how far each [xs] face covers the one before it in a stack.
  static const double xsOverlap = 7;

  /// 30 pt: small faces, such as a stack of people in a card's row. A small face sets its initials at 12 points.
  static const double small = 30;

  /// 8 pt: how far each [small] face covers the one before it in a stack.
  static const double smallOverlap = 8;

  /// 40 pt: the size a [SheenAvatar] takes by default, such as the face at the start of a list row. A medium face sets
  /// its initials at 15 points; a face of a size not named here sets them at 0.38 of its size.
  static const double medium = 40;
}

/// The initials on a [SheenAvatarSize.xs] face: 9 points, half its height.
const double _xsInitials = 9;

/// The initials on a [SheenAvatarSize.small] face: 12 points.
const double _smallInitials = 12;

/// The initials on a [SheenAvatarSize.medium] face: 15 points.
const double _mediumInitials = 15;

/// The initials on a face of any other size: 0.38 of its size.
const double _initialsRatio = .38;

/// The size of the initials on a face [size] points across: 15 on a 40-point face, 12 on 30 and 9 on 18.
double _initialsSize(double size) => switch (size) {
  SheenAvatarSize.xs => _xsInitials,
  SheenAvatarSize.small => _smallInitials,
  SheenAvatarSize.medium => _mediumInitials,
  _ => size * _initialsRatio,
};

/// How many letters of a person's name a [SheenAvatar] shows, for [SheenAvatar.initials] and
/// `SheenAvatarStack.initials` in `package:sheen/social.dart`.
///
/// ```dart
/// SheenAvatar(name: pro.name, size: SheenAvatarSize.small, initials: SheenInitials.one)
/// ```
///
/// {@category Content}
enum SheenInitials {
  /// The first letter of the first word: "M" for "Maria Santos", such as the faces of a team in a list.
  one,

  /// The first letters of the first two words: "MS" for "Maria Santos". A one-word name gives one letter.
  two,
}

/// A person's picture in a circle: the [image] when it loads, else their initials on a tint chosen by their [name]
/// (always the same tint for the same name), else a person glyph.
///
/// ```dart
/// SheenAvatar(name: 'Ada Lovelace', image: NetworkImage(user.photoUrl))
/// ```
///
/// The initials are two letters, or one with [initials] set to [SheenInitials.one], such as the faces of a team in a
/// list; the avatar takes them from [name] itself ([initialsOf]).
///
/// {@category Content}
class SheenAvatar extends StatelessWidget {
  /// An avatar for [name], [size] points across.
  const SheenAvatar({
    super.key,
    this.name,
    this.image,
    this.size = SheenAvatarSize.medium,
    this.semanticLabel,
    this.initials = SheenInitials.two,
  });

  /// The person's name, for the initials, the tint and (by default) screen readers.
  final String? name;

  /// The picture; the initials show while it loads and when it fails.
  final ImageProvider? image;

  /// The diameter.
  final double size;

  /// What a screen reader says; [name] when null.
  final String? semanticLabel;

  /// How many letters of [name] the circle shows: two, the default, or one. A screen reader hears the whole name
  /// either way.
  final SheenInitials initials;

  /// The first letters of the first two words of [name] ([SheenInitials.two]), or of the first word
  /// ([SheenInitials.one]), in capitals.
  ///
  /// A word's letter is its first letter or digit, whole with any marks on it: a word of emoji or punctuation gives
  /// none and is skipped, so "Maria 🌸 Santos" gives "MS", and a name without a letter gives an empty string. Two
  /// Arabic initials are kept apart by a zero-width non-joiner, so they show as two letters, not joined as a word.
  static String initialsOf(String name, {SheenInitials initials = SheenInitials.two}) {
    final letters = [
      for (final word in name.split(_space))
        if (word.characters.where(_letter.hasMatch).firstOrNull case final letter?) letter.toUpperCase(),
    ].take(initials == SheenInitials.one ? 1 : 2).toList();
    return letters.join(letters.any(_joining.hasMatch) ? _nonJoiner : '');
  }

  /// The runs of white space between the words of a name.
  static final RegExp _space = RegExp(r'\s+');

  /// A character that starts with a letter or a digit, in any script.
  static final RegExp _letter = RegExp(r'^[\p{L}\p{N}]', unicode: true);

  /// A letter of a script whose letters join their neighbours: Arabic, Syriac, N'Ko, Mongolian and Adlam.
  static final RegExp _joining = RegExp(
    r'\p{Script=Arabic}|\p{Script=Syriac}|\p{Script=Nko}|\p{Script=Mongolian}|\p{Script=Adlam}',
    unicode: true,
  );

  /// The zero-width non-joiner, which keeps two letters of a joining script apart.
  static const String _nonJoiner = '\u200C';

  /// The tint for [name], from [SheenTint.all] by a stable hash (FNV-1a), the same on every platform.
  static Color tintOf(String name) {
    var h = 0x811c9dc5;
    for (final c in name.trim().toLowerCase().codeUnits) {
      h = ((h ^ c) * 0x01000193) & 0xFFFFFFFF;
    }
    return SheenTint.all[h % SheenTint.all.length];
  }

  @override
  Widget build(BuildContext context) {
    final n = name?.trim() ?? '';
    final letters = initialsOf(n, initials: initials);
    // a name with no letter, such as one of emoji, gets the person glyph on the track, as no name does
    final fallback = DecoratedBox(
      decoration: BoxDecoration(color: letters.isEmpty ? context.sheen.colors.track : tintOf(n)),
      child: Center(
        child: letters.isEmpty
            ? SheenIcon(SheenIcons.userFill, size: size * .55, color: context.sheen.colors.textTertiary)
            : MediaQuery.withNoTextScaling(
                child: Text(
                  letters,
                  style: context.sheen.type.headline.copyWith(
                    fontSize: _initialsSize(size),
                    fontWeight: SheenWeight.bold,
                    height: 1,
                    letterSpacing: 0,
                    color: const Color(0xFFFFFFFF),
                  ),
                ),
              ),
      ),
    );
    // inside a SheenSkeletonScope, a circle of the avatar's size: no picture, no initials
    return SheenSkeletonBlock(
      shape: const CircleBorder(),
      child: Semantics(
        image: true,
        label: semanticLabel ?? (n.isEmpty ? null : n),
        excludeSemantics: true,
        child: SizedBox.square(
          dimension: size,
          child: ClipOval(
            child: image == null
                ? fallback
                : Image(
                    image: image!,
                    fit: BoxFit.cover,
                    frameBuilder: (context, child, frame, sync) => frame == null && !sync ? fallback : child,
                    errorBuilder: (context, error, stack) => fallback,
                  ),
          ),
        ),
      ),
    );
  }
}
