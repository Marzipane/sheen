import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

/// Marks a cell of a [SheenChipRow] with [SheenChipLayout.grid]: the [SheenChip] under it fills the cell's width with
/// its capsule and centres its label with no room at the sides and tabular figures, and takes a box [room] taller
/// than its capsule.
///
/// sheen's own part: the package does not export it.
///
/// {@category Selection}
class SheenChipCellScope extends InheritedWidget {
  /// Makes the chip in [child] fill its cell.
  const SheenChipCellScope({super.key, required super.child});

  /// How much taller than its capsule a chip's box is in a grid cell, half above and half below, whatever the chip's
  /// size: the room a regular capsule has in its [SheenSpace.hit] box. The grid's rows then sit this much closer, so
  /// the capsules keep [SheenChipRow.spacing] between them down as well as across.
  static const double room = SheenSpace.hit - SheenControlSize.chip;

  /// Whether [context] is inside a grid cell.
  static bool of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<SheenChipCellScope>() != null;

  @override
  bool updateShouldNotify(SheenChipCellScope oldWidget) => false;
}
