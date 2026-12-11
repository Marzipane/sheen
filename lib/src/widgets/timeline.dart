import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

import 'beside_or_under.dart';

/// The width of a [SheenTimeline]'s marker column, which holds the dots and the line between them.
const double _marker = 22;

/// The side of a step's dot, and how far its top sits under the step's top.
const double _dot = 12, _dotTop = 4;

/// The surface-coloured ring around a dot that is not current, which cuts the line where it meets the dot.
const double _ring = 3;

/// The halo around the current step's dot, and how much of the accent it takes.
const double _halo = 4, _haloAlpha = .25;

/// The width of the line between the dots, and where it starts under a step's top. It runs on 2 points past the
/// step's end, under the next dot's ring.
const double _line = 2, _lineTop = 14, _lineOverrun = 2;

/// The space between the marker column, the text and the time.
const double _columnGap = SheenSpace.m;

/// The space under each step but the last.
const double _stepGap = SheenSpace.l;

/// The size of a step's label, and of its detail line and time.
const double _labelSize = 15, _smallSize = 13;

/// The line height of a step's label, detail line and time, as a multiple of their size.
const double _lineHeight = 1.5;

/// One step of a [SheenTimeline]: a [label], an optional [detail] line under it, an optional [time] at the end, and
/// its [state].
///
/// {@category Navigation}
@immutable
class SheenTimelineStep {
  /// A step labelled [label] in [state].
  const SheenTimelineStep(this.label, {required this.state, this.detail, this.time, this.semanticLabel});

  /// What happened or will happen, such as "Packed".
  final String label;

  /// Where the step stands: done, current, upcoming or failed.
  final SheenStepState state;

  /// A small line under the label, such as who did it and when.
  final String? detail;

  /// A short time at the end of the step, in tabular figures.
  final String? time;

  /// What a screen reader says for the step in place of its texts and its state's word. When null it hears the
  /// label with the state's word after it (as in "Picked up, done"), then the detail line and the time.
  final String? semanticLabel;
}

