import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

import 'beside_or_under.dart';
import 'toast_reach.dart';

/// The space between a bar title capsule that fills the bar ([SheenBarTitleFit.fill], [SheenBarTitleFit.fillToEnd])
/// and the button places beside it.
const double _barGap = 10;

/// How far a [SheenPage] is pulled down past its top before it refreshes ([SheenPage.onRefresh]): the distance
/// Flutter's Cupertino refresh control takes after iOS.
const double _refreshPull = 100;

/// The room a refreshing [SheenPage] holds open under its bar for the spinner: [SheenSpace.hit], with [SheenSpace.s]
/// above and below.
const double _refreshRoom = SheenSpace.hit + 2 * SheenSpace.s;

/// The space between a [SheenPage]'s bottom bar and the bottom of the safe area.
const double _barMargin = SheenSpace.l;

/// The height a [SheenPage] keeps room for under its bottom bar at least: a [SheenActionBar]'s 72. A taller bar takes
/// its own height.
const double _barMinHeight = 72;

/// The space between the end of a [SheenPage]'s content, scrolled to the end, and the top of its bottom bar.
const double _barClear = SheenSpace.xxl;

/// How far above its bottom bar a [SheenPage]'s bottom fade, and the bar space it gives its fields, reach: the fade of
/// a hard edge ([SheenScrollEdgeLook.hard]), so that its opaque ground starts at the top of the bar.
const double _barFade = SheenScrollEdge.hardFade;

/// How a [SheenPage] sizes the capsule of its [SheenPage.barTitle].
///
/// {@category Layout}
enum SheenBarTitleFit {
  /// Sized to its text, centred in the bar.
  text,

  /// Fills the bar: its 44-point height, and the room between the button places at each side, 10 points from each,
  /// with the text centred and [SheenSpace.ml] at its sides.
  fill,

  /// As [fill] at the start. At the end, with no [SheenPage.trailing] control, the capsule runs to the page's end
  /// inset, where [fill] keeps a button's room, such as a bar with a back button and a title only. With a trailing
  /// control it is [fill].
  fillToEnd,
}

/// A full-screen page with an iOS-style large title.
///
/// The title scrolls with the content; once it has scrolled away, a small title fades in at the top. A glass back
/// button (or a close button, for a page presented rather than pushed) and an optional [trailing] control float over a
/// [SheenScrollEdge]; an optional [bottom] bar, usually one primary action, stays above the home indicator, or above
/// the keyboard while it is up, and a focused field scrolls clear of both. On wide
/// windows the content is centred at a readable width ([SheenLayout.readable]).
///
/// ```dart
/// SheenPage(
///   title: 'Settings',
///   children: [
///     const SheenSectionLabel('Account'),
///     SheenListGroup(children: [SheenListRow(title: 'Email', value: 'ada@example.com', onTap: editEmail)]),
///   ],
/// )
/// ```
///
/// A page without a [title], such as a welcome screen whose content is its own heading, shows its content from the top
/// and no small title.
///
/// It needs no `Scaffold`; put it in any route. It keeps clear of the keyboard itself, the way a `Scaffold` does, and a
/// `Scaffold` above it that already did leaves it nothing to do.
///
/// {@category Layout}
class SheenPage extends StatefulWidget {
  /// A page titled [title] showing [children] in a scroll view.
  const SheenPage({
    super.key,
    required this.children,
    this.title,
    this.subtitle,
    this.barTitle,
    this.barDetail,
    this.barTitleFit = SheenBarTitleFit.text,
    this.barTitleSize = SheenBarTitleSize.headline,
    this.aboveTitle,
    this.centered,
    this.close = false,
    this.trailing,
    this.leading,
    this.bottom,
    this.bottomEdge = SheenScrollEdgeLook.hard,
    this.onBack,
    this.backLabel,
    this.controller,
    this.onRefresh,
  });

  /// The large title; without one the content starts at the top and no small title fades into the bar.
  ///
  /// It wraps between words only. When one word is wider than the line, as at the largest text sizes, the title is set
  /// just small enough for that word to fit, and no smaller than [SheenType.title]'s size at the default text size; a
  /// word wider than the line even then ends the title's one line in "…". A screen reader hears the whole title.
  final String? title;

  /// A line under the large title.
  final String? subtitle;

  /// A short name in a glass capsule in the top bar, always shown; the large title then says what the page asks.
  final String? barTitle;

  /// A second line under [barTitle] in the same capsule, such as the step of a flow; a screen reader hears both.
  ///
  /// Inside a [SheenSkeletonScope] an empty [barTitle] or [barDetail], for a page that doesn't know them yet, is a
  /// block at its line's height in the capsule, as [SheenToolbarTitle] draws it. A line with words stays.
  final String? barDetail;

  /// The size of [barTitle] with no [barDetail], as [SheenToolbarTitle.size]: [SheenBarTitleSize.headline], 17
  /// points (the default), or [SheenBarTitleSize.subhead], 15, as sheen's web pages set a bar's title and as the title
  /// sets over a [barDetail].
  final SheenBarTitleSize barTitleSize;

