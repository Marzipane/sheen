import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

import '../foundation/material_bridge.dart';
import '../glass/painters.dart';
import 'grabber.dart';

/// Opens a sheet with a header: a grabber, a close button, the [title] and, when [doneLabel] is given, a prominent
/// Done button. It has two heights (detents), [medium] and [large] (fractions of the screen), snaps between them
/// and closes when dragged down or when the dim behind it is tapped. Without a [title] the sheet has no header: the
/// grabber, then the content ([SheenSheetBody.title]).
///
/// With [fit] [SheenSheetFit.content] the sheet is as tall as its content instead, at most [large]; see
/// [SheenSheetFit.content].
///
/// [builder] gets the sheet's scroll controller: give it to the sheet's list so that scrolling and dragging the sheet
/// work together.
///
/// ```dart
/// final picked = await showSheenSheet<String>(
///   context: context,
///   title: 'Sort by',
///   builder: (context, scroll) => ListView(
///     controller: scroll,
///     children: [
///       SheenListRow(title: 'Price', onTap: () => Navigator.pop(context, 'price')),
///     ],
///   ),
/// );
/// ```
///
/// Returns the value the sheet was popped with, or null. The labels default to [SheenStrings].
///
/// Set [useRootNavigator] when [context] is inside a nested navigator (a tab with its own back stack), so the sheet
/// covers the whole app, tab bar included. [close], [titleAlign] and [titleSize] shape the header, as on
/// [SheenSheetBody].
///
/// {@category Sheets}
Future<T?> showSheenSheet<T>({
  required BuildContext context,
  String? title,
  required Widget Function(BuildContext context, ScrollController scroll) builder,
  String? cancelLabel,
  String? doneLabel,
  VoidCallback? onDone,
  String? subtitle,
  double medium = .55,
  double large = .92,
  bool startLarge = true,
  bool useRootNavigator = false,
  SheenSheetClose close = SheenSheetClose.button,
  SheenSheetTitleAlign titleAlign = SheenSheetTitleAlign.center,
  SheenSheetTitleSize titleSize = SheenSheetTitleSize.regular,
  SheenSheetFit fit = SheenSheetFit.detents,
}) => showSheenCustomSheet<T>(
  context: context,
  medium: medium,
  large: large,
  startLarge: startLarge,
  useRootNavigator: useRootNavigator,
  fit: fit,
  builder: (sheetContext, scroll) => SheenSheetBody(
    title: title,
    subtitle: subtitle,
    cancelLabel: cancelLabel,
    doneLabel: doneLabel,
    close: close,
    titleAlign: titleAlign,
    titleSize: titleSize,
    onCancel: () => Navigator.of(sheetContext).pop(),
    onDone: doneLabel == null
        ? null
        : () {
            onDone?.call();
            Navigator.of(sheetContext).pop();
          },
    child: builder(sheetContext, scroll),
  ),
);

/// Opens a sheet whose whole surface [builder] draws, usually a [SheenSheetBody] whose header it controls itself (for
/// example a Done button that waits for a valid choice). The presentation is that of [showSheenSheet], and so are
/// [useRootNavigator] and [fit].
///
/// {@category Sheets}
Future<T?> showSheenCustomSheet<T>({
  required BuildContext context,
  required Widget Function(BuildContext sheetContext, ScrollController scroll) builder,
  double medium = .55,
  double large = .92,
  bool startLarge = true,
  bool useRootNavigator = false,
  SheenSheetFit fit = SheenSheetFit.detents,
}) {
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  return navigator.push(
    SheenSheetRoute<T>(
      builder: builder,
      medium: medium,
      large: large,
      startLarge: startLarge,
      fit: fit,
      reduceMotion: SheenMotion.reduced(context),
      barrierLabel: SheenStrings.of(context).close,
      themes: InheritedTheme.capture(from: context, to: navigator.context),
    ),
  );
}

/// How tall a sheet is: snapping between two heights, or as tall as its content.
///
/// {@category Sheets}
enum SheenSheetFit {
  /// Two heights (detents), the medium and the large fraction of the screen. The sheet opens at one of them, snaps
  /// between them when dragged and closes when dragged far down. Its content fills it.
  detents,

