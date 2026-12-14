import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

/// A toast shown with [SheenToastContent.clear]: the context it was shown from, the overlay entry it shows in, and its
/// bottom edge in global coordinates, measured without its entrance's slide.
///
/// sheen's own part: the package does not export it.
///
/// {@category Feedback}
typedef ToastReachOf = ({BuildContext shownFrom, OverlayEntry entry, double bottom});

/// Where a [SheenToast] that keeps the page's content clear ends, for the [SheenPage] it was shown from.
///
/// sheen's own part: the package does not export it.
///
/// {@category Feedback}
abstract final class ToastReach {
  /// The toast shown with [SheenToastContent.clear]; null while none shows.
  static final ValueNotifier<ToastReachOf?> shown = ValueNotifier(null);

  /// The toast in [shown] while its overlay entry shows it and the context it was shown from is in the tree; null
  /// otherwise, as once its page has gone or at the end of a test.
  static ToastReachOf? get current => switch (shown.value) {
    final ToastReachOf reach when reach.entry.mounted && reach.shownFrom.mounted => reach,
    _ => null,
  };

  /// Whether [shownFrom] sits in [route]'s content, found by walking up from it, so nothing comes to depend on the
  /// route. With no route, the page is the only one, and every context counts as its own.
  static bool within(BuildContext shownFrom, ModalRoute<Object?>? route) {
    if (route == null) return true;
    final subtree = route.subtreeContext;
    if (subtree == null) return false;
    if (identical(shownFrom, subtree)) return true;
    var found = false;
    shownFrom.visitAncestorElements((element) {
      found = identical(element, subtree);
      return !found;
    });
    return found;
  }
}