  /// How [barTitle]'s capsule takes the bar: sized to its text and centred (the default), filling the bar between its
  /// buttons, or running from the start button to the end inset when no [trailing] control takes the end.
  final SheenBarTitleFit barTitleFit;

  /// Content above the large title, such as an alert about the page's state; it scrolls with the page, and
  /// [SheenSpace.l] separates it from the title. Without a [title] or [subtitle] it is simply the first child.
  final Widget? aboveTitle;

  /// The content, below the title.
  final List<Widget> children;

  /// A block after the [children], centred in the height they leave above the page's end, such as an empty or an
  /// error state under a row of tabs. When it is taller than that room it follows the children and scrolls with them.
  /// It is measured by its intrinsic height, so it holds text, buttons and states, not a `LayoutBuilder`.
  final Widget? centered;

  /// Shows a close button instead of back: the page was presented, not pushed in a flow.
  final bool close;

  /// A control at the top end, such as a [SheenIconButton].
  final Widget? trailing;

  /// A control at the top start, shown on a page that has no back button (a tab's first page).
  final Widget? leading;

  /// A bar at the bottom, such as a [SheenPrimaryButton] with `expand: true`.
  final Widget? bottom;

  /// How the page covers what scrolls under its [bottom] bar.
  ///
  /// [SheenScrollEdgeLook.hard], the default, lays the page background, opaque, from the top of the bar down to the
  /// screen's end, under a 12-point fade above the bar: nothing of the content shows under or beside the bar,
  /// as on a page whose content ends above its floating bar, and the glass blurs in only the rows just above its top edge. [SheenScrollEdgeLook.soft] fades the
  /// content under the bar instead, so it shows faintly there, as before sheen 0.6.22; for a page that wants its
  /// content seen through a glass bar. Scrolled to its end, the content stops 24 above the bar either way, clear of
  /// the fade.
  final SheenScrollEdgeLook bottomEdge;

  /// Called by the back or close button; pops the route when null. The button shows only when this is set or the
  /// route can be popped.
  final VoidCallback? onBack;

  /// The back or close button's label for screen readers; [SheenStrings.back] or [SheenStrings.close] when null.
  final String? backLabel;

  /// The scroll controller of the content.
  final ScrollController? controller;

  /// Reloads what the page shows when a person pulls the page down past its top, as on iOS. Null, the default, offers
  /// no pull.
  ///
  /// While the page is pulled, a [SheenSpinner] in the secondary text colour shows under the bar, in the gap the pull
  /// opens, its arc growing with the pull. Pulled 100 points, the page calls [onRefresh] once and holds a room of 60
  /// open under the bar, where the spinner turns until the future completes; then the spinner fades and the room
  /// springs closed. With Reduce Motion the spinner still turns, and once it has faded the room closes in one step.
  ///
  /// The page pulls on every platform, and a short page or one with a [centered] block pulls too. A screen reader
  /// gets a [SheenStrings.refresh] action that does the same, and hears [SheenStrings.refreshing] while the page
  /// refreshes. Inside a [SheenSkeletonScope] the page does not refresh. An error the future throws is reported to
  /// [FlutterError.onError]; handle it in the callback, such as with a [SheenToast].
  final Future<void> Function()? onRefresh;

  /// How far below the top of the safe area the page's bar starts: its buttons and its title.
  static const double barTop = 7;

  /// How far below the top of the safe area the page's bar ends: [barTop] and the bar's [SheenSpace.hit] height. A
  /// toast placed under the bar ([SheenToastPlacement.belowBar]) starts a little below it.
  static const double barBottom = barTop + SheenSpace.hit;

  @override
  State<SheenPage> createState() => _SheenPageState();
}

class _SheenPageState extends State<SheenPage> {
  /// How far the content scrolls past the large title's top before the small title shows: about the large title's
  /// height.
  static const double _collapseAt = 44;

  /// The block above the large title ([SheenPage.aboveTitle]), measured to find where the large title starts.
  final GlobalKey _above = GlobalKey();

  /// The pull to refresh, with [SheenPage.onRefresh].
  final GlobalKey<_PullToRefreshState> _refresh = GlobalKey();

  ScrollController? _own;
  bool _collapsed = false;

  /// The bottom bar's height as last laid out; null before its first layout.
  double? _barHeight;

  /// The bottom edge of a toast shown from this page's route with [SheenToastContent.clear], in the page's
  /// coordinates; null while none shows.
  double? _toast;

  /// How far the content moves down, as last built, to keep clear of the toast in [_toast].
  double _toastRoom = 0;

  /// The room kept clear of a toast as last laid out, while it moves too.
  double _toastRoomShown = 0;

  /// The route the page shows in, as last built; null without one.
  ModalRoute<Object?>? _route;

