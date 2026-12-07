import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

/// An action that is there but can't be used for now, such as a row that needs a connection while the app is offline:
/// [child] at [SheenOpacity.disabled] (40 %), with no taps, no hover and no focus. A screen reader hears it as
/// disabled, and a [SheenPressable] inside it, which sheen's buttons and rows are built on, reads as a disabled button
/// whatever its [SheenPressable.onTap] says.
///
/// In a [SheenListGroup] a row wrapped in a SheenDisabled dims the hairline above it with it, as the row's own top
/// border does on sheen's web pages; the hairline under it belongs to the next row and stays.
///
/// ```dart
/// SheenListGroup(children: [
///   SheenListRow(title: 'Notifications', onTap: openNotifications),
///   SheenDisabled(child: SheenListRow(title: 'Sync now', onTap: sync)),
/// ])
/// ```
///
/// {@category Buttons}
class SheenDisabled extends StatelessWidget {
  /// Dims [child] and takes its input away.
  const SheenDisabled({super.key, required this.child});

  /// The action that can't be used for now.
  final Widget child;

  /// Whether [context] sits inside a [SheenDisabled]. A widget that takes taps reads it to treat itself as disabled.
  static bool within(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_DisabledScope>() != null;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: SheenOpacity.disabled,
    child: IgnorePointer(
      child: ExcludeFocus(
        // a node of its own, so the disabled state stays on this content and does not merge into a parent's node
        child: Semantics(container: true, enabled: false, child: _DisabledScope(child: child)),
      ),
    ),
  );
}

/// Marks the widgets under a [SheenDisabled].
class _DisabledScope extends InheritedWidget {
  const _DisabledScope({required super.child});

  @override
  bool updateShouldNotify(_DisabledScope oldWidget) => false;
}
