import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

/// A screen of tabs: the current tab's page with a floating tab bar over its bottom, as a `Scaffold` with
/// `extendBody` gives.
///
/// The [bar], usually a [SheenTabBar], floats [SheenSpace.l] from the screen's sides and [barGap] above its bottom
/// inset. The [child] fills the screen and finds the bar's room added to the bottom of its `MediaQuery` padding, so a
/// [SheenPage], a [SheenStatusScreen] or a list that pads by the safe area keeps its last rows, and its own bottom
/// bar, clear of the tab bar.
///
/// ```dart
/// SheenTabShell(
///   bar: SheenTabBar(items: tabs, index: index, onSelect: select),
///   child: pages[index],
/// )
/// ```
///
/// {@category Navigation}
class SheenTabShell extends StatelessWidget {
  /// The page [child] under a floating [bar].
  const SheenTabShell({super.key, required this.bar, required this.child});

  /// The tab bar, [SheenTabBar.height] high.
  final Widget bar;

  /// The current tab's page.
  final Widget child;

  /// The space between the bar and the screen's bottom inset.
  static const double barGap = SheenSpace.s;

  /// The room the bar takes above the bottom inset, which the page's padding gains: [SheenTabBar.height] and
  /// [barGap].
  static const double inset = SheenTabBar.height + barGap;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        MediaQuery(
          data: mq.copyWith(padding: mq.padding.copyWith(bottom: mq.padding.bottom + inset)),
          child: child,
        ),
        PositionedDirectional(start: SheenSpace.l, end: SheenSpace.l, bottom: mq.padding.bottom + barGap, child: bar),
      ],
    );
  }
}
