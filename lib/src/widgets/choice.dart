// Flutter 3.47 deprecates this import for package:material_ui; sheen still supports 3.41, which has no material_ui.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import 'package:sheen/sheen.dart';

import '../foundation/material_bridge.dart';

/// One choice of a [SheenChoiceList] or a [SheenChoiceGroup]: its [value], how it reads, a short [tag] before it (a
/// currency's code), and an [icon] or a [leading] widget.
///
/// A choice that can't be picked for now, such as an address outside the area served or a session with no seat left,
/// is [enabled] false, with its [reason] in a few words.
///
/// {@category Selection}
@immutable
class SheenChoice<T> {
  /// A choice of [value] titled [title].
  const SheenChoice({
    required this.value,
    required this.title,
    this.detail,
    this.tag,
    this.icon,
    this.leading,
    this.enabled = true,
    this.reason,
  }) : assert(icon == null || leading == null, 'give icon or leading, not both');

  /// What picking the choice returns.
  final T value;

  /// The choice's name.
  final String title;

  /// A second line under the title.
  final String? detail;

  /// A short code before the title, such as "EUR". A [SheenChoiceList] shows it.
  final String? tag;

  /// A glyph ([SheenIcons]). A [SheenChoiceGroup] shows it on a 30-point tile before the title, as a [SheenListRow]
  /// draws it, or with [SheenChoiceLook.tiles] on a 44-point circle in the accent at 12 % over the title, the glyph
  /// 18 points in the accent text colour.
  final String? icon;

  /// A widget in the place of [icon], such as a person's [SheenAvatar]. A [SheenChoiceGroup] shows it as
  /// [SheenListRow.leading], or with [SheenChoiceLook.tiles] centred in a square [SheenChoiceGroup.tileLeadingSize]
  /// across over the title: give a [SheenAvatar] that size.
  final Widget? leading;

  /// Whether the choice can be picked; true, the default. A choice that can't is drawn at [SheenOpacity.disabled], as
  /// a [SheenDisabled] draws its child, never shows the check or the current card's ring, takes no tap, and a screen
  /// reader hears it as disabled. Its [reason] says why.
  final bool enabled;

  /// Why the choice can't be picked for now, such as "Not covered yet": the line under the title in place of
  /// [detail], and what a screen reader hears after the title, while [enabled] is false. A choice that can be picked
  /// doesn't show it. Null keeps [detail] under the title of a choice that can't be picked too.
  final String? reason;
}

/// The line under a choice's title: its [SheenChoice.reason] while it can't be picked, else its [SheenChoice.detail].
String? _lineOf<T>(SheenChoice<T> c) => c.enabled ? c.detail : c.reason ?? c.detail;

/// What a screen reader hears for a choice: its title, then the line under it.
String _labelOf<T>(SheenChoice<T> c) => [c.title, ?_lineOf(c)].join(', ');

/// A row after the choices of a [SheenChoiceGroup], in the same card, that does something rather than pick a value,
/// such as "Add a new address" or "See all 8". The group draws it as it draws a choice's row, its [icon] or [leading]
/// at the start and its title in bold, and ends it with a chevron where a choice has its check. A tap calls [onTap],
/// not the group's [SheenChoiceGroup.onPick].
///
/// {@category Selection}
@immutable
class SheenChoiceAction {
  /// An action titled [title] that calls [onTap].
  const SheenChoiceAction({required this.title, required this.onTap, this.detail, this.icon, this.leading})
    : assert(icon == null || leading == null, 'give icon or leading, not both');

  /// What the action does, such as "Add a new address".
  final String title;

  /// A second line under the title.
  final String? detail;

  /// A glyph ([SheenIcons]) on a 30-point tile before the title, such as [SheenIcons.plus], as a choice's row draws
  /// its [SheenChoice.icon].
  final String? icon;

  /// A widget in the place of [icon], shown as [SheenListRow.leading].
  final Widget? leading;

  /// Called on a tap.
  final VoidCallback onTap;
}

/// How a [SheenChoiceGroup] draws its choices.
///
/// {@category Selection}
enum SheenChoiceLook {
  /// One grouped card with a row per choice and a check on the current one.
  list,

