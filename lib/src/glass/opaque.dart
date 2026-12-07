import 'package:flutter/widgets.dart';

import '../foundation/theme.dart';

/// Whether glass under [context] draws as an opaque surface: with high contrast on (`MediaQuery.highContrastOf`) or
/// [SheenThemeData.reduceTransparency] set. A [SheenGlass] then neither blurs nor clips its content.
///
/// sheen's own part: the package does not export it.
///
/// {@category Glass}
bool sheenGlassOpaque(BuildContext context) =>
    context.sheen.reduceTransparency || (MediaQuery.maybeHighContrastOf(context) ?? false);
