import 'package:flutter/widgets.dart';

/// The 4 pt spacing grid, and one half step, [ml].
///
/// {@category Foundation}
abstract final class SheenSpace {
  /// 4 pt.
  static const double xs = 4;

  /// 8 pt.
  static const double s = 8;

  /// 12 pt.
  static const double m = 12;

  /// 14 pt, the half step between [m] and [l]: the sides of dense surfaces, such as a tight card
  /// ([SheenCardInset.tight]) or a bar title capsule that fills its bar, and above and below a muted note
  /// ([SheenBannerFill.muted]). It is not in [values], which holds the grid.
  static const double ml = 14;

  /// 16 pt: the side inset of a phone screen.
  static const double l = 16;

  /// 20 pt.
  static const double xl = 20;

  /// 24 pt.
  static const double xxl = 24;

  /// 32 pt.
  static const double xxxl = 32;

  /// Every step of the grid, smallest first.
  static const List<double> values = [xs, s, m, l, xl, xxl, xxxl];

  /// The minimum touch target (44 pt, Apple's Human Interface Guidelines).
  static const double hit = 44;
}

/// Inner padding of the capsule buttons. Their heights come from a 48 pt minimum, so the vertical padding only keeps the
/// label off the edge at large text sizes.
///
/// {@category Foundation}
abstract final class SheenButtonInset {
  /// [SheenSecondaryButton]: 20 pt at the sides, 6 pt above and below.
  static const EdgeInsets secondary = EdgeInsets.symmetric(horizontal: SheenSpace.xl, vertical: 6);

  /// [SheenFloatingButton]: 18 pt at the sides, 6 pt above and below, a little tighter for a glass capsule over content.
  static const EdgeInsets floating = EdgeInsets.symmetric(horizontal: 18, vertical: 6);

  /// The action of a [SheenToast], and of a [SheenActionBanner] with [SheenBannerAction.button]: 16 pt at the sides,
  /// 6 pt above and below, on a 40 pt capsule.
  static const EdgeInsets toastAction = EdgeInsets.symmetric(horizontal: SheenSpace.l, vertical: 6);

  /// A [SheenButtonSize.small] primary or secondary button: 16 pt at the sides, 6 pt above and below.
  static const EdgeInsets small = EdgeInsets.symmetric(horizontal: SheenSpace.l, vertical: 6);
}

/// Inner padding of cards, for [SheenCard.padding].
///
/// {@category Foundation}
abstract final class SheenCardInset {
  /// A dense card, such as a row of faces over a button: [SheenSpace.ml] (14 pt) at the sides, [SheenSpace.m]
  /// (12 pt) above and below.
  static const EdgeInsets tight = EdgeInsets.symmetric(horizontal: SheenSpace.ml, vertical: SheenSpace.m);

  /// A plain card of text and controls: [SheenSpace.l] (16 pt) all round.
  static const EdgeInsets regular = EdgeInsets.all(SheenSpace.l);
}

/// Corner radii. Capsules use height / 2; a nested corner uses the outer radius minus the inset.
///
/// {@category Foundation}
abstract final class SheenRadius {
  /// Cards.
  static const double card = 24;

  /// Photos inside cards.
  static const double photo = 20;

  /// The top corners of sheets.
  static const double sheet = 38;

  /// Text fields.
  static const double field = 14;

  /// Grouped lists.
  static const double group = 20;

  /// A block that carries a message: a toast across the page (`SheenToastWidth.fill`) and a card in a list that says
  /// it is empty or failed to load, as sheen's web pages round both.
  static const double message = 18;

  /// A check box ([SheenCheck]).
  static const double check = 7;

  /// The glass bar at the bottom of a page ([SheenActionBar]).
  static const double actionBar = 36;
}

/// Sizes of small controls drawn by sheen itself.
///
/// {@category Foundation}
abstract final class SheenControlSize {
  /// The side of a check box ([SheenCheck]).
  static const double check = 24;

  /// The outline of an empty check box.
  static const double checkOutline = 2;

  /// The stroke of the tick in a ticked check box.
  static const double checkMark = 2.5;

  /// The space between [SheenActionBar]'s edge and its action button.
  static const double actionBarInset = 10;

  /// The height of a capsule button that stands beside others: a [SheenSecondaryButton], and a
  /// [SheenPrimaryVariant.satin] or [SheenPrimaryVariant.flat] primary button in a [SheenActionBar] or, as its
  /// `height`, in a [SheenButtonRow] or a [SheenConfirmSheetBody].
  static const double button = 48;

  /// The height of a [SheenButtonSize.small] primary or secondary button, such as Retry inside a block of text.
  static const double buttonSmall = 40;

  /// The height of a [SheenChipSize.regular] chip's capsule; the chip lays out in a box [SheenSpace.hit] high.
  static const double chip = 36;

  /// The height of a [SheenChipSize.small] chip's capsule.
  static const double chipSmall = 34;

  /// The side of a star in a [SheenStarInput]: 40 points, drawn in a tap area [SheenSpace.hit] square.
  static const double star = 40;
}

/// Widths for larger windows (tablets, desktop, the web).
///
/// On a phone, content keeps 16 pt sides; on a wider window it is centred at a readable width while photos, maps
/// and backgrounds still run edge to edge.
///
/// {@category Layout}
abstract final class SheenLayout {
  /// One column of content: lists, forms, long text.
  static const double readable = 720;

  /// Grids: cards two across, photo tiles.
  static const double wide = 1080;

  /// The widest a sheet grows.
  static const double sheet = 640;

  /// The side inset that centres content of at most [max] in a window [width] wide, never under [min].
  static double inset(double width, {double max = readable, double min = 16}) {
    final centred = (width - max) / 2;
    return centred > min ? centred : min;
  }

  /// From this width (a tablet, not Split View or Slide Over) use the wide layouts: the tab bar at the top, a list
  /// beside its detail, forms in a centred sheet.
  static const double splitMin = 700;

  /// Whether a window [width] wide takes the wide layouts ([splitMin]).
  static bool isWide(double width) => width >= splitMin;

  /// From this width (a tablet in landscape) a page keeps a side pane.
  static const double paneMin = 1000;

  /// Whether a window [width] wide keeps a side pane ([paneMin]).
  static bool hasSidePane(double width) => width >= paneMin;

  /// Cards across in a grid: two from [splitMin], else one.
  static int columns(double width) => width >= splitMin ? 2 : 1;

  /// Photo tiles across: four from [paneMin], three from [splitMin], else two.
  static int tiles(double width) => width >= paneMin ? 4 : (width >= splitMin ? 3 : 2);
}

/// `context.contentInset`: the side inset of a readable column in this window.
///
/// {@category Layout}
extension SheenLayoutContext on BuildContext {
  /// The side inset of a readable column in this window ([SheenLayout.inset]): 16 on a phone.
  double get contentInset => SheenLayout.inset(MediaQuery.sizeOf(this).width);
}
