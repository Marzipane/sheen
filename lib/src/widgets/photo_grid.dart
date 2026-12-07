import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

import 'photo_fill.dart';

/// The columns of a [SheenPhotoGrid].
const int _columns = 3;

/// The space between a [SheenPhotoGrid]'s cells, across and down.
const double _gap = SheenSpace.s;

/// The corner radius of a [SheenPhotoThumbnail] and a [SheenPhotoAddThumbnail], as sheen's web photo grids round their tiles.
const double _tileRadius = 14;

/// The text size of a [SheenPhotoThumbnail]'s caption.
const double _captionSize = 10.5;

/// The room around a [SheenPhotoThumbnail]'s caption inside its chip: 6 at the sides, 2 above and below.
const double _captionSide = 6, _captionTop = 2;

/// The corner radius of a [SheenPhotoThumbnail]'s caption chip, and its distance from the tile's start and foot.
const double _captionRadius = 6, _captionInset = 6;

/// How strong the fill of a [SheenPhotoThumbnail]'s caption chip is: [SheenOnPhoto]'s black at 45 %.
const double _captionFillAlpha = .45;

/// The glyph size of a [SheenPhotoAddThumbnail].
const double _addGlyph = 25;

/// The shape of a tile, and of its block inside a [SheenSkeletonScope].
final ShapeBorder _tileShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(_tileRadius));

/// Photos in three equal square columns, 8 apart across and down, such as the photos taken before a job with a tile
/// that adds one at the end. Give it [SheenPhotoThumbnail]s and an optional [SheenPhotoAddThumbnail]; each fills its square
/// cell, from the start of the line, the right in right-to-left text. The grid takes the width it is given and is as
/// tall as its rows; a page's scroll holds it.
///
/// ```dart
/// SheenPhotoGrid(children: [
///   for (final p in photos) SheenPhotoThumbnail(image: p.image, caption: p.room),
///   SheenPhotoAddThumbnail(semanticLabel: 'Take a photo', onTap: takePhoto),
/// ])
/// ```
///
/// {@category Content}
class SheenPhotoGrid extends StatelessWidget {
  /// A grid of [children].
  const SheenPhotoGrid({super.key, required this.children});

  /// The tiles, in reading order.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var first = 0; first < children.length; first += _columns) ...[
          if (first > 0) const SizedBox(height: _gap),
          Row(
            children: [
              for (var i = first; i < first + _columns; i++) ...[
                if (i > first) const SizedBox(width: _gap),
                Expanded(child: AspectRatio(aspectRatio: 1, child: i < children.length ? children[i] : null)),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

/// A photo in a [SheenPhotoGrid]: [image] covers the tile, clipped to 14-point corners, with an optional [caption]
/// chip 6 in from its start and its foot, 10.5-point bold white text on black at 45 %, 2 above and below it and 6 at
/// its sides. A long caption ends in an ellipsis.
///
/// While the image loads, or when it fails, the tile shows the gradient of a [SheenImagePlaceholder]; in the dark
/// theme the photo dims as a [SheenPhotoCard]'s does, and the caption keeps its white. The tile fills the box it is
/// given; a [SheenPhotoGrid] gives it a square.
///
/// A screen reader hears it as an image named [semanticLabel], or its [caption] when that is null; with [onTap] it is
/// a button. Inside a [SheenSkeletonScope] it is a block of its size and corners.
///
/// {@category Content}
class SheenPhotoThumbnail extends StatelessWidget {
  /// A tile showing [image].
  const SheenPhotoThumbnail({super.key, required this.image, this.caption, this.semanticLabel, this.onTap});

  /// The photo, drawn to cover the tile.
  final ImageProvider image;

  /// A short name on the photo, such as the room it shows.
  final String? caption;

  /// What a screen reader says for the photo; the [caption] when null. Give one when the tile has no caption.
  final String? semanticLabel;

  /// Called on a tap, such as to open the photo; null leaves the tile as a picture, not a button.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    final tile = ClipRRect(
      borderRadius: BorderRadius.circular(_tileRadius),
      child: Stack(
        fit: StackFit.expand,
        children: [
          SheenPhotoFill(image: image),
          if (caption case final caption?)
            PositionedDirectional(
              start: _captionInset,
              end: _captionInset,
              bottom: _captionInset,
              // the chip keeps to its text's width, at the start
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: SheenOnPhoto.shadow.withValues(alpha: _captionFillAlpha),
                    borderRadius: BorderRadius.circular(_captionRadius),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: _captionSide, vertical: _captionTop),
                    child: Text(
                      caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.type
                          .sized(t.type.footnote, _captionSize)
                          .copyWith(fontWeight: SheenWeight.bold, color: SheenOnPhoto.text),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    final label = semanticLabel ?? caption;
    // inside a SheenSkeletonScope, a block of the tile's size and corners: no photo, no caption
    return SheenSkeletonBlock(
      shape: _tileShape,
      child: onTap == null
          ? Semantics(
              container: true,
              image: true,
              label: label,
              child: ExcludeSemantics(child: tile),
            )
          : SheenPressable(
              onTap: onTap,
              semanticLabel: label,
              minSize: 0,
              child: ExcludeSemantics(child: tile),
            ),
    );
  }
}

/// The tile that adds a photo to a [SheenPhotoGrid]: the tonal fill ([SheenColors.fillTonalOnMuted]) with 14-point
/// corners and a 25-point [icon] in [SheenColors.accentText] in its middle. It fills the box it is given.
///
/// A screen reader hears it as a button named [semanticLabel]. With [onTap] null it dims to [SheenOpacity.disabled]
/// and takes no taps, such as while the camera can't be used. Inside a [SheenSkeletonScope] it is a block of its size
/// and corners.
///
/// {@category Content}
class SheenPhotoAddThumbnail extends StatelessWidget {
  /// A tile that calls [onTap].
  const SheenPhotoAddThumbnail({
    super.key,
    required this.semanticLabel,
    required this.onTap,
    this.icon = SheenIcons.camera,
  });

  /// What a screen reader says for the tile, such as "Take a photo".
  final String semanticLabel;

  /// Called on a tap; null disables the tile.
  final VoidCallback? onTap;

  /// The glyph ([SheenIcons]); a camera by default.
  final String icon;

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    return SheenSkeletonBlock(
      shape: _tileShape,
      child: Opacity(
        opacity: onTap == null ? SheenOpacity.disabled : 1,
        child: SheenPressable(
          onTap: onTap,
          semanticLabel: semanticLabel,
          minSize: 0,
          child: ExcludeSemantics(
            child: SizedBox.expand(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: t.colors.fillTonalOnMuted,
                  borderRadius: BorderRadius.circular(_tileRadius),
                ),
                child: Center(
                  child: SheenIcon(icon, size: _addGlyph, color: t.colors.accentText),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
