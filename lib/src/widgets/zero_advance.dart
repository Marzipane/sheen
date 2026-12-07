import 'package:flutter/widgets.dart';

/// The advance of the figure zero in [style] as a [Text] under [context] sets it, at the ambient text size: CSS's
/// `ch` unit, in which sheen's web pages cap the width of their text blocks.
///
/// sheen's own part: the package does not export it.
///
/// {@category Feedback}
double sheenZeroAdvance(BuildContext context, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: '0', style: DefaultTextStyle.of(context).style.merge(style).copyWith(letterSpacing: 0)),
    textDirection: TextDirection.ltr,
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  final advance = painter.width;
  painter.dispose();
  return advance;
}
