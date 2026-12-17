import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

import 'photo_fill.dart';

/// The shadow of a [SheenCard] in the light theme.
///
/// {@category Content}
enum SheenCardShadow {
  /// The card's soft two-layer shadow ([SheenCard.lightShadow]).
  soft,

  /// No shadow: the card lies flat on the page, as sheen's web pages set a grouped list.
  none,
}

/// The width of a [SheenCard.ring].
const double _ringWidth = 2;

/// A card: [SheenColors.surface] with 24-point corners and, in light, a soft two-layer shadow ([shadow]). Inside a
/// sheet ([SheenNested]) it takes [SheenColors.surfaceMuted] and no shadow. It clips its child to its corners, and tells
/// it its fill through a [SheenGround]. A [ring] marks it in a tone, such as a card that says a list failed to load.
///
/// {@category Content}
class SheenCard extends StatelessWidget {
  /// A card around [child].
  const SheenCard({
    super.key,
    required this.child,
    this.color,
    this.radius = 24,
    this.padding,
    this.shadow = SheenCardShadow.soft,
    this.ring,
  });

  /// The content.
  final Widget child;

  /// The card colour; [SheenColors.surface] (or [SheenColors.surfaceMuted] when nested) when null.
  final Color? color;

  /// The corner radius.
  final double radius;

  /// Space inside the card.
  final EdgeInsetsGeometry? padding;

  /// The shadow in the light theme: [SheenCardShadow.soft] (the default) or [SheenCardShadow.none]. In dark and
  /// inside a sheet the card has none either way.
  final SheenCardShadow shadow;

  /// A 2-point ring of this tone's colour inside the card's edge, round its corners, such as [SheenTone.danger] round a
  /// card that says something failed, as sheen's web pages ring an error. It draws over the content and takes no room
  /// from [padding]. Null, the default, draws none.
  final SheenTone? ring;

  /// The card's shadow in the light theme (fields on the page ground wear it too).
  static final List<BoxShadow> lightShadow = [
    SheenGlassStyle.cssShadow(0, 1, 2, const Color.fromRGBO(16, 20, 30, .05)),
    SheenGlassStyle.cssShadow(0, 6, 20, const Color.fromRGBO(16, 20, 30, .06)),
  ];

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    final nested = SheenNested.of(context);
    final fill = color ?? (nested ? t.colors.surfaceMuted : t.colors.surface);
    return Container(
      padding: padding,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: t.isDark || nested || shadow == SheenCardShadow.none ? null : lightShadow,
      ),
      foregroundDecoration: switch (ring) {
        null => null,
        final tone => BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: tone.color(t.colors), width: _ringWidth, strokeAlign: BorderSide.strokeAlignInside),
        ),
      },
      child: SheenGround(color: fill, child: child),
    );
  }
}

/// Tells the widgets under it the colour of the surface they sit on, so a ring that sets a part apart from what it
/// overlaps, such as the ring around each face of a `SheenAvatarStack`, takes that colour. [SheenCard], and so
/// [SheenListGroup], places one with its fill; outside one the ground is the page's [SheenColors.background].
///
/// {@category Content}
class SheenGround extends InheritedWidget {
  /// Says that [child] sits on [color].
  const SheenGround({super.key, required this.color, required super.child});

  /// The colour of the surface.
  final Color color;

  /// The colour of the nearest ground around [context]; [SheenColors.background] outside one.
  static Color of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SheenGround>()?.color ?? context.sheen.colors.background;

  @override
  bool updateShouldNotify(SheenGround oldWidget) => color != oldWidget.color;
}

/// A save (heart) button for photos: a clear glass circle with a white heart, filled once saved; [size] points across
/// with a 44-point hit area. Off a photo ([onPhoto] false) the heart takes the text colour.
///
/// {@category Content}
class SheenSaveButton extends StatelessWidget {
  /// A save button, filled when [saved].
  const SheenSaveButton({
    super.key,
    required this.saved,
    required this.onTap,
    required this.semanticLabel,
    this.size = 38,
    this.onPhoto = true,
  });

  /// Whether the item is saved.
  final bool saved;

  /// Called on a tap.
  final VoidCallback onTap;

  /// What a screen reader says, such as "Save".
  final String semanticLabel;

  /// The visible diameter.
  final double size;

  /// Whether the button sits on a photo (white heart) or on a plain surface.
  final bool onPhoto;

  @override
  Widget build(BuildContext context) => SheenPressable(
    onTap: onTap,
    selected: saved,
    semanticLabel: semanticLabel,
    child: SheenGlass(
      variant: SheenGlassVariant.clear,
      shape: const CircleBorder(),
      child: SizedBox.square(
        dimension: size,
        child: Center(
          child: SheenIcon(
            'heart',
            size: size / 2,
            stroke: 2,
            filled: saved,
            color: onPhoto ? const Color(0xFFFFFFFF) : context.sheen.colors.text,
          ),
        ),
      ),
    ),
  );
}

/// Page dots over a photo: 6-point dots at half white, the current one a 16-point white pill. At most five dots show;
/// with more pages the window follows the current page.
///
/// {@category Content}
class SheenPagerDots extends StatelessWidget {
  /// Dots for [count] pages with [index] current.
  const SheenPagerDots({super.key, required this.count, required this.index});

  /// The number of pages.
  final int count;

  /// The current page.
  final int index;

  static const int _max = 5;

