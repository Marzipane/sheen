import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

/// The steps of a flow, such as Room, Guests, Payment: a done step shows a check on the accent, the current one its
/// number on the accent, the next ones their numbers on the track colour with muted labels. The joining lines turn
/// accent once the step before is done.
///
/// When the labels do not fit (large text, narrow phones) only the current step keeps its label.
///
/// That is [SheenStepsLook.dots], the default. [SheenStepsLook.bars] draws a bar per step with its label under it.
///
/// Inside a [SheenSkeletonScope] every bar, dot and joining line keeps its shape and place in the track colour, done
/// and current steps too, and hides its check or number. A bar's label is a block as wide as its bar at the label's
/// line height, even an empty label; a dot's label is a block of its own size. The line then says nothing.
///
/// A screen reader hears each step on its own, the current one selected. With [semanticLabel] the steps sit in a
/// group of their own that says it first, such as "Booking steps".
///
/// {@category Navigation}
class SheenStepsLine extends StatelessWidget {
  /// A steps line over [steps].
  const SheenStepsLine({
    super.key,
    required this.steps,
    required this.current,
    this.look = SheenStepsLook.dots,
    this.semanticLabel,
  });

  /// The step labels.
  final List<String> steps;

  /// The current step, from 0.
  final int current;

  /// How the line draws its steps: numbered dots (the default) or bars.
  final SheenStepsLook look;

  /// What a screen reader hears for the line as a whole, before its steps; none when null.
  final String? semanticLabel;

  static const double _dot = 20, _dotGap = 6, _gap = 8, _minLine = 12;

  /// The height of a [SheenStepsLook.dots] joining line, and the radius of its ends.
  static const double _join = 2, _joinRadius = 1;

  /// The height of a [SheenStepsLook.bars] bar. Its ends stay square.
  static const double _barHeight = 3;

  /// The space between two bars.
  static const double _barGap = 6;

  /// The space from a bar down to its label.
  static const double _barLabelGap = SheenSpace.m;

  /// The size of a bar's label in points, the size a phone sets it at.
  static const double _barLabelSize = 11.5;

  /// The line height of a bar's label, as a multiple of its size.
  static const double _barLabelLine = 1.5;

  /// Step [i]'s state against [current]. Both looks read it from this one place.
  SheenStepState _stateOf(int i) => SheenStepState.of(i, current);

  @override
  Widget build(BuildContext context) {
    final line = switch (look) {
      SheenStepsLook.dots => _dots(context),
      SheenStepsLook.bars => _bars(context),
    };
    return ExcludeSemantics(
      // a skeleton of the line says nothing: the scope says its label
      excluding: SheenSkeletonScope.pulseOf(context) != null,
      child: switch (semanticLabel) {
        final label? => Semantics(container: true, explicitChildNodes: true, label: label, child: line),
        null => line,
      },
    );
  }