  /// Cards side by side, three across, each with a round mark at its top start that fills when it is the current
  /// one: for a few choices that each show a face or a glyph, such as who does a job.
  tiles,
}

/// The cards a [SheenChoiceLook.tiles] group sets across, at most, and the space between them, across and down.
const int _tilesAcross = 3;
const double _tileGap = SheenSpace.s;

/// The narrowest a tile gets before the group sets fewer across: six times the 17-point body text, at the text scale.
const double _tileMinEms = 6, _tileEm = 17;

/// How far past the line the cards' narrowest widths may reach and still fit: a hundredth of a point, for the
/// rounding of fractional widths.
const double _fitSlack = .01;

/// The room inside a tile: 14 above, 8 at the sides and 12 below, and 4 between its leading, title and detail.
const EdgeInsets _tilePadding = EdgeInsets.fromLTRB(SheenSpace.s, 14, SheenSpace.s, SheenSpace.m);
const double _tileItemGap = SheenSpace.xs;

/// A tile's ring: 1 point in the separator colour, 2 in the accent text colour on the current one, whose card takes
/// 6 % of the accent over its ground.
const double _tileRing = 1, _tileRingOn = 2, _tileTint = .06;

/// A tile's title: 15 points, bold, on lines 1.5 high.
const double _tileTitle = 15, _tileTitleLine = 1.5;

/// A tile's round mark: 20 across, 10 in from the top and the start, a 2-point ring in the tertiary text colour, or a
/// 6-point ring in the accent text colour on the current one.
const double _mark = 20, _markInset = 10, _markRing = 2, _markRingOn = 6;

/// A tile's glyph circle: the accent at 12 %, and the glyph's size.
const double _iconTint = .12, _iconGlyph = 18;

/// The check on the current choice of a [SheenChoiceList] and a [SheenChoiceGroup]: 18 points in the accent text
/// colour.
Widget _check(SheenThemeData t) => SheenIcon(SheenIcons.check, size: 18, stroke: 2.4, color: t.colors.accentText);

/// The choices as one grouped card in a page's own flow, as a settings list holds them, with a check on the
/// [current] one: one [SheenListRow] per choice with its [SheenChoice.icon] on a 30-point tile, its title in bold and
/// its detail under it. The rows take [SheenRowDensity.medium]'s room: at least 52 high, 54 with a tile, 12 above and
/// below and 16 at the sides, with 12 between the tile, the text and the check. The check, 18 points in the accent
/// text colour, sits at the end, and the other rows keep its room.
///
/// Unlike [SheenChoiceList] it neither scrolls nor filters: it is as tall as its rows, so a page's scroll holds it
/// with the rest of the page. A screen reader hears a radio group: each row checked or not, one of a group.
///
/// [color] sets the card's ground, such as [SheenColors.sheet] for a sort list that sits on a sheet's own ground with
/// hairlines between its rows, as sheen's web filter sheets draw it.
///
/// A choice that can't be picked ([SheenChoice.enabled] false) shows its [SheenChoice.reason] under its title, takes
/// no tap and shows no check, and leaves no room for one, as a disabled radio hides its check on sheen's web pages. It
/// and the hairline above it are drawn at [SheenOpacity.disabled], as a [SheenDisabled] row is, and a screen reader
/// hears it as a disabled radio button. [actions] end the card with rows that do something rather than pick a value,
/// such as "Add a new address": each is drawn as a choice's row is, with a chevron in the check's place, and is a
/// button of its own to a screen reader.
///
/// That is [SheenChoiceLook.list], the default. With [look] [SheenChoiceLook.tiles] each choice is a card of its own,
/// three across with 8 between them, across and down, and fewer across once a card would be narrower than six times
/// the 17-point body text at the text scale. The cards of a line are as tall as the tallest. A card has 20-point
/// corners on the group's ground, a 1-point ring in the separator colour, and 14 above, 8 at the sides and 12 below
/// its content: centred, with 4 between them, its [SheenChoice.leading] or [SheenChoice.icon] in a square
/// [tileLeadingSize] across, its title in 15-point bold on lines 1.5 high and its detail under it in
/// [SheenType.caption] in the secondary text colour. A round mark 20 across sits 10 in from its top and start, with a
/// 2-point ring in the tertiary text colour. The current card takes a 2-point ring in the accent text colour and 6 %
/// of the accent over its ground, and its mark a 6-point ring in the accent text colour. In right-to-left text the
/// cards run from the right and the mark sits at the top right. A card that can't be picked is drawn at
/// [SheenOpacity.disabled] with its mark empty and its [SheenChoice.reason] under the title. [actions] are for the
/// list look only.
///
/// Inside a [SheenSkeletonScope] the rows (or the cards) are skeletons with no check, the cards keep their ground,
/// ring and empty mark, a glyph circle is a round block and the title and detail are blocks of their own size; a
/// choice that can't be picked is drawn as the others are. The group takes no taps and says nothing.
///
/// ```dart
/// SheenChoiceGroup<String>(
///   current: method,
///   choices: const [
///     SheenChoice(value: 'card', title: 'Card', icon: SheenIcons.card),
///     SheenChoice(value: 'wallet', title: 'Wallet', icon: SheenIcons.wallet),
///   ],
///   onPick: (v) => setState(() => method = v),
/// )
/// ```
///
/// {@category Selection}
class SheenChoiceGroup<T> extends StatelessWidget {
  /// A group of [choices] with [current] checked.
  const SheenChoiceGroup({
    super.key,
    required this.choices,
    required this.onPick,
    this.current,
    this.color,
    this.look = SheenChoiceLook.list,
    this.actions = const [],
    this.shadow = SheenCardShadow.soft,
  });

