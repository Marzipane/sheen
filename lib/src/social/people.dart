import 'package:flutter/widgets.dart';
import 'package:sheen/music.dart';
import 'package:sheen/sheen.dart';

import 'strings.dart';

/// What a person is doing, as their avatar shows it.
///
/// {@category Social}
enum SheenPresence {
  /// Nothing shown.
  none,

  /// A green dot.
  online,

  /// A badge in the accent with moving playing bars.
  playing,
}

/// A [SheenAvatar] with the person's [presence]: a green dot when online, playing bars while they listen.
///
/// ```dart
/// SheenPresenceAvatar(name: friend.username, presence: friend.listening ? SheenPresence.playing : SheenPresence.none)
/// ```
///
/// {@category Social}
class SheenPresenceAvatar extends StatelessWidget {
  /// An avatar for [name], [size] points across.
  const SheenPresenceAvatar({super.key, this.name, this.image, this.size = 44, this.presence = SheenPresence.none});

  /// The person's name.
  final String? name;

  /// Their picture.
  final ImageProvider? image;

  /// The diameter.
  final double size;

  /// What the mark shows.
  final SheenPresence presence;

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    final s = SheenSocialStrings.of(context);
    final avatar = SheenAvatar(name: name, image: image, size: size);
    if (presence == SheenPresence.none) return avatar;
    final ring = Border.all(color: t.colors.background, width: 2.5);
    final mark = presence == SheenPresence.online
        ? Semantics(
            label: s.online,
            child: Container(
              width: (size * .3).clamp(10, 16),
              height: (size * .3).clamp(10, 16),
              decoration: BoxDecoration(color: t.colors.success, shape: BoxShape.circle, border: ring),
            ),
          )
        : Semantics(
            label: s.listening,
            child: Container(
              width: (size * .42).clamp(18, 26),
              height: (size * .42).clamp(18, 26),
              decoration: BoxDecoration(color: t.colors.accent, shape: BoxShape.circle, border: ring),
              alignment: Alignment.center,
              child: SheenPlayingBars(size: 9, color: t.colors.onAccent, semanticLabel: ''),
            ),
          );
    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          avatar,
          PositionedDirectional(
            end: presence == SheenPresence.playing ? -3 : -1,
            bottom: presence == SheenPresence.playing ? -3 : -1,
            child: mark,
          ),
        ],
      ),
    );
  }
}

/// The ring around each circle of a [SheenAvatarStack].
const double _ring = 2;

/// The ring around each circle of a stack of [SheenAvatarSize.xs] faces.
const double _xsRing = 1.5;

/// The count of a stack of [SheenAvatarSize.xs] faces: 8 points, where other sizes take 0.35 of theirs.
const double _xsCount = 8;

/// Two to four avatars overlapping, for a group chat or the people listening together.
///
/// With [moreLabel], a stack of more than [max] people ends in a circle that counts the rest: six people with `max: 3`
/// show two faces and "+4".
///
/// A 2-point ring in the colour of the ground sets each circle apart from the one it covers: the fill of the
/// [SheenCard] or [SheenListGroup] the stack sits in ([SheenGround]), else the page's background. A stack of
/// [SheenAvatarSize.xs] faces, such as the people before a list row's second line, draws a 1.5-point ring and sets its
/// count at 8 points.
///
/// Inside a [SheenSkeletonScope] each face and the count are circles in the track colour, still ringed, and a screen
/// reader hears nothing of the stack.
///
/// ```dart
/// SheenAvatarStack(
///   names: people,
///   size: SheenAvatarSize.small,
///   overlap: SheenAvatarSize.smallOverlap,
///   moreLabel: (n) => '+$n',
/// )
/// ```
///
/// {@category Social}
class SheenAvatarStack extends StatelessWidget {
  /// Avatars for [names]: the first [max] faces, or with [moreLabel] `max - 1` faces and a count.
  const SheenAvatarStack({
    super.key,
    required this.names,
    this.size = 28,
    this.max = 3,
    this.moreLabel,
    this.overlap,
    this.initials = SheenInitials.two,
  }) : assert(overlap == null || (overlap >= 0 && overlap < size), 'overlap must be at least 0 and less than size');

  /// The people's names.
  final List<String> names;

  /// How many letters of each name its face shows: two, the default, or one ([SheenAvatar.initials]).
  final SheenInitials initials;

  /// Each avatar's diameter, such as [SheenAvatarSize.small].
  final double size;

  /// How far each circle covers the one before it, in points, at least 0 and less than [size]; 0.32 × [size] when
  /// null. [SheenAvatarSize.smallOverlap] goes with [SheenAvatarSize.small], and [SheenAvatarSize.xsOverlap] with
  /// [SheenAvatarSize.xs]. Each later circle is drawn on top of the one before.
  final double? overlap;

  /// How many circles at most, the count included.
  final int max;

  /// The text of the last circle for the number of people it stands for, such as `(n) => '+$n'`. With it, a stack of
  /// more than [max] people shows `max - 1` faces and this count in the muted surface colour. Without it, the stack
  /// shows the first [max] faces and no count.
  final String Function(int hidden)? moreLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    final room = max < 0 ? 0 : max;
    final counts = moreLabel != null && names.length > room && room > 0;
    final shown = names.take(counts ? room - 1 : room).toList();
    final circles = shown.length + (counts ? 1 : 0);
    final step = overlap == null ? size * .68 : size - overlap!;
    final xs = size == SheenAvatarSize.xs;
    final fontSize = xs ? _xsCount : size * .35;
    Widget ringed(Widget child) => DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: SheenGround.of(context), width: xs ? _xsRing : _ring),
      ),
      child: child,
    );
    // inside a SheenSkeletonScope the faces and the count are circles, and the stack says nothing
    return ExcludeSemantics(
      excluding: SheenSkeletonScope.pulseOf(context) != null,
      child: Semantics(
        label: names.join(', '),
        excludeSemantics: true,
        child: SizedBox(
          width: circles == 0 ? 0 : size + step * (circles - 1),
          height: size,
          child: Stack(
            children: [
              for (var i = 0; i < shown.length; i++)
                PositionedDirectional(
                  start: step * i,
                  child: ringed(SheenAvatar(name: shown[i], size: size, initials: initials)),
                ),
              if (counts)
                PositionedDirectional(
                  start: step * shown.length,
                  child: ringed(
                    SheenSkeletonBlock(
                      shape: const CircleBorder(),
                      child: SizedBox.square(
                        key: const ValueKey('sheen-avatar-more'),
                        dimension: size,
                        child: DecoratedBox(
                          decoration: BoxDecoration(color: t.colors.surfaceMuted, shape: BoxShape.circle),
                          child: Center(
                            child: MediaQuery.withNoTextScaling(
                              child: Text(
                                moreLabel!(names.length - shown.length),
                                maxLines: 1,
                                softWrap: false,
                                style: t.type.headline.copyWith(
                                  fontSize: fontSize,
                                  fontWeight: SheenWeight.bold,
                                  height: 1,
                                  letterSpacing: fontSize * -.02,
                                  color: t.colors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
