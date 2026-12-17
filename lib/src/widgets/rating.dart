import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

/// A star class: [count] filled stars in the rating colour, read as one label. To let someone pick a number of stars,
/// use a [SheenStarInput].
///
/// {@category Content}
class SheenStarRating extends StatelessWidget {
  /// [count] stars.
  const SheenStarRating({super.key, required this.count, required this.semanticLabel, this.size = 12});

  /// The number of stars.
  final int count;

  /// What a screen reader says, such as "4 stars".
  final String semanticLabel;

  /// The star size.
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.sheen.colors.rating;
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < count; i++) ...[
            if (i > 0) const SizedBox(width: 1),
            SheenIcon(SheenIcons.star, size: size, filled: true, color: c),
          ],
        ],
      ),
    );
  }
}

/// Stars to tap for a rating, such as a rating of a visit: [max] filled star glyphs of [size] points in a row,
/// [SheenSpace.s] apart and centred in the width the input gets. The first [value] stars take the rating colour, the
/// rest the track colour, and the first star sits at the start of the text direction (the right in Arabic).
///
/// A tap on a star picks its number and gives a light haptic; a tap on the star already picked changes nothing. Each
/// star lays out in a tap area at least [SheenSpace.hit] square with the glyph in the middle, so the input stands
/// 44 points high, and the areas of 40-point stars stand 4 points apart so their glyphs keep the 8 between them.
///
/// A screen reader hears a radio group: one radio button per star, named by [starLabel], the star at [value]
/// selected. With [onChanged] null the stars dim to [SheenOpacity.disabled], take no taps and read disabled. Inside a
/// [SheenSkeletonScope] every star keeps its shape in the track colour and pulses with the scope, with no tap and
/// nothing to read.
///
/// ```dart
/// SheenStarInput(value: stars, onChanged: (n) => setState(() => stars = n), starLabel: (n) => '$n stars')
/// ```
///
/// {@category Inputs}
class SheenStarInput extends StatelessWidget {
  /// [max] stars with the first [value] filled.
  const SheenStarInput({
    super.key,
    required this.value,
    required this.onChanged,
    required this.starLabel,
    this.max = 5,
    this.size = SheenControlSize.star,
  }) : assert(max > 0, 'An input needs at least one star.'),
       assert(value >= 0 && value <= max, 'The value runs from 0, no star picked, to max.');

  /// The number of stars picked, from 0 (none) to [max].
  final int value;

  /// Called with the number of the star tapped, when it differs from [value]; null disables the input.
  final ValueChanged<int>? onChanged;

  /// What a screen reader calls the star with the given number, from 1 to [max], such as "4 stars".
  final String Function(int stars) starLabel;

  /// How many stars the input shows; 5 by default.
  final int max;

  /// The side of each star glyph; [SheenControlSize.star], 40 points, by default.
  final double size;

  void _pick(int stars) {
    if (stars == value) return;
    HapticFeedback.lightImpact();
    onChanged!(stars);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.sheen.colors;
    final pulse = SheenSkeletonScope.pulseOf(context);
    final enabled = onChanged != null && pulse == null;
    final area = math.max(size, SheenSpace.hit);
    // the tap areas take the room around each glyph out of the gap, so the glyphs keep SheenSpace.s between them
    final between = math.max(0.0, SheenSpace.s - (area - size));
    final Widget row = Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.radioGroup,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var n = 1; n <= max; n++) ...[
            if (n > 1) SizedBox(width: between),
            Semantics(
              key: ValueKey('sheen-star-$n'),
              container: true,
              inMutuallyExclusiveGroup: true,
              checked: n == value,
              enabled: enabled,
              label: starLabel(n),
              onTap: enabled ? () => _pick(n) : null,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTap: enabled ? () => _pick(n) : null,
                child: SizedBox.square(
                  dimension: area,
                  child: Center(
                    child: SheenIcon(
                      SheenIcons.star,
                      size: size,
                      filled: true,
                      color: n <= value && pulse == null ? c.rating : c.track,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
    if (pulse != null) {
      return ExcludeSemantics(
        child: IgnorePointer(
          child: FadeTransition(opacity: pulse, child: row),
        ),
      );
    }
    return Opacity(opacity: enabled ? 1 : SheenOpacity.disabled, child: row);
  }
}

/// A sub-score: the label and value on one line and a 6-point bar below it, filled to [fraction].
///
/// {@category Content}
class SheenScoreBar extends StatelessWidget {
  /// A score bar for [label].
  const SheenScoreBar({super.key, required this.label, required this.value, required this.fraction});

  /// What is scored, such as "Cleanliness".
  final String label;

  /// The score, formatted.
  final String value;

  /// How full the bar is, from 0 to 1.
  final double fraction;

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.type.footnote.copyWith(color: t.colors.textSecondary),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              value,
              style: t.type.footnote.copyWith(
                color: t.colors.text,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: SizedBox(
            height: 6,
            child: ColoredBox(
              color: t.colors.track,
              child: FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: fraction.clamp(0, 1),
                child: DecoratedBox(
                  key: const ValueKey('score-bar-fill'),
                  decoration: BoxDecoration(color: t.colors.accentText, borderRadius: BorderRadius.circular(3)),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