  ScrollController get _controller => widget.controller ?? (_own ??= ScrollController());

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
    ToastReach.shown.addListener(_toastMoved);
    // a toast shown from this route may show already: the page measures it once it has laid out
    if (ToastReach.current != null) WidgetsBinding.instance.addPostFrameCallback((_) => _toastMoved());
  }

  @override
  void didUpdateWidget(SheenPage old) {
    super.didUpdateWidget(old);
    final before = old.controller ?? _own;
    if (before != _controller) {
      before?.removeListener(_onScroll);
      _controller.addListener(_onScroll);
    }
    // content above the title may come, go or change size without a scroll: place the small title again after layout
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _onScroll();
    });
  }

  @override
  void dispose() {
    _follow(null);
    ToastReach.shown.removeListener(_toastMoved);
    _controller.removeListener(_onScroll);
    _own?.dispose();
    super.dispose();
  }

  void _onScroll() {
    final c = _controller;
    // the large title starts under the room a refresh holds open, the room kept clear of a toast and the block above
    // it, if any
    final room = (_refresh.currentState?._room ?? 0) + _toastRoomShown;
    final above = (_above.currentContext?.findRenderObject() as RenderBox?)?.size.height ?? 0;
    final collapsed = c.hasClients && c.offset > room + above + _collapseAt;
    if (collapsed != _collapsed) setState(() => _collapsed = collapsed);
  }

  /// A toast that keeps the content clear came, moved or went: the page takes where it ends, in its own coordinates.
  void _toastMoved() {
    if (!mounted) return;
    // told while the tree builds, such as by a SheenToast.hide in a dispose: the page takes it after this frame
    if (WidgetsBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _toastMoved());
      return;
    }
    final reach = ToastReach.current;
    final box = context.findRenderObject();
    final toast = reach == null || !ToastReach.within(reach.shownFrom, _route) || box is! RenderBox || !box.hasSize
        ? null
        : reach.bottom - box.localToGlobal(Offset.zero).dy;
    if (toast != _toast) setState(() => _toast = toast);
  }

  /// The content laid out with a new room for a toast: the small title follows where the large one is now.
  void _toastRoomLaidOut(double room) {
    if (!mounted) return;
    _toastRoomShown = room;
    _onScroll();
  }

  /// Follows [route]'s transitions, in and out: a page that slides or scales measures a toast against where the
  /// transition has it, so it measures again once a transition ends.
  void _follow(ModalRoute<Object?>? route) {
    if (route == _route) return;
    _route?.animation?.removeStatusListener(_transitionEnded);
    _route?.secondaryAnimation?.removeStatusListener(_transitionEnded);
    _route = route;
    route?.animation?.addStatusListener(_transitionEnded);
    route?.secondaryAnimation?.addStatusListener(_transitionEnded);
  }

  // the transition's last frame has yet to lay out: the page measures after it
  void _transitionEnded(AnimationStatus status) {
    if (!status.isAnimating) WidgetsBinding.instance.addPostFrameCallback((_) => _toastMoved());
  }

  /// Whether a text field in this page has focus: the page keeps it where it is when the room for a toast changes.
  bool _fieldFocused() {
    final focused = FocusManager.instance.primaryFocus?.context;
    return focused != null &&
        focused.mounted &&
        focused.findAncestorWidgetOfExactType<EditableText>() != null &&
        focused.findAncestorStateOfType<_SheenPageState>() == this;
  }

  // the refresh room opened or closed without a scroll: place the small title again after layout
  // the bottom bar laid out at a new height: the end space and the fade follow it
  void _barLaidOut(double height) {
    if (mounted && height != _barHeight) setState(() => _barHeight = height);
  }

  void _roomChanged() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) _onScroll();
  });

  @override
  Widget build(BuildContext context) {
    // As a Scaffold does: the page ends at the top of the keyboard, and what's inside sees no keyboard and no home
    // indicator under it, so the bottom bar sits right on the keyboard and fields scroll into what is left.
    final mq = MediaQuery.of(context);
    final keyboard = mq.viewInsets.bottom;
    // one tree with the keyboard up or down, so a focused field keeps its place and focus
    double over(double v) => math.max(0, v - keyboard);
    return ColoredBox(
      color: context.sheen.colors.background,
      child: Padding(
        padding: EdgeInsets.only(bottom: keyboard),
        child: MediaQuery(
          data: mq
              .removeViewInsets(removeBottom: true)
              .copyWith(
                padding: mq.padding.copyWith(bottom: over(mq.padding.bottom)),
                viewPadding: mq.viewPadding.copyWith(bottom: over(mq.viewPadding.bottom)),
              ),
          child: Builder(builder: _page),
        ),
      ),
    );
  }

  Widget _page(BuildContext context) {
    final t = context.sheen;
    final strings = SheenStrings.of(context);
    final pad = MediaQuery.paddingOf(context);
    final inset = context.contentInset;
    final w = widget;
    final title = w.title;
    final route = ModalRoute.of(context);
    _follow(route);
    final canGoBack = w.onBack != null || (route?.impliesAppBarDismissal ?? false);
    final fills = w.barTitle != null && w.barTitleFit != SheenBarTitleFit.text;
    // the room the bar title keeps at each side for the buttons: a button and the gap beside a capsule that fills the
    // bar, 52 around a centred one; fillToEnd gives the end's room back when no trailing control takes it
    final double room = fills ? SheenSpace.hit + _barGap : 52;
    final double endRoom = fills && w.barTitleFit == SheenBarTitleFit.fillToEnd && w.trailing == null ? 0 : room;
    // the bottom bar and the margin under it, 72 high at least, so that a taller bar keeps the last rows clear of it
    final bar = _barMargin + math.max(_barMinHeight, _barHeight ?? 0);
    final top = pad.top + 64, end = pad.bottom + (w.bottom == null ? 32 : bar + _barClear);
    // a toast shown from this page's route with SheenToastContent.clear: the content starts SheenSpace.l under it
    final toast = _toast;
    _toastRoom = toast == null ? 0 : math.max(0, toast + SheenSpace.l - top);
    final items = <Widget>[
      if (w.aboveTitle case final above?)
        KeyedSubtree(
          key: _above,
          child: title == null && w.subtitle == null
              ? above
              : Padding(
                  padding: const EdgeInsets.only(bottom: SheenSpace.l),
                  child: above,
                ),
        ),
      if (title != null || w.subtitle != null)
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(4, 0, 4, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // inside a SheenSkeletonScope, blocks as wide as the page
              if (title != null)
                Semantics(
                  header: true,
                  child: SheenSkeletonBlock(fit: SheenSkeletonFit.width, child: _LargeTitle(title)),
                ),
              if (w.subtitle != null)
                Padding(
                  padding: EdgeInsets.only(top: title == null ? 0 : 4),
                  child: SheenSkeletonBlock(
                    fit: SheenSkeletonFit.width,
                    child: Text(w.subtitle!, style: t.type.subhead.copyWith(color: t.colors.textSecondary)),
                  ),
                ),
            ],
          ),
        ),
      ...w.children,
    ];
    // the block takes what the children leave of the viewport, at least its own height, and centres itself in it;
    // the page's end space sits inside that room, so a short page does not scroll
    Widget fill(Widget block) => SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: inset),
      sliver: SliverFillRemaining(
        hasScrollBody: false,
        child: Padding(
          padding: EdgeInsets.only(bottom: end),
          child: Center(child: block),
        ),
      ),
    );
    // the scroll view, its content starting [start] below the page's top
    Widget scroll(double start) => switch ((w.centered, w.onRefresh)) {
      // a skeleton has nothing to refresh
      (_, final refresh?) when SheenSkeletonScope.pulseOf(context) == null => Semantics(
        container: true,
        customSemanticsActions: {CustomSemanticsAction(label: strings.refresh): () => _refresh.currentState?._begin()},
        child: CustomScrollView(
          controller: _controller,
          // a short page, the centered block and Android pull too
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          slivers: [
            _PullToRefresh(key: _refresh, top: start, onRefresh: refresh, onRoom: _roomChanged),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(inset, 0, inset, w.centered == null ? end : 0),
              sliver: SliverList(delegate: SliverChildListDelegate(items)),
            ),
            if (w.centered case final block?) fill(block),
          ],
        ),
      ),
      (null, _) => ListView(
        controller: _controller,
        padding: EdgeInsets.fromLTRB(inset, start, inset, end),
        children: items,
      ),
      (final Widget block, _) => CustomScrollView(
        controller: _controller,
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(inset, start, inset, 0),
            sliver: SliverList(delegate: SliverChildListDelegate(items)),
          ),
          fill(block),
        ],
      ),
    };
    // the content moves clear of a toast as the toast comes in, and back as it goes; scrolled content and a focused
    // field stay where they are
    final list = TweenAnimationBuilder<double>(
      tween: Tween(end: _toastRoom),
      duration: SheenMotion.reduced(context) ? Duration.zero : SheenMotion.snappySettle,
      curve: SheenMotion.easeOut,
      builder: (context, room, _) => _ToastRoom(
        room: room,
        controller: _controller,
        keep: _fieldFocused,
        onRoom: _toastRoomLaidOut,
        child: scroll(top + room),
      ),
    );
    // the bar, its buttons and the bottom bar stay as they are inside a SheenSkeletonScope; a bar title or detail the
    // page doesn't know yet (empty) is left to the scope, which draws it as a block in the capsule
    Widget keep(Widget child) => SheenSkeletonKeep(child: child);
    final unknown = switch (w.barTitle) {
      final String title => title.isEmpty || w.barDetail == '',
      null => false,
    };
    Widget keepCapsule(Widget child) => unknown ? child : keep(child);
    return ColoredBox(
      color: t.colors.background,
      child: Stack(
        children: [
          // the bottom bar floats over the list: a focused field scrolls clear of it
          SheenBottomBarSpace(height: w.bottom == null ? 0 : bar + _barFade, child: list),
          SheenScrollEdge.top(height: pad.top + 72),
          PositionedDirectional(
            top: pad.top + SheenPage.barTop,
            start: inset + room,
            end: inset + endRoom,
            height: SheenSpace.hit,
            child: keepCapsule(
              IgnorePointer(
                child: fills
                    ? SheenGlass(
                        padding: const EdgeInsets.symmetric(horizontal: SheenSpace.ml),
                        child: Center(
                          child: SheenToolbarTitle(w.barTitle!, detail: w.barDetail, size: w.barTitleSize),
                        ),
                      )
                    : Center(
                        child: switch ((w.barTitle, title)) {
                          (final String bar, _) => SheenGlass(
                            padding: EdgeInsets.symmetric(
                              horizontal: SheenSpace.l,
                              vertical: w.barDetail == null ? SheenSpace.s : SheenSpace.xs,
                            ),
                            child: SheenToolbarTitle(bar, detail: w.barDetail, size: w.barTitleSize),
                          ),
                          // repeats the large title, so screen readers skip it; at the system size, as
                          // SheenToolbarTitle and UIKit's bars keep it, so its line stays inside the bar and its edge
                          (null, final String large) => ExcludeSemantics(
                            child: AnimatedOpacity(
                              key: const ValueKey('sheen-page-title'),
                              opacity: _collapsed ? 1 : 0,
                              duration: _collapsed ? SheenMotion.fadeIn : SheenMotion.fadeOut,
                              child: MediaQuery.withNoTextScaling(
                                child: Text(
                                  large,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: t.type.headline.copyWith(color: t.colors.text),
                                ),
                              ),
                            ),
                          ),
                          (null, null) => const SizedBox.shrink(),
                        },
                      ),
              ),
            ),
          ),
          if (canGoBack)
            PositionedDirectional(
              start: inset,
              top: pad.top + SheenPage.barTop,
              child: keep(
                SheenIconButton(
                  icon: w.close ? SheenIcons.close : SheenIcons.back,
                  semanticLabel: w.backLabel ?? (w.close ? strings.close : strings.back),
                  stroke: 2.3,
                  onTap: w.onBack ?? () => Navigator.of(context).maybePop(),
                ),
              ),
            ),
          if (!canGoBack && w.leading != null)
            PositionedDirectional(start: inset, top: pad.top + SheenPage.barTop, child: keep(w.leading!)),
          if (w.trailing != null)
            PositionedDirectional(end: inset, top: pad.top + SheenPage.barTop, child: keep(w.trailing!)),
          if (w.bottom != null) ...[
            // with the hard look the ground is opaque from the bar's top down, under the _barFade above it
            SheenScrollEdge.bottom(height: pad.bottom + bar + _barFade, look: w.bottomEdge),
            PositionedDirectional(
              start: inset,
              end: inset,
              bottom: pad.bottom + _barMargin,
              child: keep(_LaidOutHeight(onHeight: _barLaidOut, child: w.bottom!)),
            ),
          ],
        ],
      ),
    );
  }
}

