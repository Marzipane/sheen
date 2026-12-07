import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

/// Marks a cell of a [SheenChipRow] with [SheenChipLayout.grid]: the [SheenChip] under it fills the cell's width with
/// its capsule and centres its label.
///
/// sheen's own part: the package does not export it.
///
/// {@category Selection}
class SheenChipCellScope extends InheritedWidget {
  /// Makes the chip in [child] fill its cell.
  const SheenChipCellScope({super.key, required super.child});

  /// Whether [context] is inside a grid cell.
  static bool of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<SheenChipCellScope>() != null;

  @override
  bool updateShouldNotify(SheenChipCellScope oldWidget) => false;
}