  /// The side of the square a [SheenChoiceLook.tiles] card sets its [SheenChoice.leading] or [SheenChoice.icon] in:
  /// 44 points. Give a [SheenAvatar] this size.
  static const double tileLeadingSize = 44;

  /// The choices, in the order to show them.
  final List<SheenChoice<T>> choices;

  /// The current value, checked; nothing is checked when null.
  final T? current;

  /// Called with the tapped choice's value.
  final ValueChanged<T> onPick;

  /// The group's ground, handed to its [SheenListGroup.color], or each card's with [SheenChoiceLook.tiles]. When
  /// null, the default, the group keeps the card's own: [SheenColors.surface] on a page and
  /// [SheenColors.surfaceMuted] inside a sheet ([SheenNested]).
  final Color? color;

  /// How the group draws its choices: rows in one card ([SheenChoiceLook.list], the default) or cards side by side
  /// ([SheenChoiceLook.tiles]).
  final SheenChoiceLook look;

  /// Rows after the choices, in the same card, that do something rather than pick a value, such as "Add a new
  /// address"; none by default. [SheenChoiceLook.list] only.
  final List<SheenChoiceAction> actions;

  /// The shadow of the list's card in the light theme, handed to its [SheenListGroup.shadow]: the card's soft shadow
  /// (the default), or [SheenCardShadow.none] for a flat list, as sheen's web pages set a list of choices.
  /// [SheenChoiceLook.list] only: the tiles keep their own look.
  final SheenCardShadow shadow;

