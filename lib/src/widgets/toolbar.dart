import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

import 'zero_advance.dart';

/// How wide an empty [SheenToolbarTitle] title and detail are drawn inside a [SheenSkeletonScope], in advances of
/// their figure zero (CSS's `ch`): about a short title, such as a code or two words, and the shorter line under it.
const int _titleBlockZeros = 9, _detailBlockZeros = 6;

/// A floating toolbar row: [leading], [center] and [trailing], 10 points apart, with no bar behind them (pair it with
/// [SheenScrollEdge]).
///
/// The centre is usually a [SheenToolbarSummary] or a [SheenToolbarTitle]; the sides hold [SheenIconButton]s, a
/// [SheenButtonGroup] or a [SheenCountdownPill].
/// ```dart
/// SheenToolbar(
///   leading: SheenIconButton(icon: SheenIcons.back, semanticLabel: 'Back', onTap: pop),
///   center: const SheenToolbarTitle('Settings'),
/// )
/// ```
/// {@category Navigation}
class SheenToolbar extends StatelessWidget {
  /// A toolbar row.
  const SheenToolbar({
    super.key,
    this.leading,
    this.center,
    this.trailing,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
  });

  /// The start-side item.
  final Widget? leading;

  /// The middle item; it takes the remaining width.
  final Widget? center;

  /// The end-side item.
  final Widget? trailing;

  /// Space around the row.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => MediaQuery.withNoTextScaling(child: Builder(builder: _build));

  // A bar: its text stays at the system size, as UIKit tab, navigation and tool bars do under Dynamic Type.
  Widget _build(BuildContext context) {
    return Padding(
      padding: padding,
      child: SizedBox(
        height: 44,
        child: Row(
          children: [
            if (leading != null) leading! else const SizedBox(width: 44),
            const SizedBox(width: 10),
            Expanded(child: Center(child: center ?? const SizedBox())),
            const SizedBox(width: 10),
            if (trailing != null) trailing! else const SizedBox(width: 44),
          ],
        ),
      ),
    );
  }
}

/// A tappable glass capsule that sums up a search or a filter ("Lisbon" over "20–22 Oct · 2 adults") and opens it for
/// editing.
///
/// {@category Navigation}
class SheenToolbarSummary extends StatelessWidget {
  /// A summary capsule.
  const SheenToolbarSummary({super.key, required this.title, this.subtitle, this.onTap});

  /// The first line.
  final String title;

  /// The second line.
  final String? subtitle;

  /// Called on a tap.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => MediaQuery.withNoTextScaling(child: Builder(builder: _build));

  // A bar: its text stays at the system size, as UIKit tab, navigation and tool bars do under Dynamic Type.
  Widget _build(BuildContext context) {
    final t = context.sheen;
    return SheenPressable(
      onTap: onTap,
      minSize: 0,
      semanticLabel: subtitle == null ? title : '$title, $subtitle',
      child: SheenGlass(
        child: SizedBox(
          height: 44,
          width: double.infinity,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.type.subhead.copyWith(fontWeight: FontWeight.w600, color: t.colors.text, height: 1.2),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.type.caption.copyWith(color: t.colors.textSecondary, height: 1.2),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The size of a [SheenToolbarTitle] on its own line, and of a [SheenPage.barTitle] with no detail.
///
/// {@category Navigation}
enum SheenBarTitleSize {
  /// [SheenType.headline]: 17 points, semibold, as iOS sets a navigation bar's title.
  headline,

  /// [SheenType.subhead] in semibold on a line of 1.2: 15 points, as sheen's web pages set the title in a bar's
  /// capsule, and as a title over a [SheenToolbarTitle.detail] sets, so a bar keeps one size with or without a detail.
  subhead,
}

/// An inline toolbar title (17 points, semibold; 15 with [size] [SheenBarTitleSize.subhead] or over a [detail]).
///
/// Inside a [SheenSkeletonScope] an empty [text] or [detail], such as a title a page doesn't know yet, is a block at
/// its line's height, 9 widths of its figure zero wide for the title and 6 for the detail. A line with words stays.
///
/// {@category Navigation}
class SheenToolbarTitle extends StatelessWidget {
  /// A title showing [text], with [detail] under it.
  const SheenToolbarTitle(this.text, {super.key, this.detail, this.size = SheenBarTitleSize.headline});

  /// The title.
  final String text;

  /// A second, smaller line under the title, such as the step of a flow.
  final String? detail;

  /// The title's size on its own line: [SheenBarTitleSize.headline], 17 points (the default), or
  /// [SheenBarTitleSize.subhead], 15. Over a [detail] the title is always 15.
  final SheenBarTitleSize size;

  @override
  Widget build(BuildContext context) => MediaQuery.withNoTextScaling(child: Builder(builder: _build));

  // A bar: its text stays at the system size, as UIKit tab, navigation and tool bars do under Dynamic Type.
  Widget _build(BuildContext context) {
    final t = context.sheen;
    final skeleton = SheenSkeletonScope.pulseOf(context) != null;
    // inside a SheenSkeletonScope an empty line is a block a few figure widths wide, as tall as a line with words
    Widget lineOf(String s, TextStyle style, int zeros) => s.isEmpty && skeleton
        ? SheenSkeletonBlock(
            child: SizedBox(
              width: zeros * sheenZeroAdvance(context, style),
              child: Text(s, style: style),
            ),
          )
        : Text(s, maxLines: 1, overflow: TextOverflow.ellipsis, style: style);
    final line = detail;
    // the title of a two-line bar, as SheenToolbarSummary sets it, and of sheen's web bars
    final subhead = t.type.subhead.copyWith(fontWeight: FontWeight.w600, color: t.colors.text, height: 1.2);
    if (line == null) {
      return Semantics(
        header: true,
        child: lineOf(text, switch (size) {
          SheenBarTitleSize.headline => t.type.headline.copyWith(color: t.colors.text),
          SheenBarTitleSize.subhead => subhead,
        }, _titleBlockZeros),
      );
    }
    // two lines in the bar's height, as SheenToolbarSummary sets them
    return MergeSemantics(
      child: Semantics(
        header: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            lineOf(text, subhead, _titleBlockZeros),
            lineOf(line, t.type.caption.copyWith(color: t.colors.textSecondary, height: 1.2), _detailBlockZeros),
          ],
        ),
      ),
    );
  }
}