/// How many times a [SheenPage]'s large title measures its widest word again while it sets itself smaller: words set
/// about in proportion to their size, so the first try fits and the others take up rounding.
const int _titleFitTries = 3;

/// A [SheenPage]'s large title ([SheenPage.title]), which wraps between words only.
///
/// A title whose words all fit the line is the plain large title at the ambient text scale. Flutter breaks a word that
/// is wider than the line at any letter, so a title with such a word is set smaller, just enough for that word to fit,
/// and no smaller than [SheenType.title]'s size; a word wider than the line even then ends one line in an ellipsis.
class _LargeTitle extends StatelessWidget {
  const _LargeTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: _fit);

  Widget _fit(BuildContext context, BoxConstraints box) {
    final t = context.sheen;
    final style = t.type.largeTitle.copyWith(color: t.colors.text);
    final scaler = MediaQuery.textScalerOf(context);
    final line = box.maxWidth;
    var widest = _widestWord(context, style, scaler);
    if (widest <= line) return Text(text, style: style);
    // the size at which the widest word takes the line, never under the floor, nor larger than the text scale sets it
    final base = style.fontSize!;
    var size = scaler.scale(base);
    final floor = math.min(size, t.type.title.fontSize!);
    for (var i = 0; i < _titleFitTries && widest > line && size > floor; i++) {
      size = math.max(floor, size * line / widest);
      widest = _widestWord(context, style, TextScaler.linear(size / base));
    }
    final fitted = TextScaler.linear(size / base);
    if (widest <= line) return Text(text, style: style, textScaler: fitted);
    // a word too wide even at the floor: one line ending in "…"; a screen reader still hears the whole title
    return Text(text, style: style, textScaler: fitted, maxLines: 1, overflow: TextOverflow.ellipsis);
  }

  /// The width of the widest word of [text] in [style] at [scaler]: the narrowest the title lays out in without
  /// breaking a word. It measures the text as [Text] sets it.
  double _widestWord(BuildContext context, TextStyle style, TextScaler scaler) {
    var effective = DefaultTextStyle.of(context).style.merge(style);
    if (MediaQuery.boldTextOf(context)) effective = effective.merge(const TextStyle(fontWeight: FontWeight.bold));
    final painter = TextPainter(
      text: TextSpan(text: text, style: effective),
      textDirection: Directionality.of(context),
      textScaler: scaler,
      locale: Localizations.maybeLocaleOf(context),
    )..layout();
    final width = painter.minIntrinsicWidth;
    painter.dispose();
    return width;
  }
}