/// A vertical list of steps joined by a line, such as the history of an order or a delivery: each step's dot shows
/// its [SheenStepState], with its label, an optional detail line and an optional time.
///
/// A done step's dot is the success colour, the current one the accent with a halo of it at 25 %, an upcoming one the
/// track colour and a failed one the danger colour. A 2-point line in the track colour joins the dots, and each dot
/// but the current one keeps a 3-point ring of the surface colour that cuts the line. Labels are 15-point semibold,
/// the detail line and the time 13 points in the secondary text colour, and steps sit 16 apart. In right-to-left text
/// the dots sit at the right. When the longest word of a step's label or detail line would not fit beside its time, as
/// at the largest text sizes, the time goes under them, at the end.
///
/// A screen reader hears each step once: its label with its state's word after it, from [SheenStrings.stepDone],
/// [SheenStrings.stepCurrent], [SheenStrings.stepUpcoming] or [SheenStrings.stepFailed], then its detail line and
/// its time. Translate the words on [SheenScope.strings].
///
/// Inside a [SheenSkeletonScope] every dot is the track colour with its surface ring, the current one too, and the
/// dots and the line pulse with the scope. A step's label and detail line are blocks as wide as the text column and
/// as tall as their lines, and its time a block of its own size, with 7-point corners. The timeline then says nothing.
///
/// ```dart
/// SheenTimeline(
///   steps: [
///     SheenTimelineStep('Ordered', state: SheenStepState.done, detail: 'Mon 2 Mar, 9:12'),
///     SheenTimelineStep('Packed', state: SheenStepState.current, detail: 'At the warehouse'),
///     SheenTimelineStep('Delivered', state: SheenStepState.upcoming),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class SheenTimeline extends StatelessWidget {
  /// A timeline of [steps], first to last.
  const SheenTimeline({super.key, required this.steps});

  /// The steps, first to last.
  final List<SheenTimelineStep> steps;

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    final small = t.type
        .sized(t.type.footnote, _smallSize)
        .copyWith(color: t.colors.textSecondary, height: _lineHeight);
    // a skeleton of the timeline says nothing: the scope says its label
    return ExcludeSemantics(
      excluding: SheenSkeletonScope.pulseOf(context) != null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < steps.length; i++)
            _Step(
              key: ValueKey('sheen-timeline-step-$i'),
              step: steps[i],
              last: i == steps.length - 1,
              label: t.type
                  .sized(t.type.subhead, _labelSize)
                  .copyWith(fontWeight: SheenWeight.semibold, color: t.colors.text, height: _lineHeight),
              small: small,
            ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({super.key, required this.step, required this.last, required this.label, required this.small});

  final SheenTimelineStep step;
  final bool last;
  final TextStyle label;
  final TextStyle small;

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    final strings = SheenStrings.of(context);
    // each state says its own word after the label, so done, upcoming and failed don't read alike
    final word = switch (step.state) {
      SheenStepState.done => strings.stepDone,
      SheenStepState.current => strings.stepCurrent,
      SheenStepState.upcoming => strings.stepUpcoming,
      SheenStepState.failed => strings.stepFailed,
    };
    // inside a SheenSkeletonScope the label and the detail line are blocks as wide as the column, the time a block of
    // its own size, and the dots all take the track colour with their ring
    final pulse = SheenSkeletonScope.pulseOf(context);
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SheenSkeletonBlock(
          fit: SheenSkeletonFit.width,
          child: Text(step.label, semanticsLabel: [step.label, word].join(', '), style: label),
        ),
        if (step.detail case final detail?)
          SheenSkeletonBlock(
            fit: SheenSkeletonFit.width,
            child: Text(detail, style: small),
          ),
      ],
    );
    final timeStyle = small.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    final texts = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(width: _marker + _columnGap),
        Expanded(
          child: switch (step.time) {
            null => words,
            // the label and the detail keep their words whole: the time sits beside them while their longest word
            // fits, and under them, at the end, at the largest text sizes where it would not
            final time => BesideOrUnder(
              start: words,
              end: SheenSkeletonBlock(child: Text(time, style: timeStyle)),
              needs:
                  math.max(
                    textWidths(context, step.label, label).longestWord,
                    step.detail == null ? 0 : textWidths(context, step.detail!, small).longestWord,
                  ) +
                  _columnGap +
                  textWidths(context, time, timeStyle).line,
              rest: BesideRest.start,
              gap: _columnGap,
              stackGap: 0,
            ),
          },
        ),
      ],
    );
    final current = step.state == SheenStepState.current && pulse == null;
    final marker = CustomPaint(
      key: const ValueKey('sheen-timeline-marker'),
      painter: _MarkerPainter(
        dot: switch (step.state) {
          _ when pulse != null => t.colors.track,
          SheenStepState.done => t.colors.success,
          SheenStepState.current => t.colors.accent,
          SheenStepState.upcoming => t.colors.track,
          SheenStepState.failed => t.colors.danger,
        },
        around: current ? t.colors.accent.withValues(alpha: _haloAlpha) : t.colors.surface,
        aroundWidth: current ? _halo : _ring,
        line: last ? null : t.colors.track,
      ),
    );
    final semanticLabel = step.semanticLabel;
    return MergeSemantics(
      child: Semantics(
        container: true,
        selected: step.state == SheenStepState.current,
        label: semanticLabel,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            PositionedDirectional(
              start: 0,
              top: 0,
              bottom: 0,
              width: _marker,
              child: switch (pulse) {
                final pulse? => FadeTransition(opacity: pulse, child: marker),
                null => marker,
              },
            ),
            Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : _stepGap),
              child: semanticLabel == null ? texts : ExcludeSemantics(child: texts),
            ),
          ],
        ),
      ),
    );
  }
}

/// Paints a step's marker: the line on to the next step, then the ring or halo, then the dot over it.
class _MarkerPainter extends CustomPainter {
  const _MarkerPainter({required this.dot, required this.around, required this.aroundWidth, required this.line});

  final Color dot;
  final Color around;
  final double aroundWidth;

  /// The line's colour, or null for the last step, which has none.
  final Color? line;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = Offset(size.width / 2, _dotTop + _dot / 2);
    if (line case final color?) {
      canvas.drawRect(
        Rect.fromLTRB(centre.dx - _line / 2, _lineTop, centre.dx + _line / 2, size.height + _lineOverrun),
        Paint()..color = color,
      );
    }
    canvas
      ..drawCircle(centre, _dot / 2 + aroundWidth, Paint()..color = around)
      ..drawCircle(centre, _dot / 2, Paint()..color = dot);
  }

  @override
  bool shouldRepaint(_MarkerPainter old) =>
      old.dot != dot || old.around != around || old.aroundWidth != aroundWidth || old.line != line;
}
