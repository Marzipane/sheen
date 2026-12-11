import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

/// A toast shown with [SheenToastContent.clear]: the route of the context it was shown from, the overlay entry it shows
/// in, and its bottom edge in global coordinates, measured without its entrance's slide.
///
/// sheen's own part: the package does not export it.
///
/// {@category Feedback}
typedef ToastReachOf = ({ModalRoute<Object?>? route, OverlayEntry entry, double bottom});

/// Where a [SheenToast] that keeps the page's content clear ends, for the [SheenPage] it was shown from.
///
/// sheen's own part: the package does not export it.
///
/// {@category Feedback}
abstract final class ToastReach {
  /// The toast shown with [SheenToastContent.clear]; null while none shows.
  static final ValueNotifier<ToastReachOf?> shown = ValueNotifier(null);

  /// The toast in [shown] while its overlay entry shows it; null once the overlay is gone, as at the end of a test.
  static ToastReachOf? get current => switch (shown.value) {
    final ToastReachOf reach when reach.entry.mounted => reach,
    _ => null,
  };
}