  /// As tall as its content, at most the large fraction of the screen, such as a notice with a photo, a line and a
  /// button. Give it content that sizes itself, such as a [Column]; content taller than the large fraction scrolls
  /// when it is a [SingleChildScrollView] with the sheet's scroll controller. A [SheenSheetBody] in it gives its
  /// content the sheet's width and keeps the screen's bottom inset (24 at least) under it. The sheet closes when
  /// dragged down past half its height or flung down, and springs back from a shorter drag.
  content,
}

/// How far down, as a part of its height, a [SheenSheetFit.content] sheet is dragged before it closes on release:
/// half, as Flutter's bottom sheet.
const double _contentCloseDrag = .5;

/// How fast a downward fling closes a [SheenSheetFit.content] sheet, in points per second, as Flutter's bottom sheet.
const double _contentCloseFling = 700;

/// The route behind [showSheenSheet] and [showSheenCustomSheet], for apps that push routes themselves.
///
/// On a wide window the sheet stays a column of at most [SheenLayout.sheet] points, centred.
///
/// {@category Sheets}
class SheenSheetRoute<T> extends PopupRoute<T> {
  /// A sheet route whose surface [builder] draws.
  SheenSheetRoute({
    required this.builder,
    this.medium = .55,
    this.large = .92,
    this.startLarge = true,
    this.fit = SheenSheetFit.detents,
    this.reduceMotion = false,
    this.barrierLabel,
    this.themes,
    super.settings,
  }) : assert(0 < medium && medium <= large && large <= 1);

  /// Builds the sheet's surface; give the scroll controller to its list.
  final Widget Function(BuildContext context, ScrollController scroll) builder;

  /// The lower detent, as a fraction of the screen height. A [SheenSheetFit.content] sheet has none.
  final double medium;

  /// The upper detent, as a fraction of the screen height: the most a [SheenSheetFit.content] sheet grows to.
  final double large;

  /// Opens at [large] rather than [medium]. A [SheenSheetFit.content] sheet opens at its content's height.
  final bool startLarge;

  /// Snapping between [medium] and [large] (the default), or as tall as the content.
  final SheenSheetFit fit;

  /// Cross-fades instead of sliding (pass `SheenMotion.reduced(context)`).
  final bool reduceMotion;

  /// The themes of the screen that opened the sheet (`InheritedTheme.capture`), so the sheet looks like it.
  final CapturedThemes? themes;

  /// The lowest the sheet goes before it closes.
  static const double closeExtent = .25;

  @override
  final String? barrierLabel;

  @override
  Color get barrierColor => const Color.fromRGBO(0, 0, 0, .45);

  @override
  bool get barrierDismissible => true;

  @override
  Duration get transitionDuration => reduceMotion ? SheenMotion.reducedFade : SheenMotion.smoothSettle;

  @override
  Duration get reverseTransitionDuration => reduceMotion ? SheenMotion.reducedFade : const Duration(milliseconds: 250);

  bool _closeAtBottom(DraggableScrollableNotification n) {
    if (n.extent <= n.minExtent + .001 && n.shouldCloseOnMinExtent && isCurrent && !animation!.isAnimating) {
      navigator?.pop();
    }
    return false;
  }

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) {
    final initial = startLarge ? large : medium;
    Widget surface(BuildContext c, ScrollController scroll) =>
        Semantics(scopesRoute: true, namesRoute: true, explicitChildNodes: true, child: builder(c, scroll));
    final sheet = switch (fit) {
      SheenSheetFit.detents => Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: SheenLayout.sheet),
          child: SheenDetentHaptics(
            detents: [medium, large],
            initial: initial,
            child: NotificationListener<DraggableScrollableNotification>(
              onNotification: _closeAtBottom,
              child: DraggableScrollableSheet(
                snap: true,
                initialChildSize: initial,
                minChildSize: closeExtent,
                maxChildSize: large,
                snapSizes: [if (medium < large) medium],
                builder: surface,
              ),
            ),
          ),
        ),
      ),
      SheenSheetFit.content => _ContentFitFrame(
        large: large,
        reduceMotion: reduceMotion,
        onClose: () {
          if (isCurrent) navigator?.pop();
        },
        builder: surface,
      ),
    };
    // the app's own Material widgets in the sheet (a TextField, a Slider) need a Material above them, as Flutter's
    // bottom sheet gives; it sits outside the opener's themes, so their text style still wins over Material's
    return SheenMaterialBridge(child: themes?.wrap(sheet) ?? sheet);
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (reduceMotion) return FadeTransition(opacity: animation, child: child);
    final slide = Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero).animate(
      CurvedAnimation(
        parent: animation,
        curve: SheenMotion.curveOf(SheenMotion.smooth),
        reverseCurve: SheenMotion.easeIn,
      ),
    );
    return SlideTransition(position: slide, child: child);
  }
}