  Widget _bars(BuildContext context) {
    final t = context.sheen;
    final label = t.type
        .sized(t.type.footnote, _barLabelSize)
        .copyWith(fontWeight: SheenWeight.semibold, height: _barLabelLine);
    Widget step(int i) {
      final state = _stateOf(i);
      final lit = state != SheenStepState.upcoming;
      return Semantics(
        container: true,
        selected: state == SheenStepState.current,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          // inside a SheenSkeletonScope the bar is a square-ended block and the label a line as wide as the bar
          children: [
            SheenSkeletonBlock(
              shape: const RoundedRectangleBorder(),
              child: ColoredBox(
                color: lit ? t.colors.accentText : t.colors.track,
                child: const SizedBox(height: _barHeight),
              ),
            ),
            const SizedBox(height: _barLabelGap),
            SheenSkeletonBlock(
              fit: SheenSkeletonFit.width,
              child: Text(
                steps[i],
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: label.copyWith(color: lit ? t.colors.text : t.colors.textTertiary),
              ),
            ),
          ],
        ),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < steps.length; i++) ...[if (i > 0) const SizedBox(width: _barGap), Expanded(child: step(i))],
      ],
    );
  }

  Widget _dots(BuildContext context) {
    final t = context.sheen;
    final label = t.type.footnote.copyWith(fontWeight: FontWeight.w600, height: 1.2);
    final scaler = MediaQuery.textScalerOf(context);
    final dir = Directionality.of(context);
    final skeleton = SheenSkeletonScope.pulseOf(context) != null;
    final inherited = DefaultTextStyle.of(context).style;
    return LayoutBuilder(
      builder: (context, box) {
        double width(String s) {
          // Measure with the inherited style too (font family), exactly as the Text below will lay out.
          final p = TextPainter(
            text: TextSpan(text: s, style: inherited.merge(label)),
            textDirection: dir,
            textScaler: scaler,
            maxLines: 1,
          )..layout();
          final w = p.width;
          p.dispose();
          return w;
        }

        final n = steps.length;
        final fixed = n * _dot + (n - 1) * (2 * _gap + _minLine);
        final all = fixed + steps.fold<double>(0, (a, s) => a + _dotGap + width(s));
        final compact = all > box.maxWidth;

        Widget step(int i) {
          final state = _stateOf(i);
          final done = state == SheenStepState.done, on = state == SheenStepState.current;
          final circle = Container(
            width: _dot,
            height: _dot,
            alignment: Alignment.center,
            decoration: BoxDecoration(shape: BoxShape.circle, color: done || on ? t.colors.accent : t.colors.track),
            child: done
                ? SheenIcon(SheenIcons.check, size: 12, stroke: 3, color: t.colors.onAccent)
                : Text(
                    '${i + 1}',
                    textScaler: TextScaler.noScaling,
                    style: t.type
                        .sized(label, 11)
                        .copyWith(height: 1, color: on ? t.colors.onAccent : t.colors.textSecondary),
                  ),
          );
          final showLabel = !compact || on;
          // inside a SheenSkeletonScope the dot is a circle block and the label a block of its own size
          final text = SheenSkeletonBlock(
            child: Text(
              steps[i],
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: label.copyWith(color: state != SheenStepState.upcoming ? t.colors.text : t.colors.textSecondary),
            ),
          );
          return Semantics(
            container: true,
            selected: on,
            label: showLabel ? null : steps[i],
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ExcludeSemantics(
                  child: SheenSkeletonBlock(shape: const CircleBorder(), child: circle),
                ),
                if (showLabel) ...[
                  const SizedBox(width: _dotGap),
                  if (compact)
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: (box.maxWidth - fixed - _dotGap).clamp(0, double.infinity)),
                      child: text,
                    )
                  else
                    text,
                ],
              ],
            ),
          );
        }

        Widget line(int i) => Expanded(
          child: Container(
            height: _join,
            margin: const EdgeInsets.symmetric(horizontal: _gap),
            // the line into the current step is lit too; inside a SheenSkeletonScope the line is a block of its size
            // and ends, with no colour under it
            decoration: skeleton
                ? null
                : BoxDecoration(
                    color: _stateOf(i) != SheenStepState.upcoming ? t.colors.accentText : t.colors.track,
                    borderRadius: const BorderRadius.all(Radius.circular(_joinRadius)),
                  ),
            child: skeleton
                ? const SheenSkeletonBlock(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(_joinRadius))),
                    child: SizedBox.expand(),
                  )
                : null,
          ),
        );

        return Row(
          children: [
            for (var i = 0; i < n; i++) ...[if (i > 0) line(i), step(i)],
          ],
        );
      },
    );
  }
}

/// How a [SheenStepsLine] draws its steps.
///
/// {@category Navigation}
enum SheenStepsLook {
  /// Numbered 20-point dots joined by lines, a check on each done step. When the labels do not fit, only the current
  /// step keeps its label.
  dots,

  /// One bar per step, all the same width, 3 high and 6 apart, with the step's label 12 under it in 11.5-point
  /// semibold. Done steps and the current one draw the bar in the accent text colour and the label in the text colour;
  /// the steps after them draw the bar on the track and the label in the tertiary text colour. Each label keeps one
  /// line and ends in an ellipsis where it runs past its bar.
  bars,
}

/// Where a step of a flow stands: the state a [SheenStepsLine] gives each of its steps, and the one a
/// [SheenTimelineStep] takes.
///
/// {@category Navigation}
enum SheenStepState {
  /// Before the current step: finished.
  done,

  /// The step the flow is at.
  current,

  /// After the current step: still to come.
  upcoming,

  /// A step that went wrong, such as a delivery that failed. A [SheenStepsLine] never shows it.
  failed;

  /// The state of step [index] (from 0) in a flow at step [current]: done before it, current at it, upcoming after
  /// it, as a [SheenStepsLine] counts.
  static SheenStepState of(int index, int current) => index < current
      ? done
      : index == current
      ? SheenStepState.current
      : upcoming;
}
