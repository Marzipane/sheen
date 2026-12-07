import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:sheen/sheen.dart';

/// A check box with its label beside it, for an agreement or an opt-in in a form: the box fills with the accent when
/// ticked, its tick reads the same in both directions (a tick is not a directional glyph), and a tap anywhere on the row asks for the other value.
///
/// [detail] is a line under the label, such as why the box is needed. [error] shows under both in the danger colour,
/// and outlines the box in that colour while it is empty.
///
/// {@category Inputs}
class SheenCheck extends StatelessWidget {
  /// A check box showing [value].
  const SheenCheck({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
    this.detail,
    this.error,
  });

  /// Whether the box is ticked.
  final bool value;

  /// Called with the new value; null disables the box.
  final ValueChanged<bool>? onChanged;

  /// The text beside the box, which a screen reader also says.
  final String label;

  /// A line under [label].
  final String? detail;

  /// A message under the label in the danger colour, such as a required box left empty.
  final String? error;

  void _toggle() {
    HapticFeedback.selectionClick();
    onChanged!(!value);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    final c = t.colors;
    final enabled = onChanged != null;
    return Semantics(
      container: true,
      checked: value,
      enabled: enabled,
      label: [label, ?detail, ?error].join('\n'),
      onTap: enabled ? _toggle : null,
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled ? _toggle : null,
          child: Opacity(
            opacity: enabled ? 1 : SheenOpacity.disabled,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: SheenSpace.hit),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: SheenSpace.s),
                    child: _Box(value: value, invalid: error != null),
                  ),
                  const SizedBox(width: SheenSpace.m),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: SheenSpace.s),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            label,
                            style: t.type.subhead.copyWith(fontWeight: FontWeight.w600, color: c.text),
                          ),
                          if (detail case final String d)
                            Text(d, style: t.type.footnote.copyWith(color: c.textSecondary)),
                          if (error case final String e) Text(e, style: t.type.footnote.copyWith(color: c.danger)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A check box with no label beside it, such as at the end of a list row whose title says what it ticks: the box of
/// a [SheenCheck], 24 points with 7-point corners, a 2-point outline in the tertiary text colour while empty, and the
/// accent with a 2.5-point tick once ticked.
///
/// [tapTargetSize] [SheenTapTargetSize.padded], the default, lays it out in a [SheenSpace.hit] square, its tap area,
/// with the box in the middle. [SheenTapTargetSize.shrinkWrap] lays it out at the 24 points it draws, for a row that
/// keeps its own height and toggles the box on its own tap. A screen reader hears a checkbox named [semanticLabel],
/// ticked or not; with [onChanged] null it is disabled and dims to [SheenOpacity.disabled].
///
/// ```dart
/// SheenListRow(
///   title: 'Include photos',
///   trailing: SheenCheckBox(value: photos, onChanged: setPhotos, semanticLabel: 'Include photos'),
/// )
/// ```
///
/// {@category Inputs}
class SheenCheckBox extends StatelessWidget {
  /// A check box showing [value], named [semanticLabel].
  const SheenCheckBox({
    super.key,
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
    this.tapTargetSize = SheenTapTargetSize.padded,
  });

  /// Whether the box is ticked.
  final bool value;

  /// Called with the new value; null disables the box.
  final ValueChanged<bool>? onChanged;

  /// What a screen reader calls the box, such as the title of the row it ends.
  final String semanticLabel;

  /// [SheenTapTargetSize.padded], the default, takes a 44-point square; [SheenTapTargetSize.shrinkWrap] takes the
  /// 24 points the box draws.
  final SheenTapTargetSize tapTargetSize;

  void _toggle() {
    HapticFeedback.selectionClick();
    onChanged!(!value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = onChanged != null;
    final side = switch (tapTargetSize) {
      SheenTapTargetSize.padded => SheenSpace.hit,
      SheenTapTargetSize.shrinkWrap => SheenControlSize.check,
    };
    // inside a SheenSkeletonScope the box is a block of its size and corners, undimmed, with no taps and nothing to
    // read
    final skeleton = SheenSkeletonScope.pulseOf(context) != null;
    final box = Semantics(
      container: true,
      checked: value,
      enabled: enabled,
      label: semanticLabel,
      onTap: enabled ? _toggle : null,
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled ? _toggle : null,
          child: Opacity(
            opacity: enabled || skeleton ? 1 : SheenOpacity.disabled,
            child: SizedBox.square(
              dimension: side,
              child: Center(
                child: SheenSkeletonBlock(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(SheenRadius.check)),
                  child: _Box(value: value),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return skeleton ? ExcludeSemantics(child: IgnorePointer(child: box)) : box;
  }
}

/// The box of a [SheenCheck] and a [SheenCheckBox]: the accent with a tick when [value], else an outline in the
/// tertiary text colour, or in the danger colour when [invalid].
class _Box extends StatelessWidget {
  const _Box({required this.value, this.invalid = false});

  final bool value;

  final bool invalid;

  @override
  Widget build(BuildContext context) {
    final c = context.sheen.colors;
    final outline = invalid && !value ? c.danger : c.textTertiary;
    return AnimatedContainer(
      key: const ValueKey('sheen-check-box'),
      duration: SheenMotion.reduced(context) ? Duration.zero : SheenMotion.snappySettle,
      width: SheenControlSize.check,
      height: SheenControlSize.check,
      decoration: BoxDecoration(
        color: value ? c.accent : null,
        borderRadius: BorderRadius.circular(SheenRadius.check),
        border: value ? null : Border.all(color: outline, width: SheenControlSize.checkOutline),
      ),
      child: value ? CustomPaint(painter: _Tick(c.onAccent)) : null,
    );
  }
}

/// The tick, its short arm on the left in both directions: a tick is not a directional glyph, and mirrored it reads
/// as a chevron.
class _Tick extends CustomPainter {
  const _Tick(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * .27, size.height * .52)
      ..lineTo(size.width * .44, size.height * .68)
      ..lineTo(size.width * .74, size.height * .34);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = SheenControlSize.checkMark
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_Tick old) => old.color != color;
}