  @override
  Widget build(BuildContext context) {
    assert(look == SheenChoiceLook.list || actions.isEmpty, 'only the list look draws actions');
    // inside a SheenSkeletonScope the rows are skeletons with no check, and the group says nothing
    final skeleton = SheenSkeletonScope.pulseOf(context) != null;
    return ExcludeSemantics(
      excluding: skeleton,
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        role: SemanticsRole.radioGroup,
        child: switch (look) {
          SheenChoiceLook.list => _list(context),
          SheenChoiceLook.tiles => IgnorePointer(ignoring: skeleton, child: _tiles(context)),
        },
      ),
    );
  }

  /// The value drawn as current: none inside a [SheenSkeletonScope], where no row or card shows a check.
  T? _shownCurrent(BuildContext context) => SheenSkeletonScope.pulseOf(context) == null ? current : null;

  Widget _list(BuildContext context) {
    final t = context.sheen;
    final shown = _shownCurrent(context);
    // a skeleton draws a choice that can't be picked as it draws the others
    final skeleton = SheenSkeletonScope.pulseOf(context) != null;
    return SheenListGroup(
      color: color,
      shadow: shadow,
      children: [
        for (final c in choices)
          if (c.enabled || skeleton)
            // one node per row: its label, its tap and its radio state
            MergeSemantics(
              child: Semantics(
                inMutuallyExclusiveGroup: true,
                checked: c.value == current,
                child: SheenListRow(
                  title: c.title,
                  subtitle: c.detail,
                  icon: c.icon,
                  leading: c.leading,
                  titleWeight: SheenWeight.bold,
                  density: SheenRowDensity.medium,
                  trailing: Visibility.maintain(visible: shown != null && c.value == shown, child: _check(t)),
                  // at the largest text the check goes under the words rather than breaking a word beside it
                  trailingWrap: SheenTrailingWrap.wrap,
                  onTap: () => onPick(c.value),
                ),
              ),
            )
          else
            // dimmed with the hairline above it, no tap and no check, and no room kept for one; one node that a
            // screen reader hears as a disabled radio button, its reason after its title
            SheenDisabled(
              child: MergeSemantics(
                child: Semantics(
                  inMutuallyExclusiveGroup: true,
                  checked: false,
                  enabled: false,
                  label: _labelOf(c),
                  child: ExcludeSemantics(
                    child: SheenListRow(
                      title: c.title,
                      subtitle: _lineOf(c),
                      icon: c.icon,
                      leading: c.leading,
                      titleWeight: SheenWeight.bold,
                      density: SheenRowDensity.medium,
                    ),
                  ),
                ),
              ),
            ),
        for (final a in actions)
          // a button of its own, with a chevron where a choice has its check
          SheenListRow(
            title: a.title,
            subtitle: a.detail,
            icon: a.icon,
            leading: a.leading,
            titleWeight: SheenWeight.bold,
            density: SheenRowDensity.medium,
            onTap: a.onTap,
          ),
      ],
    );
  }

  Widget _tiles(BuildContext context) {
    final t = context.sheen;
    final ground = color ?? (SheenNested.of(context) ? t.colors.surfaceMuted : t.colors.surface);
    final em = MediaQuery.textScalerOf(context).scale(_tileEm);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        // three across, fewer once a card would be narrower than six times the body text: the most cards, at most
        // three, whose narrowest widths and gaps fit the line. Adding up, rather than dividing and rounding down, keeps
        // a line that holds three exactly at three (a division can land a hair under 3)
        final narrowest = _tileMinEms * em;
        var across = _tilesAcross;
        while (across > 1 && across * narrowest + (across - 1) * _tileGap > width + _fitSlack) {
          across--;
        }
        final lines = [
          for (var start = 0; start < choices.length; start += across)
            // the cards of a line as tall as the tallest; an empty cell keeps its width
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < across; i++) ...[
                    if (i > 0) const SizedBox(width: _tileGap),
                    Expanded(
                      child: start + i < choices.length ? _tile(context, start + i, ground) : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
        ];
        // as tall as its lines of cards, in a box of any height
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < lines.length; i++) ...[if (i > 0) const SizedBox(height: _tileGap), lines[i]],
          ],
        );
      },
    );
  }

  Widget _tile(BuildContext context, int index, Color ground) {
    final t = context.sheen;
    final c = choices[index];
    final shown = _shownCurrent(context);
    // a skeleton draws a card that can't be picked as it draws the others; live, such a card is never the current one
    final off = !c.enabled && SheenSkeletonScope.pulseOf(context) == null;
    final on = !off && shown != null && c.value == shown;
    final visual =
        c.leading ??
        switch (c.icon) {
          final icon? => SheenSkeletonBlock(
            shape: const CircleBorder(),
            child: DecoratedBox(
              decoration: ShapeDecoration(
                shape: const CircleBorder(),
                color: t.colors.accent.withValues(alpha: _iconTint),
              ),
              child: SizedBox.square(
                dimension: tileLeadingSize,
                child: Center(
                  child: SheenIcon(icon, size: _iconGlyph, color: t.colors.accentText),
                ),
              ),
            ),
          ),
          null => null,
        };
    final lines = <Widget>[
      if (visual != null)
        SizedBox.square(
          dimension: tileLeadingSize,
          child: Center(child: visual),
        ),
      SheenSkeletonBlock(
        child: Text(
          c.title,
          textAlign: TextAlign.center,
          style: t.type
              .sized(t.type.subhead, _tileTitle)
              .copyWith(fontWeight: SheenWeight.bold, height: _tileTitleLine, color: t.colors.text),
        ),
      ),
      if ((off ? _lineOf(c) : c.detail) case final detail?)
        SheenSkeletonBlock(
          child: Text(
            detail,
            textAlign: TextAlign.center,
            style: t.type.caption.copyWith(color: t.colors.textSecondary),
          ),
        ),
    ];
    // one node per card: its label, its tap and its radio state. The card's ground takes the taps; the content over it
    // only draws, so the cards of a line stretch to one height whatever their content
    final card = MergeSemantics(
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        checked: on,
        child: Stack(
          alignment: AlignmentDirectional.topCenter,
          children: [
            Positioned.fill(
              child: SheenPressable(
                onTap: () => onPick(c.value),
                pressedScale: 1,
                minSize: 0,
                semanticLabel: off ? _labelOf(c) : [c.title, ?c.detail].join(', '),
                child: SizedBox.expand(
                  child: DecoratedBox(
                    key: ValueKey('sheen-choice-tile-$index'),
                    decoration: ShapeDecoration(
                      color: on ? Color.alphaBlend(t.colors.accent.withValues(alpha: _tileTint), ground) : ground,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(SheenRadius.group),
                        side: on
                            ? BorderSide(color: t.colors.accentText, width: _tileRingOn)
                            : BorderSide(color: t.colors.separator, width: _tileRing),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              top: _markInset,
              start: _markInset,
              child: IgnorePointer(
                child: SizedBox.square(
                  key: const ValueKey('sheen-choice-tile-mark'),
                  dimension: _mark,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      shape: CircleBorder(
                        side: on
                            ? BorderSide(color: t.colors.accentText, width: _markRingOn)
                            : BorderSide(color: t.colors.textTertiary, width: _markRing),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            IgnorePointer(
              child: ExcludeSemantics(
                child: Padding(
                  padding: _tilePadding,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < lines.length; i++) ...[
                        if (i > 0) const SizedBox(height: _tileItemGap),
                        lines[i],
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    // dimmed, with no tap, and read as disabled
    return off ? SheenDisabled(child: card) : card;
  }
}

/// Opens a sheet with a [SheenChoiceList] and returns the picked value, or null when the sheet is closed.
///
/// Use it for languages, currencies, countries, sort orders: any single choice from a list. Long lists get a filter
/// field; [suggested] values come first under [suggestedLabel], the whole list under [allLabel], and [note] closes the
/// list. Set [useRootNavigator] from inside a nested navigator, as for [showSheenSheet].
///
/// ```dart
/// final code = await showSheenChoiceSheet<String>(
///   context,
///   title: 'Currency',
///   current: 'EUR',
///   choices: [for (final c in currencies) SheenChoice(value: c.code, title: c.name, tag: c.code)],
/// );
/// ```
///
/// {@category Selection}
Future<T?> showSheenChoiceSheet<T>(
  BuildContext context, {
  required String title,
  required List<SheenChoice<T>> choices,
  T? current,
  List<T> suggested = const [],
  String? suggestedLabel,
  String? allLabel,
  String? note,
  bool useRootNavigator = false,
}) => showSheenCustomSheet<T>(
  context: context,
  useRootNavigator: useRootNavigator,
  builder: (sheetContext, scroll) => SheenSheetBody(
    title: title,
    onCancel: () => Navigator.of(sheetContext).pop(),
    child: SheenChoiceList<T>(
      choices: choices,
      current: current,
      suggested: suggested,
      suggestedLabel: suggestedLabel,
      allLabel: allLabel,
      note: note,
      scroll: scroll,
      onPick: (v) => Navigator.of(sheetContext).pop(v),
    ),
  ),
);

/// A list of choices with the current one ticked, as [showSheenChoiceSheet] shows it; usable on its own in a page.
///
/// A list longer than [filterFrom] gets a filter field that matches the title, the detail or the tag. While nothing
/// is typed, [suggested] values come first under [suggestedLabel], then the whole list under [allLabel], then [note].
///
/// A choice that can't be picked ([SheenChoice.enabled] false) is drawn at [SheenOpacity.disabled] with its
/// [SheenChoice.reason] under its title, takes no tap and is never ticked, and a screen reader hears it as disabled.
///
/// {@category Selection}
class SheenChoiceList<T> extends StatefulWidget {
  /// A list of [choices].
  const SheenChoiceList({
    super.key,
    required this.choices,
    required this.onPick,
    this.current,
    this.scroll,
    this.suggested = const [],
    this.suggestedLabel,
    this.allLabel,
    this.note,
    this.filterHint,
  });

  /// The choices, in the order to show them.
  final List<SheenChoice<T>> choices;

  /// The current value, ticked.
  final T? current;

  /// Values shown first while nothing is typed, such as the current and the recently picked ones.
  final List<T> suggested;

  /// The heading over [suggested].
  final String? suggestedLabel;

  /// The heading over the whole list when there are suggestions.
  final String? allLabel;

  /// A line after the list.
  final String? note;

  /// The filter field's hint; [SheenStrings.search] when null.
  final String? filterHint;

  /// Called with the tapped choice's value.
  final ValueChanged<T> onPick;

  /// The list's scroll controller (a sheet's, inside [showSheenCustomSheet]).
  final ScrollController? scroll;

  /// A list longer than this gets the filter field.
  static const int filterFrom = 12;

  /// The choices whose title, detail or tag contains [query], case aside.
  static List<SheenChoice<T>> filter<T>(List<SheenChoice<T>> all, String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return all;
    return [
      for (final c in all)
        if ([c.title, c.detail, c.tag].whereType<String>().any((s) => s.toLowerCase().contains(q))) c,
    ];
  }

  @override
  State<SheenChoiceList<T>> createState() => _SheenChoiceListState<T>();
}

/// A [SheenChoiceList] row: at least 50 high, with 20 at the sides and 8 above and below.
const double _listRowHeight = 50;
const EdgeInsets _listRowPadding = EdgeInsets.symmetric(horizontal: SheenSpace.xl, vertical: SheenSpace.s);

/// A [SheenChoiceList] row's tag: a column 44 wide, in 13-point semibold, 8 before the title.
const double _tagWidth = 44, _tagSize = 13;

class _SheenChoiceListState<T> extends State<SheenChoiceList<T>> {
  final TextEditingController _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    final strings = SheenStrings.of(context);
    final w = widget;
    final typed = _query.text.trim().isNotEmpty;
    final shown = SheenChoiceList.filter(w.choices, _query.text);
    final first = typed
        ? <SheenChoice<T>>[]
        : [
            for (final v in w.suggested)
              for (final c in w.choices.where((c) => c.value == v).take(1)) c,
          ];
    // one flat list of headings, rows and the note: the suggestions, then everything, while nothing is typed
    final items = <Object>[
      if (first.isNotEmpty) ...[
        if (w.suggestedLabel != null) _Heading(w.suggestedLabel!),
        ...first,
        if (w.allLabel != null) _Heading(w.allLabel!),
      ],
      ...shown,
      if (w.note != null && !typed) _Note(w.note!),
    ];
    return Column(
      children: [
        if (w.choices.length > SheenChoiceList.filterFrom)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: Container(
              height: 40,
              padding: EdgeInsetsDirectional.only(start: 12, end: _query.text.isEmpty ? 12 : 2),
              decoration: BoxDecoration(color: t.colors.surfaceMuted, borderRadius: BorderRadius.circular(12)),
              child: Row(
                children: [
                  SheenIcon(SheenIcons.search, size: 18, stroke: 2.2, color: t.colors.textSecondary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SheenMaterialBridge(
                      child: TextField(
                        controller: _query,
                        onChanged: (_) => setState(() {}),
                        autocorrect: false,
                        textInputAction: TextInputAction.search,
                        keyboardAppearance: t.brightness,
                        cursorColor: t.colors.accentText,
                        style: t.type.body.copyWith(color: t.colors.text),
                        decoration: InputDecoration(
                          isCollapsed: true,
                          border: InputBorder.none,
                          hintText: w.filterHint ?? strings.search,
                          hintStyle: t.type.body.copyWith(color: t.colors.textTertiary),
                        ),
                      ),
                    ),
                  ),
                  // a clear button once there is text; the keyboard stays
                  if (_query.text.isNotEmpty)
                    SheenPressable(
                      onTap: () => setState(_query.clear),
                      semanticLabel: strings.clear,
                      minSize: 40,
                      child: SizedBox.square(
                        dimension: 36,
                        child: Center(
                          child: SheenIcon(SheenIcons.xCircle, size: 18, stroke: 2, color: t.colors.textTertiary),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        Expanded(
          child: ListView.builder(
            controller: w.scroll,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 16),
            itemCount: items.length,
            itemBuilder: (context, i) {
              final item = items[i];
              if (item is _Heading) {
                return Padding(
                  padding: EdgeInsets.fromLTRB(20, i == 0 ? 4 : 18, 20, 6),
                  child: Semantics(
                    header: true,
                    child: Text(
                      item.text,
                      style: t.type.footnote.copyWith(color: t.colors.textSecondary, fontWeight: FontWeight.w600),
                    ),
                  ),
                );
              }
              if (item is _Note) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Text(item.text, style: t.type.footnote.copyWith(color: t.colors.textSecondary)),
                );
              }
              final c = item as SheenChoice<T>;
              // a choice that can't be picked is never ticked
              final on = c.enabled && c.value == w.current;
              final line = _lineOf(c);
              final row = SheenPressable(
                pressedScale: 1,
                selected: on,
                semanticLabel: _labelOf(c),
                onTap: () => w.onPick(c.value),
                // the row says its label once: the texts in it stay quiet
                child: ExcludeSemantics(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: _listRowHeight),
                    child: Padding(
                      padding: _listRowPadding,
                      child: Row(
                        children: [
                          if (c.tag != null) ...[
                            SizedBox(
                              width: _tagWidth,
                              child: Text(
                                c.tag!,
                                style: t.type
                                    .sized(t.type.footnote, _tagSize)
                                    .copyWith(color: t.colors.textSecondary, fontWeight: SheenWeight.semibold),
                              ),
                            ),
                            const SizedBox(width: SheenSpace.s),
                          ],
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(c.title, style: t.type.body.copyWith(color: t.colors.text)),
                                if (line != null)
                                  Text(line, style: t.type.footnote.copyWith(color: t.colors.textSecondary)),
                              ],
                            ),
                          ),
                          if (on) _check(t),
                        ],
                      ),
                    ),
                  ),
                ),
              );
              // dimmed, with no tap, and read as disabled
              return c.enabled ? row : SheenDisabled(child: row);
            },
          ),
        ),
      ],
    );
  }
}

class _Heading {
  const _Heading(this.text);
  final String text;
}

class _Note {
  const _Note(this.text);
  final String text;
}

/// A pull-down link: a short label in the accent colour with a chevron, such as "USD ▾" next to a list of prices, that
/// opens a choice (usually [showSheenChoiceSheet]). A 44-point target.
///
/// Give it a [semanticLabel] that says what it changes, such as "Prices in USD. Change the currency".
///
/// {@category Selection}
class SheenPullDownLink extends StatelessWidget {
  /// A link showing [label].
  const SheenPullDownLink({super.key, required this.label, required this.onTap, this.semanticLabel});

  /// The current value, short.
  final String label;

  /// Called on a tap.
  final VoidCallback onTap;

  /// What a screen reader says; [label] when null.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    return SheenPressable(
      onTap: onTap,
      minSize: 44,
      semanticLabel: semanticLabel ?? label,
      child: ExcludeSemantics(
        child: SizedBox(
          height: 44,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 6, end: 2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: t.type.footnote.copyWith(color: t.colors.accentText, fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 3),
                SheenIcon(SheenIcons.chevronDown, size: 13, stroke: 2.4, color: t.colors.accentText),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