/// Where a [SheenPage]'s pull to refresh stands.
enum _Pull {
  /// At rest, or pulled short of [_refreshPull].
  idle,

  /// [SheenPage.onRefresh] runs; the spinner turns in the room held open under the bar.
  refreshing,

  /// The future has completed: the spinner fades and the room closes, until the page is back at rest.
  ending,
}

/// How a refreshing [SheenPage]'s room closes: in the scroll's spring, or in one step with Reduce Motion.
enum _Close { spring, step }

/// The top of a [SheenPage] that refreshes: the room under the bar, then the room a refresh holds open and the gap a
/// pull opens, with the spinner in them.
class _PullToRefresh extends StatefulWidget {
  const _PullToRefresh({super.key, required this.top, required this.onRefresh, required this.onRoom});

  /// The room under the bar, above the content.
  final double top;

  /// [SheenPage.onRefresh].
  final Future<void> Function() onRefresh;

  /// Called when the held room opens or closes.
  final VoidCallback onRoom;

  @override
  State<_PullToRefresh> createState() => _PullToRefreshState();
}

class _PullToRefreshState extends State<_PullToRefresh> {
  _Pull _pull = _Pull.idle;

  /// The room held open under the bar: [_refreshRoom] while the page refreshes (and, with Reduce Motion, while its
  /// spinner fades), 0 otherwise.
  double _room = 0;

