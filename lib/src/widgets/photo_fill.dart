import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';
import 'package:sheen/src/glass/color_matrix.dart';

/// The brightness and the saturation of a photo in the dark theme.
const double _photoDarkBrightness = .78, _photoDarkSaturation = .9;

/// A photo drawn to cover its box. While it loads, or when it fails, the box shows the soft gradient of a
/// [SheenImagePlaceholder]. In the dark theme the photo dims to 78 % brightness and 90 % saturation, so it does not
/// glare on a dark page; the placeholder keeps its colours. [SheenPhotoCard] and [SheenPhotoThumbnail] draw their photos
/// with it.
///
/// sheen's own part: the package does not export it.
///
/// {@category Content}
class SheenPhotoFill extends StatelessWidget {
  /// A box covered by [image].
  const SheenPhotoFill({super.key, required this.image, this.placeholderKey});

  /// The photo.
  final ImageProvider image;

  /// The key of the placeholder, so tests can find it.
  final Key? placeholderKey;

  /// The soft gradient behind a missing or loading photo in the theme [t].
  static LinearGradient placeholderGradient(SheenThemeData t) => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: t.isDark ? [t.colors.track, t.colors.surface] : [t.colors.surfaceMuted, t.colors.track],
  );

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    final placeholder = DecoratedBox(
      key: placeholderKey,
      decoration: BoxDecoration(gradient: placeholderGradient(t)),
    );
    // the dark theme dims the photo itself; the placeholder keeps its colours
    Widget shown(Widget picture) => t.isDark
        ? ColorFiltered(
            colorFilter: ColorFilter.matrix(
              sheenColorMatrix(saturation: _photoDarkSaturation, brightness: _photoDarkBrightness),
            ),
            child: picture,
          )
        : picture;
    return Image(
      image: image,
      fit: BoxFit.cover,
      gaplessPlayback: true,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => placeholder,
      frameBuilder: (context, child, frame, sync) => sync || frame != null ? shown(child) : placeholder,
    );
  }
}
