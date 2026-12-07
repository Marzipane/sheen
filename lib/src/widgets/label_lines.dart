import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

/// The label lines a [SheenButtonRow] gives the buttons under it: a [SheenPrimaryButton] or [SheenSecondaryButton]
/// whose own `labelLines` is null takes [lines].
///
/// sheen's own part: the package does not export it.
///
/// {@category Buttons}
class SheenLabelLinesScope extends InheritedWidget {
  /// Gives [lines] to the buttons in [child].
  const SheenLabelLinesScope({super.key, required this.lines, required super.child});

  /// The label lines of the buttons under it.
  final SheenLabelLines lines;

  /// The label lines around [context]; [SheenLabelLines.one] outside a scope.
  static SheenLabelLines of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SheenLabelLinesScope>()?.lines ?? SheenLabelLines.one;

  @override
  bool updateShouldNotify(SheenLabelLinesScope oldWidget) => lines != oldWidget.lines;
}