  /// Starts a refresh without a pull: a screen reader's action.
  void _begin() {
    if (_pull != _Pull.idle) return;
    setState(() {
      _pull = _Pull.refreshing;
      _room = _refreshRoom;
    });
    widget.onRoom();
    _run();
  }

  /// Starts a refresh from a pull, while the page lays out: the room opens and the callback runs after this frame.
  void _pulled() {
    _pull = _Pull.refreshing;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _room = _refreshRoom);
      widget.onRoom();
      _run();
    });
  }

  Future<void> _run() async {
    try {
      await widget.onRefresh();
    } catch (error, stack) {
      // the app handles its errors in the callback; one that comes through is reported, not swallowed
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'sheen',
          context: ErrorDescription('while a SheenPage refreshed'),
        ),
      );
    }
    if (!mounted) return;
    // the spinner fades; the room springs closed at once, or with Reduce Motion once the spinner has faded
    final spring = !SheenMotion.reduced(context);
    setState(() {
      _pull = _Pull.ending;
      if (spring) _room = 0;
    });
    if (spring) widget.onRoom();
  }

  /// The spinner has faded: with Reduce Motion, the room closes now.
  void _faded() {
    if (_pull != _Pull.ending || _room == 0) return;
    setState(() => _room = 0);
    widget.onRoom();
  }

  @override
  Widget build(BuildContext context) => _RefreshSliver(
    top: widget.top,
    room: _room,
    close: SheenMotion.reduced(context) ? _Close.step : _Close.spring,
    child: LayoutBuilder(builder: _gap),
  );

  // the gap under the bar: the held room and the pull past it
  Widget _gap(BuildContext context, BoxConstraints box) {
    final gap = box.maxHeight;
    final pulled = math.max(0.0, gap - _room);
    if (_pull == _Pull.idle && pulled >= _refreshPull) {
      _pulled();
    } else if (_pull == _Pull.ending && _room == 0 && pulled == 0) {
      _pull = _Pull.idle;
    }
    if (gap <= 0) return const SizedBox.shrink();
    final t = context.sheen;
    final progress = math.min(1.0, pulled / _refreshPull);
    final ring = switch (_pull) {
      // the arc grows with the pull up to the arc that turns; a pull is not announced
      _Pull.idle => ExcludeSemantics(
        child: Opacity(
          opacity: progress,
          child: SheenSpinner(value: progress * SheenSpinner.arc, color: t.colors.textSecondary),
        ),
      ),
      _Pull.refreshing || _Pull.ending => AnimatedOpacity(
        opacity: _pull == _Pull.ending ? 0 : 1,
        duration: SheenMotion.reduced(context) ? SheenMotion.reducedFade : SheenMotion.fadeOut,
        onEnd: _faded,
        child: ExcludeSemantics(
          excluding: _pull == _Pull.ending,
          child: Semantics(
            container: true,
            liveRegion: true,
            label: SheenStrings.of(context).refreshing,
            child: SheenSpinner(color: t.colors.textSecondary),
          ),
        ),
      ),
    };
    // the spinner in the middle of the gap while the gap is shorter than the room, then in the middle of the room,
    // under the bar; it never draws over the content
    return ClipRect(
      child: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          height: math.min(gap, _refreshRoom),
          child: Center(child: ring),
        ),
      ),
    );
  }
}

class _RefreshSliver extends SingleChildRenderObjectWidget {
  const _RefreshSliver({required this.top, required this.room, required this.close, required super.child});

  final double top;
  final double room;
  final _Close close;

  @override
  _RenderRefreshSliver createRenderObject(BuildContext context) => _RenderRefreshSliver(top, room, close);

  @override
  void updateRenderObject(BuildContext context, _RenderRefreshSliver renderObject) => renderObject
    ..top = top
    ..room = room
    ..close = close;
}

/// The first sliver of a [SheenPage] that refreshes. It takes the room under the bar and the room a refresh holds,
/// and lays its child out in the gap under the bar: the held room and the distance the page is pulled past its top.
class _RenderRefreshSliver extends RenderSliverSingleBoxAdapter {
  _RenderRefreshSliver(this._top, this._room, this.close);