/// A light tap when a dragged sheet reaches one of its detents, as iOS sheets give; nothing while it opens.
///
/// {@category Sheets}
class SheenDetentHaptics extends StatefulWidget {
  /// Watches the `DraggableScrollableSheet` in [child] for [detents].
  const SheenDetentHaptics({super.key, required this.detents, required this.initial, required this.child});

  /// The sheet sizes that give a tap when reached.
  final List<double> detents;

  /// The size the sheet opens at (no tap for it).
  final double initial;

  /// The subtree holding the sheet.
  final Widget child;

  @override
  State<SheenDetentHaptics> createState() => _DetentHapticsState();
}

class _DetentHapticsState extends State<SheenDetentHaptics> {
  late double? _at = widget.initial;

  bool _onExtent(DraggableScrollableNotification n) {
    double? at;
    for (final d in widget.detents) {
      if ((n.extent - d).abs() < .003) at = d;
    }
    if (at != null && at != _at) HapticFeedback.lightImpact();
    _at = at;
    return false;
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<DraggableScrollableNotification>(onNotification: _onExtent, child: widget.child);
}

/// Tells a [SheenSheetBody] which [SheenSheetFit] its route gave it.
class _SheetFitScope extends InheritedWidget {
  const _SheetFitScope({required this.fit, required super.child});

  final SheenSheetFit fit;

  /// The fit of the sheet around [context]; [SheenSheetFit.detents] outside a sheet route.
  static SheenSheetFit of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SheetFitScope>()?.fit ?? SheenSheetFit.detents;

  @override
  bool updateShouldNotify(_SheetFitScope oldWidget) => fit != oldWidget.fit;
}

/// The frame of a [SheenSheetFit.content] sheet: it holds what [builder] draws at the bottom, as tall as that and at
/// most [large] of the screen, following a downward drag and closing past half its height or on a fling.
class _ContentFitFrame extends StatefulWidget {
  const _ContentFitFrame({
    required this.large,
    required this.reduceMotion,
    required this.onClose,
    required this.builder,
  });

  final double large;
  final bool reduceMotion;
  final VoidCallback onClose;
  final Widget Function(BuildContext context, ScrollController scroll) builder;

  @override
  State<_ContentFitFrame> createState() => _ContentFitFrameState();
}

class _ContentFitFrameState extends State<_ContentFitFrame> with SingleTickerProviderStateMixin {
  final _scroll = ScrollController();
  final _sheet = GlobalKey();

  /// How far the sheet is dragged down, in points.
  late final _drag = AnimationController.unbounded(vsync: this);

