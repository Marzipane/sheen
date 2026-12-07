import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// A ring spinner: a faint track with a bright quarter that turns. Like the system spinner it keeps turning with
/// Reduce Motion, since the turning is the message.
///
/// With a [value] it is a progress ring that holds still instead, such as a pull that has gone part of the way.
///
/// White by default, for prominent buttons; pass [color] elsewhere.
///
/// {@category Feedback}
class SheenSpinner extends StatefulWidget {
  /// A spinner [size] points across.
  const SheenSpinner({
    super.key,
    this.size = 18,
    this.color = const Color(0xFFFFFFFF),
    this.stroke = 2.5,
    this.trackColor,
    this.value,
  });

  /// The share of the ring the turning arc covers: a quarter. A [value] of [arc] draws the turning arc held still.
  static const double arc = .25;

  /// The diameter in points.
  final double size;

  /// The colour of the turning arc.
  final Color color;

  /// The ring's stroke width.
  final double stroke;

  /// The ring under the arc; defaults to [color] at .35.
  final Color? trackColor;

  /// How much of the ring the arc covers, from 0 to 1, drawn clockwise from the top and held still: a progress ring.
  /// Null, the default, keeps the quarter arc that turns.
  final double? value;

  @override
  State<SheenSpinner> createState() => _SheenSpinnerState();
}

class _SheenSpinnerState extends State<SheenSpinner> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 800))
    ..repeat();

  @override
  void initState() {
    super.initState();
    _turn();
  }

  @override
  void didUpdateWidget(SheenSpinner old) {
    super.didUpdateWidget(old);
    if ((old.value == null) != (widget.value == null)) _turn();
  }

  // turns without a value, holds still with one
  void _turn() {
    if (widget.value == null) {
      _c.repeat();
    } else {
      _c
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final value = widget.value;
    final ring = CustomPaint(
      painter: _RingPainter(
        widget.color,
        widget.stroke,
        widget.trackColor ?? widget.color.withValues(alpha: .35),
        (value ?? SheenSpinner.arc).clamp(0.0, 1.0) * 2 * math.pi,
      ),
    );
    return SizedBox.square(
      dimension: widget.size,
      child: value == null ? RotationTransition(turns: _c, child: ring) : ring,
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.color, this.stroke, this.track, this.sweep);
  final Color color;
  final double stroke;
  final Color track;

  /// The arc's length, in radians.
  final double sweep;

  @override
  void paint(Canvas canvas, Size size) {
    final r = (Offset.zero & size).deflate(stroke / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = track;
    canvas.drawOval(r, paint);
    if (sweep <= 0) return;
    canvas.drawArc(
      r,
      -math.pi / 2,
      sweep,
      false,
      paint
        ..color = color
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.color != color || old.stroke != stroke || old.track != track || old.sweep != sweep;
}