  double _top;
  set top(double value) {
    if (value == _top) return;
    _top = value;
    markNeedsLayout();
  }

  double _room;
  set room(double value) {
    if (value == _room) return;
    _room = value;
    markNeedsLayout();
  }

  _Close close;

  /// The room already taken into the scroll offset.
  double _applied = 0;

  @override
  void performLayout() {
    final c = constraints;
    // pulled past the top: the overscroll before this first sliver
    final pulled = math.max(0.0, -c.overlap);
    if (_room != _applied) {
      final change = _room - _applied;
      _applied = _room;
      final correction = change > 0
          // opening: the content stays under the finger, or where it was scrolled; at rest at the top it moves down
          // to show the spinner
          ? (c.scrollOffset == 0 && pulled == 0 ? 0.0 : change)
          : switch (close) {
              // the content stays where it is, past the top, and the scroll springs it back
              _Close.spring => change,
              // the content moves up at once; when scrolled it stays where it is
              _Close.step => -math.min(c.scrollOffset, -change),
            };
      if (correction != 0) {
        geometry = SliverGeometry(scrollOffsetCorrection: correction);
        return;
      }
    }
    final extent = _top + _room;
    child!.layout(BoxConstraints.tightFor(width: c.crossAxisExtent, height: _room + pulled), parentUsesSize: true);
    final paintExtent = (extent + pulled - c.scrollOffset).clamp(0.0, c.remainingPaintExtent);
    geometry = SliverGeometry(
      scrollExtent: extent,
      // from the top of the viewport, over the gap the pull opens
      paintOrigin: -pulled,
      paintExtent: paintExtent,
      maxPaintExtent: extent + pulled,
      layoutExtent: (extent - c.scrollOffset).clamp(0.0, paintExtent),
    );
    (child!.parentData! as SliverPhysicalParentData).paintOffset = Offset(0, childMainAxisPosition(child!));
  }

  @override
  double childMainAxisPosition(RenderBox child) => _top - constraints.scrollOffset;
}

/// Sits over a [SheenPage]'s scroll view, whose content starts [room] lower to keep clear of a toast
/// ([SheenToastContent.clear]). When [room] changes, scrolled content, and content with a focused field ([keep]), stay
/// where they are, as [_RenderRefreshSliver] keeps them when its own room opens: the change goes into the scroll offset.
/// Content at the top, with no field focused, moves with the room. [onRoom] hears the room after a frame that changed
/// it.
class _ToastRoom extends SingleChildRenderObjectWidget {
  const _ToastRoom({
    required this.room,
    required this.controller,
    required this.keep,
    required this.onRoom,
    required super.child,
  });

  final double room;
  final ScrollController controller;
  final bool Function() keep;
  final ValueChanged<double> onRoom;

  @override
  _RenderToastRoom createRenderObject(BuildContext context) => _RenderToastRoom(room, controller, keep, onRoom);

  @override
  void updateRenderObject(BuildContext context, _RenderToastRoom renderObject) => renderObject
    ..room = room
    ..controller = controller
    ..keep = keep
    ..onRoom = onRoom;
}

class _RenderToastRoom extends RenderProxyBox {
  _RenderToastRoom(this._room, this.controller, this.keep, this.onRoom) : _applied = _room;

  double _room;
  set room(double value) {
    if (value == _room) return;
    _room = value;
    markNeedsLayout();
  }

  ScrollController controller;
  bool Function() keep;
  ValueChanged<double> onRoom;

  /// The room already taken into the scroll offset.
  double _applied;

  @override
  void performLayout() {
    final change = _room - _applied;
    if (change != 0) {
      _applied = _room;
      if (controller.positions.length == 1) {
        final position = controller.position;
        if (position.hasPixels && (position.pixels > 0 || keep())) {
          // the scroll view lays out after this: what shows stays where it is, and on the way back as far as the room
          // above the content reaches
          position.correctBy(change > 0 ? change : -math.min(position.pixels, -change));
        }
      }
      final room = _room;
      // a layout can't rebuild what it sits in: the page takes the room after this frame
      WidgetsBinding.instance.addPostFrameCallback((_) => onRoom(room));
    }
    super.performLayout();
  }
}

/// Tells [onHeight] its child's height after a frame in which the child laid out at a new height: a [SheenPage]'s
/// bottom bar, which may grow at any time, such as when its label takes a second line.
class _LaidOutHeight extends SingleChildRenderObjectWidget {
  const _LaidOutHeight({required this.onHeight, required super.child});

  final ValueChanged<double> onHeight;

  @override
  _RenderLaidOutHeight createRenderObject(BuildContext context) => _RenderLaidOutHeight(onHeight);

  @override
  void updateRenderObject(BuildContext context, _RenderLaidOutHeight renderObject) => renderObject.onHeight = onHeight;
}

class _RenderLaidOutHeight extends RenderProxyBox {
  _RenderLaidOutHeight(this.onHeight);

  ValueChanged<double> onHeight;

  /// The height last told.
  double? _told;

  @override
  void performLayout() {
    super.performLayout();
    final height = size.height;
    if (height == _told) return;
    _told = height;
    // a layout can't rebuild what it sits in: the page takes the height after this frame
    WidgetsBinding.instance.addPostFrameCallback((_) => onHeight(height));
  }
}