  @override
  Widget build(BuildContext context) {
    final shown = count < _max ? count : _max;
    final first = (index - _max ~/ 2).clamp(0, count - shown);
    final d = SheenMotion.reduced(context) ? Duration.zero : SheenMotion.settleOf(SheenMotion.snappy);
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < shown; i++) ...[
            if (i > 0) const SizedBox(width: 5),
            AnimatedContainer(
              duration: d,
              curve: SheenMotion.curveOf(SheenMotion.snappy),
              width: first + i == index ? 16 : 6,
              height: 6,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3),
                color: first + i == index ? const Color(0xFFFFFFFF) : const Color(0x80FFFFFF),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Swipeable photos with page dots at the bottom (dots only when there is more than one photo).
///
/// {@category Content}
class SheenPhotoPager extends StatefulWidget {
  /// A pager over [count] photos.
  const SheenPhotoPager({super.key, required this.count, required this.photoBuilder});

  /// The number of photos.
  final int count;

  /// Builds the photo at an index.
  final IndexedWidgetBuilder photoBuilder;

  @override
  State<SheenPhotoPager> createState() => _PhotoPagerState();
}

class _PhotoPagerState extends State<SheenPhotoPager> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.count == 1) return SizedBox.expand(child: widget.photoBuilder(context, 0));
    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          itemCount: widget.count,
          onPageChanged: (i) => setState(() => _page = i),
          itemBuilder: (c, i) => SizedBox.expand(child: widget.photoBuilder(c, i)),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 10,
          child: Center(
            child: SheenPagerDots(count: widget.count, index: _page),
          ),
        ),
      ],
    );
  }
}

/// A stand-in for a missing photo: a soft gradient with a glyph and an optional label.
///
/// {@category Content}
class SheenImagePlaceholder extends StatelessWidget {
  /// A placeholder with [icon] and an optional [label].
  const SheenImagePlaceholder({super.key, this.label, this.icon = SheenIcons.image, this.iconSize = 34});

  /// A short text under the glyph, such as "No photo".
  final String? label;

  /// The glyph ([SheenIcons]).
  final String icon;

  /// The glyph size in points.
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    return DecoratedBox(
      decoration: BoxDecoration(gradient: SheenPhotoFill.placeholderGradient(t)),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SheenIcon(icon, size: iconSize, color: t.colors.textTertiary),
            if (label != null) ...[
              const SizedBox(height: 6),
              Text(label!, style: t.type.footnote.copyWith(color: t.colors.textTertiary)),
            ],
          ],
        ),
      ),
    );
  }
}

/// The space between a [SheenPhotoCard]'s edges and its text.
const double _photoCardInset = SheenSpace.l;

/// How far above a [SheenPhotoCard]'s text its darkened foot starts to fade in, as on a city tile.
const double _photoCardScrimRoom = 28;

/// A photo with a caption at its foot, such as a room or a service at the top of a detail page.
///
/// [image] fills the card at [height] (120 by default), clipped to [SheenRadius.photo]. [title] in
/// [SheenType.headline] and an optional [subtitle] line in [SheenType.footnote], both in [SheenOnPhoto.text], sit 16
/// in from the foot's start corner, over a darkened foot ([SheenOnPhoto.scrim]) that starts 28 above the text. While
/// the image loads, or when it fails, the card shows the gradient of a [SheenImagePlaceholder]. In the dark theme the
/// photo dims to 78 % brightness and 90 % saturation, so it does not glare on a dark page. At large text sizes the card
/// grows past [height] to hold its text, keeping 16 above it. It takes the width it is given.
///
/// A screen reader hears the title and the line as one label; with [onTap] the card is a button.
///
/// ```dart
/// SheenPhotoCard(image: const AssetImage('images/room.jpg'), title: 'Living room', subtitle: '3 items', onTap: open)
/// ```
///
/// {@category Content}
class SheenPhotoCard extends StatelessWidget {
  /// A card showing [image] under [title].
  const SheenPhotoCard({
    super.key,
    required this.image,
    required this.title,
    this.subtitle,
    this.height = 120,
    this.onTap,
  });

  /// The photo, drawn to cover the card.
  final ImageProvider image;

  /// The caption's first line, in [SheenType.headline].
  final String title;

  /// A line under [title], in [SheenType.footnote].
  final String? subtitle;

  /// The card's height; it grows past it when large text needs the room.
  final double height;

  /// Called on a tap; null leaves the card as a picture with a caption, not a button.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    // the dark theme dims the photo itself; the text keeps its colours
    final photo = SheenPhotoFill(image: image, placeholderKey: const ValueKey('sheen-photo-card-placeholder'));
    final caption = Padding(
      padding: const EdgeInsets.all(_photoCardInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: t.type.headline.copyWith(color: SheenOnPhoto.text)),
          if (subtitle case final line?) Text(line, style: t.type.footnote.copyWith(color: SheenOnPhoto.text)),
        ],
      ),
    );
    final card = ClipRRect(
      borderRadius: BorderRadius.circular(SheenRadius.photo),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: height),
        child: Stack(
          alignment: AlignmentDirectional.bottomStart,
          children: [
            Positioned.fill(child: photo),
            // the caption sizes the foot; its scrim reaches above the caption's padding, up to the card's top at most
            Stack(
              clipBehavior: Clip.none,
              children: [
                const Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  top: _photoCardInset - _photoCardScrimRoom,
                  child: DecoratedBox(decoration: BoxDecoration(gradient: SheenOnPhoto.scrim)),
                ),
                caption,
              ],
            ),
          ],
        ),
      ),
    );
    final label = [title, ?subtitle].join(', ');
    // inside a SheenSkeletonScope, a block of the card's size and corners: no photo, no caption
    return SheenSkeletonBlock(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(SheenRadius.photo)),
      child: onTap == null
          ? Semantics(
              container: true,
              label: label,
              child: ExcludeSemantics(child: card),
            )
          : SheenPressable(
              onTap: onTap,
              semanticLabel: label,
              minSize: 0,
              child: ExcludeSemantics(child: card),
            ),
    );
  }
}