  @override
  void dispose() {
    _drag.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onDragEnd(DragEndDetails details) {
    final height = _sheet.currentContext?.size?.height ?? 0;
    if (details.velocity.pixelsPerSecond.dy >= _contentCloseFling || _drag.value > height * _contentCloseDrag) {
      widget.onClose();
    } else if (widget.reduceMotion) {
      _drag.value = 0;
    } else {
      _drag.animateTo(0, duration: SheenMotion.snappySettle, curve: SheenMotion.easeOut);
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: SheenLayout.sheet, maxHeight: box.maxHeight * widget.large),
        child: AnimatedBuilder(
          animation: _drag,
          builder: (context, sheet) => Transform.translate(offset: Offset(0, _drag.value), child: sheet),
          child: GestureDetector(
            key: _sheet,
            // a screen reader closes the sheet from its close button or its grabber, not by scrolling it
            excludeFromSemantics: true,
            onVerticalDragStart: (_) => _drag.stop(),
            onVerticalDragUpdate: (d) => _drag.value = math.max(0, _drag.value + d.delta.dy),
            onVerticalDragEnd: _onDragEnd,
            child: SizedBox(
              // the sheet spans the window up to its widest, as a detents sheet does
              width: double.infinity,
              child: _SheetFitScope(fit: SheenSheetFit.content, child: widget.builder(context, _scroll)),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Marks a subtree on a raised ground, such as a sheet: lists and fields inside it take
/// [SheenColors.surfaceMuted] instead of [SheenColors.surface], so they stay apart from the ground.
///
/// {@category Sheets}
class SheenNested extends InheritedWidget {
  /// Marks [child] as nested.
  const SheenNested({super.key, required super.child});

  /// Whether [context] is inside a [SheenNested].
  static bool of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<SheenNested>() != null;

  @override
  bool updateShouldNotify(SheenNested oldWidget) => false;
}

const double _grabberTop = 6, _headerTop = 5;

// the width of the close button, kept on the other side so the title stays centred
const double _headerButton = 44;

/// The space between the footer buttons of a [SheenSheetBody], and above them.
const double _footerGap = 10, _footerTop = SheenSpace.m;

/// The space under the content of a [SheenSheetBody] that runs to the sheet's foot (one without a title, or in a
/// [SheenSheetFit.content] sheet) when the screen's bottom inset is smaller, as under its footer buttons.
const double _footMin = SheenSpace.xxl;

/// A [SheenSheetBody] without a title: the space above its grabber, and between the grabber and the content (the
/// grabber's own 4 and the sheet's 12-point gap, as sheen's web sheet sets them).
const double _plainGrabberTop = SheenSpace.m, _plainGrabberGap = SheenSpace.xs + SheenSpace.m;

/// The side of the close circle at the end of a [SheenSheetClose.end] header.
const double _closeEndSize = 34;

/// The space between a [SheenSheetClose.end] header's tap area and the sheet's end edge, so the circle sits 16 from
/// it, as sheen's web sheets place it.
const double _closeEndInset = SheenSpace.l - (_headerButton - _closeEndSize) / 2;

/// The close glyph's size in the circle of a [SheenSheetClose.end] header, and the stroke the round close button
/// draws it with.
const double _closeGlyph = 18, _closeStroke = 2.2;

/// Whether a sheet's header has a close button, and where.
///
/// {@category Sheets}
enum SheenSheetClose {
  /// A round close button at the start of the header.
  button,

  /// No close button: the sheet closes when dragged down or when the dim behind it is tapped, and a screen reader
  /// closes it from the grabber, which says [SheenStrings.cancel].
  none,

  /// A small close circle at the end of the header, in Done's place: 34 points across in [SheenColors.track], its
  /// glyph 18 points in the text colour, 16 from the sheet's edge, with a 44-point tap area around it. A sheet with it
  /// has no Done and no [SheenSheetBody.trailing].
  end,
}

/// How large a sheet's title is.
///
/// {@category Sheets}
enum SheenSheetTitleSize {
  /// [SheenType.headline], 17-point semibold, with the subtitle in [SheenType.caption] under it.
  regular,

  /// [SheenType.title], 22-point bold, at the start of the header whatever [SheenSheetBody.titleAlign] is, with the
  /// subtitle in [SheenType.subhead], 15 points in the secondary text colour, under it. A sheet that holds a form or a
  /// set of filters takes it.
  large,
}

/// How a sheet's header lines up its title and subtitle.
///
/// {@category Sheets}
enum SheenSheetTitleAlign {
  /// Centred between the header's buttons.
  center,

  /// At the start of the header, on the left in English and on the right in Arabic: after the close button, or 16
  /// from the sheet's edge without one.
  start,
}

/// The surface of a sheet: the grabber, a header with a close button, the title and Done (or [trailing]), the
/// content, marked [SheenNested], and optional [footerButtons]. For [showSheenCustomSheet].
///
/// Without a [title] the sheet has no header, as sheen's web sheet: the grabber 12 from the top in
/// [SheenColors.track], then 16 under it the content, as wide as the sheet less [SheenSpace.l] at each side, with the
/// screen's bottom inset (24 at least) under it, or the footer buttons. A screen reader closes it from the grabber.
///
/// In a [SheenSheetFit.content] sheet the body is as tall as its header, its content and its foot; the content spans
/// the sheet's width and keeps the screen's bottom inset (24 at least) under it when there are no footer buttons.
///
/// {@category Sheets}
class SheenSheetBody extends StatelessWidget {
  /// A sheet surface titled [title] around [child], or without a header when [title] is null.
  const SheenSheetBody({
    super.key,
    this.title,
    this.cancelLabel,
    required this.onCancel,
    required this.child,
    this.doneLabel,
    this.onDone,
    this.trailing,
    this.subtitle,
    this.close = SheenSheetClose.button,
    this.titleAlign = SheenSheetTitleAlign.center,
    this.titleSize = SheenSheetTitleSize.regular,
    this.footerButtons = const [],
  }) : assert(
         title != null || (subtitle == null && doneLabel == null && trailing == null),
         'A subtitle, Done or trailing sits in the header, which only a title gives.',
       ),
       assert(
         close != SheenSheetClose.end || (doneLabel == null && trailing == null),
         'The close circle at the end takes the place of Done and trailing.',
       );

  /// The title in the header. Long text wraps. When null the sheet has no header: the grabber, then the content.
  final String? title;

  /// A line under the title, such as "172 results · 20–22 Oct". Long text wraps, like the title.
  final String? subtitle;

  /// The close button's label for screen readers; [SheenStrings.cancel] when null.
  final String? cancelLabel;

  /// Shows a prominent Done (check) button with this label; null shows none.
  final String? doneLabel;

  /// Called by the close button.
  final VoidCallback onCancel;

  /// Called by Done; null shows Done dimmed and inert, for a choice that is not valid yet.
  final VoidCallback? onDone;

  /// Shown in place of Done: a text action such as Reset.
  final Widget? trailing;

  /// The content, usually a list using the sheet's scroll controller.
  final Widget child;

  /// A round close button at the start of the header (the default), a small close circle at its end, or none.
  final SheenSheetClose close;

  /// The title and subtitle centred (the default) or at the start. A [SheenSheetTitleSize.large] title sits at the
  /// start either way.
  final SheenSheetTitleAlign titleAlign;

  /// The title in [SheenType.headline] (the default) or, with [SheenSheetTitleSize.large], in [SheenType.title] at
  /// the start.
  final SheenSheetTitleSize titleSize;

  /// Buttons at the foot of the sheet, under the content, such as Clear all and Show 9 results: side by side and the
  /// same width, 10 apart, or a line each when a label does not fit ([SheenButtonWidths.equal]); 12 under the content,
  /// 16 from the sheet's sides and clear of the home indicator. Give them `expand: true`. None by default.
  final List<Widget> footerButtons;

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    final cancel = cancelLabel ?? SheenStrings.of(context).cancel;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final heading = title;
    final fitsContent = _SheetFitScope.of(context) == SheenSheetFit.content;
    // a sheet without a header, or one as tall as its content, ends where the content ends: keep it clear of the home
    // indicator, as the footer buttons are
    final foot = footerButtons.isEmpty && (heading == null || fitsContent) ? math.max(bottomInset, _footMin) : 0.0;
    final nested = SheenNested(child: child);
    final content = Padding(
      padding: EdgeInsets.fromLTRB(heading == null ? SheenSpace.l : 0, 0, heading == null ? SheenSpace.l : 0, foot),
      // the new looks give their content the sheet's width, as sheen's web sheet does; a titled sheet between detents
      // keeps its content as it always laid out
      child: heading == null || fitsContent ? SizedBox(width: double.infinity, child: nested) : nested,
    );
    const shape = RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(SheenRadius.sheet)));
    return DecoratedBox(
      decoration: ShapeDecoration(shape: shape, color: t.colors.sheet),
      child: CustomPaint(
        foregroundPainter: SheenGlassEdgePainter(
          shape: shape,
          rim: const [Color(0x00FFFFFF), Color(0x00FFFFFF)],
          rimStops: const [0, 1],
          rimAngle: 180,
          innerTop: t.isDark ? const Color.fromRGBO(255, 255, 255, .12) : const Color.fromRGBO(0, 0, 0, .06),
          innerTopWidth: 1,
        ),
        child: ClipPath(
          clipper: const ShapeBorderClipper(shape: shape),
          child: LayoutBuilder(
            builder: (context, box) => Column(
              // as tall as the content in a content sheet; the sheet's whole height between its detents
              mainAxisSize: fitsContent ? MainAxisSize.min : MainAxisSize.max,
              children: [
                if (heading == null) ...[
                  const SizedBox(height: _plainGrabberTop),
                  // no header and so no close button: the grabber is how a screen reader closes the sheet
                  Semantics(
                    label: cancel,
                    button: true,
                    onTap: onCancel,
                    child: SheenGrabber(color: t.colors.track),
                  ),
                  const SizedBox(height: _plainGrabberGap),
                ] else ...[
                  const SizedBox(height: _grabberTop),
                  Semantics(
                    label: cancel,
                    // without a close button the grabber is how a screen reader closes the sheet
                    button: close == SheenSheetClose.none ? true : null,
                    onTap: close == SheenSheetClose.none ? onCancel : null,
                    child: const SheenGrabber(),
                  ),
                  _header(context, heading, cancel, box.maxHeight),
                ],
                if (fitsContent) Flexible(child: content) else Expanded(child: content),
                if (footerButtons.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      SheenSpace.l,
                      _footerTop,
                      SheenSpace.l,
                      math.max(bottomInset, _footMin),
                    ),
                    child: SheenButtonRow(
                      widths: SheenButtonWidths.equal,
                      spacing: _footerGap,
                      children: footerButtons,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The header row: the close button, [heading] with the subtitle, and Done or [trailing]. Text can make it tall on a
  /// short sheet: it takes half of [maxHeight] at most and only the text scrolls, so the body and the buttons stay.
  Widget _header(BuildContext context, String heading, String cancel, double maxHeight) {
    final t = context.sheen;
    final large = titleSize == SheenSheetTitleSize.large;
    // a large title always sits at the start
    final align = large ? SheenSheetTitleAlign.start : titleAlign;
    final start = align == SheenSheetTitleAlign.start;
    final textAlign = start ? TextAlign.start : TextAlign.center;
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        SheenSpace.m,
        _headerTop,
        close == SheenSheetClose.end ? _closeEndInset : SheenSpace.m,
        SheenSpace.s,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight / 2),
        child: Row(
          children: [
            switch ((close, align)) {
              (SheenSheetClose.button, SheenSheetTitleAlign.center) => SheenIconButton(
                icon: SheenIcons.close,
                semanticLabel: cancel,
                stroke: _closeStroke,
                onTap: onCancel,
              ),
              (SheenSheetClose.button, SheenSheetTitleAlign.start) => Padding(
                padding: const EdgeInsetsDirectional.only(end: SheenSpace.s),
                child: SheenIconButton(
                  icon: SheenIcons.close,
                  semanticLabel: cancel,
                  stroke: _closeStroke,
                  onTap: onCancel,
                ),
              ),
              // the other side's button place, so the title stays centred
              (SheenSheetClose.none || SheenSheetClose.end, SheenSheetTitleAlign.center) => const SizedBox(
                width: _headerButton,
              ),
              // 16 from the sheet's edge, with the header's own 12
              (SheenSheetClose.none || SheenSheetClose.end, SheenSheetTitleAlign.start) => const SizedBox(
                width: SheenSpace.xs,
              ),
            },
            Expanded(
              child: SingleChildScrollView(
                primary: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: start ? CrossAxisAlignment.start : CrossAxisAlignment.center,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        heading,
                        textAlign: textAlign,
                        style: (large ? t.type.title : t.type.headline).copyWith(color: t.colors.text),
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        textAlign: textAlign,
                        style: (large ? t.type.subhead : t.type.caption).copyWith(color: t.colors.textSecondary),
                      ),
                  ],
                ),
              ),
            ),
            if (close == SheenSheetClose.end)
              SheenPressable(
                onTap: onCancel,
                semanticLabel: cancel,
                child: SizedBox.square(
                  dimension: _headerButton,
                  child: Center(
                    child: Container(
                      key: const ValueKey('sheen-sheet-close-end'),
                      width: _closeEndSize,
                      height: _closeEndSize,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: t.colors.track, shape: BoxShape.circle),
                      child: SheenIcon(SheenIcons.close, size: _closeGlyph, stroke: _closeStroke, color: t.colors.text),
                    ),
                  ),
                ),
              )
            else if (trailing != null)
              ConstrainedBox(constraints: const BoxConstraints(minWidth: 44), child: trailing)
            else if (doneLabel != null)
              // without [onDone] Done waits for a valid choice: dimmed and inert (SheenIconButton's disabled state)
              SheenIconButton(
                icon: SheenIcons.check,
                semanticLabel: doneLabel!,
                stroke: 2.6,
                variant: SheenGlassVariant.prominent,
                onTap: onDone,
              )
            else
              const SizedBox(width: _headerButton),
          ],
        ),
      ),
    );
  }
}