/// How much of the bottom of a scroll view a floating bar covers, such as [SheenPage]'s bottom bar. sheen's text fields
/// below it scroll themselves clear of the bar when they take focus and the keyboard comes up.
///
/// [SheenPage] provides one for its own bottom bar. Wrap your scroll view in one when you float a bar over it yourself.
///
/// {@category Layout}
class SheenBottomBarSpace extends InheritedWidget {
  /// Says that a bar [height] points tall floats over the bottom of [child].
  const SheenBottomBarSpace({super.key, required this.height, required super.child});

  /// The height a [SheenPage] bottom bar up to 72 points high takes with its margins: 16 under it and 12 over it. A
  /// page gives a taller bar its own height with the same margins.
  static const double bar = _barMargin + _barMinHeight + _barFade;

  /// The covered height, from the bottom of the scroll view.
  final double height;

  /// The covered height for widgets below [context]; 0 when there is no bar.
  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SheenBottomBarSpace>()?.height ?? 0;

  @override
  bool updateShouldNotify(SheenBottomBarSpace oldWidget) => oldWidget.height != height;
}

/// The letter spacing of a [SheenSectionLabel] in left-to-right text, in ems of its size, as sheen's web section
/// heads set it (`.06em`); right to left it is none.
const double _sectionLabelTracking = .06;

/// A small upper-case label over a group of rows, such as "PERSONAL DETAILS"; a header for screen readers.
///
/// Left to right its letters are spaced .06em apart, 0.78 at its 13 points. Right to left they are not, so joined
/// letters, as in Arabic, stay joined.
///
/// With an [actionLabel] it ends in a text link, such as "See all 18": in [SheenType.footnote]'s size and the regular
/// weight, at the end of the line, [SheenSpace.m] at least from the label.
///
/// {@category Layout}
class SheenSectionLabel extends StatelessWidget {
  /// A label showing [text] in capitals.
  const SheenSectionLabel(this.text, {super.key, this.top = 20, this.actionLabel, this.onAction});

  /// The label; it is shown in capitals.
  final String text;

  /// The space above the label.
  final double top;

  /// The label of a text link at the end, as written; no link when null.
  final String? actionLabel;

  /// Called by the link; null disables it.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    final style = t.type.footnote;
    final labelStyle = style.copyWith(
      color: t.colors.textSecondary,
      fontWeight: FontWeight.w600,
      letterSpacing: switch (Directionality.of(context)) {
        TextDirection.ltr => _sectionLabelTracking * style.fontSize!,
        // spaced letters would pull joined scripts, such as Arabic, apart
        TextDirection.rtl => 0,
      },
    );
    final label = Semantics(
      header: true,
      // inside a SheenSkeletonScope, a block as wide as the line
      child: SheenSkeletonBlock(
        fit: SheenSkeletonFit.width,
        child: Text(text.toUpperCase(), style: labelStyle),
      ),
    );
    final action = actionLabel;
    if (action == null) return Padding(padding: EdgeInsetsDirectional.fromSTEB(4, top, 4, 8), child: label);
    Widget link(EdgeInsetsGeometry padding) => SheenTextLink(
      label: action,
      onPressed: onAction,
      size: style.fontSize!,
      weight: SheenWeight.regular,
      padding: padding,
    );
    // the label keeps its words whole: while its longest word fits beside the link, they share the line; at the largest
    // text sizes, where it would not, the link goes under the label, at the end
    final linkWidth = SheenSpace.m + textWidths(context, action, style.copyWith(fontWeight: SheenWeight.regular)).line;
    return BesideOrUnder(
      start: Padding(padding: EdgeInsetsDirectional.fromSTEB(4, top, 0, 8), child: label),
      // The link's tap area takes in the space above and below the label, so it reaches SheenSpace.hit without moving
      // the line; a smaller [top] leaves the line a little lower instead. Under the label, its tap area starts where
      // the label's ends.
      end: link(EdgeInsetsDirectional.fromSTEB(SheenSpace.m, top, 0, 8)),
      needs: 4 + textWidths(context, text.toUpperCase(), labelStyle).longestWord + linkWidth,
      rest: BesideRest.start,
      gap: 0,
      stackGap: -8,
      baseline: TextBaseline.alphabetic,
    );
  }
}

/// A note under a group of rows: one or two lines of [SheenType.footnote] in the secondary text colour.
///
/// It keeps no room of its own, with no margin and no padding: its text starts flush
/// with the edges of the cards beside it, and the page sets the gap above it as between any two blocks, such as
/// [SheenSpace.l] (16) on a page.
///
/// {@category Layout}
class SheenSectionNote extends StatelessWidget {
  /// A note showing [text].
  const SheenSectionNote(this.text, {super.key});

  /// The note.
  final String text;

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    // inside a SheenSkeletonScope, a block as wide as its column and as tall as its lines
    return SheenSkeletonBlock(
      fit: SheenSkeletonFit.width,
      child: Text(text, style: t.type.footnote.copyWith(color: t.colors.textSecondary)),
    );
  }
}
