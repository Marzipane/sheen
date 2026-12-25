import 'dart:math' as math;

import 'package:flutter/gestures.dart' show kTouchSlop;
// Flutter 3.47 deprecates this import for package:material_ui; sheen still supports 3.41, which has no material_ui.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import 'package:sheen/sheen.dart';

import '../foundation/material_bridge.dart';

/// A labelled text field: the label above, a 50-point field with 14-point corners; with an [error], a red ring and the
/// message under it. With [look] [SheenFieldLook.inset] the label sits inside the box, over the value. A focused field
/// draws no ring and no halo, in either look: the caret shows where the typing goes. A tap outside the field, with a
/// finger as with a mouse, lets go of its keyboard; a drag that scrolls keeps it, and a tap on the field's own box,
/// prefix or trailing button keeps the focus.
///
/// A fixed piece before the text, such as a country code, goes in [leading]. A password hides its text ([obscureText])
/// and can carry a show/hide button in [trailing]; a picker field
/// ([readOnly]) opens its picker through [onTap] and takes no typing.
/// ```dart
/// SheenTextField(
///   label: 'Email',
///   controller: email,
///   keyboardType: TextInputType.emailAddress,
///   autofillHints: const [AutofillHints.email],
///   error: emailError,
/// )
/// ```
/// It is built on Flutter's `TextField` and works under `MaterialApp`, `CupertinoApp` and `WidgetsApp`.
///
/// {@category Inputs}
class SheenTextField extends StatefulWidget {
  /// A text field labelled [label].
  const SheenTextField({
    super.key,
    required this.label,
    this.placeholder,
    this.controller,
    this.error,
    this.onChanged,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.textCapitalization = TextCapitalization.words,
    this.focusNode,
    this.enabled = true,
    this.inputFormatters,
    this.fill,
    this.obscureText = false,
    this.leading,
    this.textDirection,
    this.trailing,
    this.readOnly = false,
    this.onTap,
    this.onSubmitted,
    this.autocorrect = true,
    this.labelTrailing,
    this.hint,
    this.minLines,
    this.maxLines = 1,
    this.look = SheenFieldLook.above,
    this.errorLine = SheenErrorLine.under,
  }) : assert(minLines == null || minLines > 0),
       assert(maxLines == null || maxLines > 0),
       assert(minLines == null || maxLines == null || minLines <= maxLines);

  /// The field's label, above the box or, with [SheenFieldLook.inset], inside it.
  final String label;

  /// The hint shown while the field is empty.
  final String? placeholder;

  /// Holds the text; the field makes its own when null.
  final TextEditingController? controller;

  /// A line inside the box under the text, such as why the field is asked for ("For receipts and invoices."), in
  /// the secondary text colour. Unlike [placeholder] it stays while the field has text.
  final String? hint;

  /// An error message; it turns the ring red and, with [errorLine] [SheenErrorLine.under] (the default), shows under
  /// the field.
  final String? error;

  /// Whether the [error] message shows under the field ([SheenErrorLine.under], the default) or only turns the ring
  /// red ([SheenErrorLine.none]), for a screen that says why elsewhere, such as in an alert under the field.
  final SheenErrorLine errorLine;

  /// At the end of the label's line: a quiet note (Optional) or a small action (Clear).
  final Widget? labelTrailing;

  /// Called on every change.
  final ValueChanged<String>? onChanged;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// The keyboard's action button.
  final TextInputAction? textInputAction;

  /// What the system may autofill (see `AutofillHints`).
  final Iterable<String>? autofillHints;

  /// How the keyboard capitalises.
  final TextCapitalization textCapitalization;

  /// The field's focus node; the field makes its own when null.
  final FocusNode? focusNode;

  /// Whether the field takes input.
  final bool enabled;

  /// Formatters applied to typed text.
  final List<TextInputFormatter>? inputFormatters;

  /// The field colour; [SheenColors.surface] on the page and [SheenColors.surfaceMuted] inside a sheet ([SheenNested])
  /// when null.
  final Color? fill;

  /// Hides the text, for passwords.
  final bool obscureText;

  /// A fixed piece at the start of the field, before the text: a country code, a currency. It sits at the start edge,
  /// so it moves to the right in a right-to-left language.
  ///
  /// When it would leave the value less than four times the value's text size beside it (68 at the default size), as a
  /// long piece does at the largest text sizes or in a narrow field, it moves to a line of its own above the value, at
  /// the start edge and 8 over it, and wraps within the box if it is wider than the box. The value and [trailing] keep
  /// the line under it, the value taking its whole width less [trailing]. A piece that fits keeps its place beside the
  /// value.
  final Widget? leading;

  /// The direction of the text and [leading] inside the box, such as [TextDirection.ltr] for a phone number, an
  /// e-mail address or a code in a right-to-left language; the page's direction when null. The label keeps the
  /// page's direction.
  final TextDirection? textDirection;

  /// A button at the end of the field (show/hide password, clear).
  final Widget? trailing;

  /// Takes no typing; use [onTap] to open a picker.
  final bool readOnly;

  /// Called when the field is tapped.
  final VoidCallback? onTap;

  /// Called when the keyboard's action button is pressed.
  final ValueChanged<String>? onSubmitted;

  /// Whether the keyboard corrects spelling (always off for passwords).
  final bool autocorrect;

  /// The fewest lines the field shows, as on Flutter's `TextField`: `minLines: 3` with `maxLines: null` is a note
  /// that starts three lines tall and grows as the text wraps. Null leaves it to [maxLines].
  final int? minLines;

  /// The most lines the field shows before its text scrolls, as on Flutter's `TextField`; null lets it grow with its
  /// text. 1, the default, keeps the field one line. A field of several lines keeps 14 above and below its text, the
  /// room of a one-line field, and its keyboard's return key starts a new line unless [keyboardType] says otherwise.
  final int? maxLines;

  /// The label above the box ([SheenFieldLook.above], the default) or inside it ([SheenFieldLook.inset]).
  final SheenFieldLook look;

  @override
  State<SheenTextField> createState() => _SheenTextFieldState();
}

/// What a [SheenTextField] or a [SheenPasswordField] with an error shows besides its red ring.
///
/// {@category Inputs}
enum SheenErrorLine {
  /// The message under the field in the danger colour, 6 below the box; a screen reader hears it as it appears.
  under,

  /// The red ring alone, the field at its usual size, as sheen's web pages ring a field whose reason an alert under
  /// it gives, such as a [SheenActionBanner]. A screen reader still hears the error as it appears or changes, as with
  /// [under], and finds it after the field. The node around the field, which has its label, also has the error as its
  /// hint and, on the web, an invalid value; the text input inside it has neither.
  none,
}

/// Where a [SheenTextField] puts its label, and how its box looks.
///
/// {@category Inputs}
enum SheenFieldLook {
  /// The label above the box in 13-point footnote type, 6 over a box at least 50 high with 14-point corners: on the
  /// page ground a card with its shadow in light, in a sheet the muted surface, and a 1-point ring in the separator
  /// colour with a [SheenTextField.fill]; with an error, a red ring. Focus changes nothing on the box.
  above,

  /// The label inside the box, over the value, as sheen's web fields set it: one box with 10 above and below and 16 at
  /// the sides, 16-point corners, [SheenColors.surface] (or [SheenTextField.fill]) and a 1-point ring in
  /// [SheenColors.separator]. The label is 12.5-point semibold in the secondary text colour, 2 over the 17-point value,
  /// both at a 1.5 line height. Focused, the label takes the accent text colour, and the box keeps its ring, with no
  /// halo. With an error the ring is 2 points in [SheenColors.danger]. A tap anywhere on the box focuses the field.
  ///
  /// Inside a [SheenSkeletonScope] the box keeps its fill and ring. The label, the value and a [SheenTextField.hint]
  /// are blocks as wide as the box's text column at their lines' height, a [SheenTextField.leading] piece is a block
  /// of its own size, and a [SheenTextField.trailing] button stays hidden in its room.
  inset,
}

/// The space between a [SheenFieldLook.above] label and its box.
const double _aboveGap = 6;

/// The padding inside a [SheenFieldLook.inset] box.
const EdgeInsets _insetPadding = EdgeInsets.symmetric(horizontal: SheenSpace.l, vertical: 10);

/// The corner radius of a [SheenFieldLook.inset] box, and the space between its label and value.
const double _insetRadius = 16, _insetLabelGap = 2;

/// The size of a [SheenFieldLook.inset] label, and the line height of its label and value (sheen's web pages set 1.5).
const double _insetLabelSize = 12.5, _insetLineHeight = 1.5;

/// The ring of a [SheenFieldLook.inset] box, focused or not, and with an error.
const double _insetRing = 1, _insetErrorRing = 2;

class _SheenTextFieldState extends State<SheenTextField> {
  late FocusNode _focus = widget.focusNode ?? FocusNode();

  /// Where each pointer outside the field went down, until it lifts.
  final Map<int, Offset> _downsOutside = {};

  void _upOutside(PointerUpEvent up) {
    final down = _downsOutside.remove(up.pointer);
    if (down != null && (up.position - down).distance <= kTouchSlop) _focus.unfocus();
  }

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
  }

  @override
  void didUpdateWidget(SheenTextField old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      _focus.removeListener(_onFocus);
      if (old.focusNode == null) _focus.dispose();
      _focus = widget.focusNode ?? FocusNode();
      _focus.addListener(_onFocus);
    }
  }

  void _onFocus() => setState(() {});

  /// A tap on the box outside the value: focuses the field, as a tap on the value does, and tells [SheenTextField.onTap].
  void _tapBox() {
    _focus.requestFocus();
    widget.onTap?.call();
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocus);
    if (widget.focusNode == null) _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    final hasError = widget.error != null && widget.error!.isNotEmpty;
    final errorRing = t.isDark ? const Color(0xFFFF6B6B) : t.colors.danger;
    final errorText = t.isDark ? const Color(0xFFFF8A8A) : t.colors.danger;
    // the field looks like the surfaces beside it: on the page ground a white card (its shadow in light), in a sheet the
    // flat nested grey. Only an error draws a ring of its own: a text field never draws a focus ring
    final nested = SheenNested.of(context);
    final lines = widget.maxLines != 1 || (widget.minLines ?? 1) > 1;
    final enlarged = MediaQuery.textScalerOf(context).scale(1) > 1;
    final inset = widget.look == SheenFieldLook.inset;
    final valueStyle = inset ? t.type.body.copyWith(height: _insetLineHeight) : t.type.body;
    final label = inset
        ? t.type
              .sized(t.type.footnote, _insetLabelSize)
              .copyWith(
                fontWeight: SheenWeight.semibold,
                height: _insetLineHeight,
                color: _focus.hasFocus ? t.colors.accentText : t.colors.textSecondary,
              )
        : t.type.footnote.copyWith(color: t.colors.textSecondary);
    final labelLine = widget.labelTrailing == null
        ? Text(widget.label, style: label)
        : Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(child: Text(widget.label, style: label)),
              widget.labelTrailing!,
            ],
          );
    // inside a SheenSkeletonScope an inset box keeps its fill and ring: its label, value and hint are blocks as wide as
    // its text column at their lines' height, a leading piece is a block of its size, and a trailing button stays
    // hidden in its room
    final skeleton = SheenSkeletonScope.pulseOf(context) != null;
    Widget line(Widget child) => inset ? SheenSkeletonBlock(fit: SheenSkeletonFit.width, child: child) : child;
    Widget piece(Widget child) => inset ? SheenSkeletonBlock(child: child) : child;
    final trailing = widget.trailing;
    final value = _withHint(
      widget.hint,
      t,
      line,
      _directed(
        widget.textDirection,
        _ValueRow(
          minValue: _minValueEms * MediaQuery.textScalerOf(context).scale(valueStyle.fontSize!),
          leading: widget.leading == null ? null : piece(widget.leading!),
          trailing: trailing == null
              ? null
              : inset && skeleton
              ? Visibility.maintain(visible: false, child: trailing)
              : trailing,
          value: line(
            SheenMaterialBridge(
              child: TextField(
                // Flutter's 20 points around a focused field, plus any bar floating over the bottom
                scrollPadding: EdgeInsets.fromLTRB(
                  SheenSpace.xl,
                  SheenSpace.xl,
                  SheenSpace.xl,
                  SheenSpace.xl + SheenBottomBarSpace.of(context),
                ),
                keyboardAppearance: t.brightness,
                controller: widget.controller,
                textDirection: widget.textDirection,
                focusNode: _focus,
                enabled: widget.enabled,
                onChanged: widget.onChanged,
                onSubmitted: widget.onSubmitted,
                onTap: widget.onTap,
                // Flutter lets a phone's finger tap outside keep the keyboard; a number pad and a notes keyboard have no key
                // that closes them, so a tap outside does. Only a tap: the finger lifting near where it went down, so a
                // drag that scrolls the form keeps the keyboard up.
                onTapOutside: (down) => _downsOutside[down.pointer] = down.position,
                onTapUpOutside: _upOutside,
                readOnly: widget.readOnly,
                obscureText: widget.obscureText,
                minLines: widget.minLines,
                maxLines: widget.maxLines,
                autocorrect: widget.autocorrect && !widget.obscureText,
                enableSuggestions: !widget.obscureText,
                keyboardType: widget.keyboardType,
                textInputAction: widget.textInputAction,
                autofillHints: widget.autofillHints,
                textCapitalization: widget.textCapitalization,
                inputFormatters: widget.inputFormatters,
                cursorColor: t.colors.accentText,
                style: valueStyle.copyWith(color: t.colors.text),
                decoration: InputDecoration(
                  isCollapsed: true,
                  border: InputBorder.none,
                  // Flutter keeps the hint to the field's own lines, so on a one-line field, enlarged, a hint longer than
                  // the box ended in an ellipsis; enlarged it wraps whole and the box grows, at the usual size it keeps
                  // the field's lines. Enlarged, only an empty field keeps the hint's height: Flutter would otherwise
                  // hold the wrapped hint's lines open under a typed value
                  maintainHintSize: !enlarged,
                  hint: widget.placeholder == null
                      ? null
                      : Text(
                          widget.placeholder!,
                          style: valueStyle.copyWith(color: t.colors.textTertiary),
                          maxLines: enlarged ? null : widget.maxLines,
                          overflow: enlarged || widget.maxLines == null ? null : TextOverflow.ellipsis,
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final Widget shape;
    if (inset) {
      // the label sits in the box, so a tap on it, as on the value, is a tap on the field
      shape = GestureDetector(
        behavior: HitTestBehavior.translucent,
        excludeFromSemantics: true,
        onTap: widget.enabled ? _tapBox : null,
        // a DecoratedBox, not a Container: the ring lies over the padding, as an inset box-shadow does, so the box
        // keeps its size when an error thickens the ring
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: widget.fill ?? t.colors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(_insetRadius),
              side: hasError
                  ? BorderSide(color: t.colors.danger, width: _insetErrorRing)
                  : BorderSide(color: t.colors.separator, width: _insetRing),
            ),
          ),
          child: Padding(
            padding: _insetPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                line(labelLine),
                const SizedBox(height: _insetLabelGap),
                value,
              ],
            ),
          ),
        ),
      );
    } else {
      final ring = hasError
          ? BorderSide(color: errorRing, width: 1.5)
          : widget.fill != null
          ? BorderSide(color: t.colors.separator, width: 1)
          : BorderSide.none;
      // the box is taller than its value line, so a tap above or below the value, or on a leading prefix, is a tap on
      // the field, as in the inset box
      shape = GestureDetector(
        behavior: HitTestBehavior.translucent,
        excludeFromSemantics: true,
        onTap: widget.enabled ? _tapBox : null,
        child: Container(
          constraints: const BoxConstraints(minHeight: 50),
          padding: EdgeInsets.symmetric(
            horizontal: 14,
            vertical: lines
                ? _linesInset
                : widget.hint == null
                ? 0
                : SheenSpace.s,
          ),
          alignment: AlignmentDirectional.centerStart,
          decoration: ShapeDecoration(
            color: widget.fill ?? (nested ? t.colors.surfaceMuted : t.colors.surface),
            shadows: widget.fill != null || nested || t.isDark ? null : SheenCard.lightShadow,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(SheenRadius.field), side: ring),
          ),
          child: value,
        ),
      );
    }
    // the whole box, its prefix and its trailing button (a password's eye) included, counts as the field: a tap on any
    // of it keeps the keyboard, where outside it closes it
    final box = TextFieldTapRegion(child: shape);
    // with SheenErrorLine.none no message shows, so a live node with the error as its label says it: iOS and Android
    // announce a live node by its label alone, never by its hint. The node around the field, with its label, keeps the
    // error as its hint and an invalid value for a reader that comes back to it; the input's own node inside it has
    // neither. The node around is always there, empty without an error, so an error that comes while the reader types
    // keeps the field, its focus and its caret
    final ringOnly = hasError && widget.errorLine == SheenErrorLine.none && !skeleton;
    // inside a SheenSkeletonScope the above look's box is a block of its size, and the label above it and the error
    // are blocks as wide as the field; an inset box stays drawn with its lines in it. The field then takes no focus,
    // no taps and says nothing
    final field = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!inset) ...[
          SheenSkeletonBlock(fit: SheenSkeletonFit.width, child: labelLine),
          const SizedBox(height: _aboveGap),
        ],
        if (inset)
          IgnorePointer(
            ignoring: skeleton,
            child: ExcludeFocus(
              excluding: skeleton,
              child: ExcludeSemantics(excluding: skeleton, child: box),
            ),
          )
        else
          SheenSkeletonBlock(child: box),
        if (hasError && widget.errorLine == SheenErrorLine.under) ...[
          const SizedBox(height: 6),
          SheenSkeletonBlock(
            fit: SheenSkeletonFit.width,
            child: Semantics(
              liveRegion: true,
              child: Text(widget.error!, style: t.type.caption.copyWith(color: errorText)),
            ),
          ),
        ],
        if (ringOnly) _SaidError(widget.error!),
      ],
    );
    return Semantics(
      hint: ringOnly ? widget.error : null,
      validationResult: ringOnly ? SemanticsValidationResult.invalid : SemanticsValidationResult.none,
      child: field,
    );
  }
}

/// A field's [error] for screen readers alone: a live node a point high along the field's bottom edge that takes no
/// room, as a node with no height is left out of what a reader hears.
class _SaidError extends StatelessWidget {
  const _SaidError(this.error);

  final String error;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    height: 0,
    child: OverflowBox(
      minHeight: _saidHeight,
      maxHeight: _saidHeight,
      alignment: Alignment.bottomCenter,
      child: Semantics(container: true, liveRegion: true, label: error, child: const SizedBox.expand()),
    ),
  );
}

/// The height of a [_SaidError]'s node.
const double _saidHeight = 1;

/// The space above and below the text of a field of several lines: a one-line field's room around its line, so the
/// first line sits where a one-line field's does.
const double _linesInset = SheenSpace.ml;

/// A [SheenTextField.leading] piece moves above the value once the value would keep less than this many times its text
/// size beside it (68 at the default 17): room for six or seven letters of a proportional font, enough to read what
/// one types beside the caret. A country code or a currency beside a value at the default text size leaves it far more.
const double _minValueEms = 4;

/// The space between a [SheenTextField.leading] piece and the value: across, and down when the piece sits above it;
/// also between the value and a [SheenTextField.trailing] button.
const double _pieceGap = SheenSpace.s;

enum _ValueSlot { leading, value, trailing }

/// The leading piece, the value and the trailing button of a [SheenTextField], laid out by [_RenderValueRow].
class _ValueRow extends SlottedMultiChildRenderObjectWidget<_ValueSlot, RenderBox> {
  const _ValueRow({this.leading, required this.value, this.trailing, required this.minValue});

  final Widget? leading, trailing;
  final Widget value;

  /// The least width the value keeps beside the leading piece.
  final double minValue;

  @override
  Iterable<_ValueSlot> get slots => _ValueSlot.values;

  @override
  Widget? childForSlot(_ValueSlot slot) => switch (slot) {
    _ValueSlot.leading => leading,
    _ValueSlot.value => value,
    _ValueSlot.trailing => trailing,
  };

  @override
  _RenderValueRow createRenderObject(BuildContext context) => _RenderValueRow(minValue, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderValueRow renderObject) => renderObject
    ..minValue = minValue
    ..textDirection = Directionality.of(context);
}

/// Where a [_RenderValueRow] puts its parts, and the constraints it lays each out under.
typedef _ValueLayout = ({Size size, Map<_ValueSlot, (Offset, BoxConstraints)> parts});

/// The value row of a [SheenTextField]: the leading piece, the value and the trailing button, [_pieceGap] apart and
/// centred on the row, as a [Row] with the value [Expanded] lays them out. When the value would keep less than
/// [minValue] beside the leading piece, the piece moves to a line of its own above, at the start edge and [_pieceGap]
/// over the value, and wraps within the row if it is wider than the row; the value and the trailing button keep the
/// line under it, the value taking the row's width less the button.
class _RenderValueRow extends RenderBox with SlottedContainerRenderObjectMixin<_ValueSlot, RenderBox> {
  _RenderValueRow(this._minValue, this._textDirection);

  double _minValue;
  set minValue(double value) {
    if (value == _minValue) return;
    _minValue = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  RenderBox? get _leading => childForSlot(_ValueSlot.leading);
  RenderBox get _value => childForSlot(_ValueSlot.value)!;
  RenderBox? get _trailing => childForSlot(_ValueSlot.trailing);

  /// The width of the pieces and gaps beside the value on its line, added up in a [Row]'s order.
  double _beside({double? leading, double? trailing}) => [
    if (leading != null) ...[leading, _pieceGap],
    if (trailing != null) ...[_pieceGap, trailing],
  ].fold(0.0, (a, b) => a + b);

  /// Whether the leading piece, [leading] wide, leaves the value less than [_minValue] in a row [width] wide beside a
  /// trailing button [trailing] wide.
  bool _above(double width, double leading, double? trailing) =>
      _beside(leading: leading, trailing: trailing) + _minValue > width;

  _ValueLayout _layout(BoxConstraints constraints, ChildLayouter layoutChild) {
    assert(constraints.hasBoundedWidth, 'a SheenTextField needs a bounded width');
    final width = constraints.maxWidth;
    // as a Row lays out the pieces beside its Expanded value: at their own width
    final natural = BoxConstraints(maxHeight: constraints.maxHeight);
    final leading = _leading, trailing = _trailing;
    var leadConstraints = natural;
    var lead = leading == null ? null : layoutChild(leading, natural);
    final end = trailing == null ? null : layoutChild(trailing, natural);
    final above = lead != null && _above(width, lead.width, end?.width);
    // a piece wider than the row wraps within it
    if (above && lead.width > width) {
      leadConstraints = BoxConstraints(maxWidth: width, maxHeight: constraints.maxHeight);
      lead = layoutChild(leading!, leadConstraints);
    }
    final valueWidth = math.max(0.0, width - _beside(leading: above ? null : lead?.width, trailing: end?.width));
    final valueConstraints = BoxConstraints(
      minWidth: valueWidth,
      maxWidth: valueWidth,
      maxHeight: constraints.maxHeight,
    );
    final value = layoutChild(_value, valueConstraints);
    // the parts of the value's line in reading order
    final inLine = [
      if (lead != null && !above) (_ValueSlot.leading, lead, leadConstraints),
      (_ValueSlot.value, value, valueConstraints),
      if (end != null) (_ValueSlot.trailing, end, natural),
    ];
    final top = above ? lead!.height + _pieceGap : 0.0;
    final line = inLine.fold(0.0, (highest, part) => math.max(highest, part.$2.height));
    final size = constraints.constrain(Size(width, top + line));
    final lineHeight = size.height - top;
    final rtl = _textDirection == TextDirection.rtl;
    final parts = <_ValueSlot, (Offset, BoxConstraints)>{};
    // from the left, as a Row places them
    var x = 0.0;
    for (final (slot, box, childConstraints) in rtl ? inLine.reversed : inLine) {
      parts[slot] = (Offset(x, top + (lineHeight - box.height) / 2), childConstraints);
      x += box.width;
      x += _pieceGap;
    }
    if (lead != null && above) parts[_ValueSlot.leading] = (Offset(rtl ? width - lead.width : 0, 0), leadConstraints);
    return (size: size, parts: parts);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => _layout(constraints, ChildLayoutHelper.dryLayoutChild).size;

  @override
  void performLayout() {
    final layout = _layout(constraints, ChildLayoutHelper.layoutChild);
    size = layout.size;
    for (final MapEntry(key: slot, value: (offset, _)) in layout.parts.entries) {
      (childForSlot(slot)!.parentData! as BoxParentData).offset = offset;
    }
  }

  /// The highest baseline of the parts, as a [Row]'s.
  double? _highest(Iterable<double?> baselines) =>
      baselines.nonNulls.fold<double?>(null, (highest, b) => highest == null ? b : math.min(highest, b));

  @override
  double? computeDryBaseline(BoxConstraints constraints, TextBaseline baseline) => _highest([
    for (final MapEntry(key: slot, value: (offset, childConstraints)) in _layout(
      constraints,
      ChildLayoutHelper.dryLayoutChild,
    ).parts.entries)
      if (childForSlot(slot)!.getDryBaseline(childConstraints, baseline) case final distance?) distance + offset.dy,
  ]);

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) => _highest([
    for (final child in children)
      if (child.getDistanceToActualBaseline(baseline) case final distance?)
        distance + (child.parentData! as BoxParentData).offset.dy,
  ]);

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    // the leading piece can move above the value
    _leading?.getMinIntrinsicWidth(height) ?? 0,
    _value.getMinIntrinsicWidth(height) + _beside(trailing: _trailing?.getMinIntrinsicWidth(height)),
  );

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _value.getMaxIntrinsicWidth(height) +
      _beside(leading: _leading?.getMaxIntrinsicWidth(height), trailing: _trailing?.getMaxIntrinsicWidth(height));

  double _intrinsicHeight(double width, double Function(RenderBox child, double width) height) {
    final leading = _leading, trailing = _trailing;
    final lead = leading?.getMaxIntrinsicWidth(double.infinity);
    final end = trailing?.getMaxIntrinsicWidth(double.infinity);
    final above = lead != null && _above(width, lead, end);
    final value = height(_value, math.max(0, width - _beside(leading: above ? null : lead, trailing: end)));
    final line = math.max(value, trailing == null ? 0.0 : height(trailing, end!));
    if (leading == null) return line;
    if (above) return height(leading, math.min(lead, width)) + _pieceGap + line;
    return math.max(height(leading, lead!), line);
  }

  @override
  double computeMinIntrinsicHeight(double width) => _intrinsicHeight(width, (c, w) => c.getMinIntrinsicHeight(w));

  @override
  double computeMaxIntrinsicHeight(double width) => _intrinsicHeight(width, (c, w) => c.getMaxIntrinsicHeight(w));

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in children) {
      context.paintChild(child, offset + (child.parentData! as BoxParentData).offset);
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in children.toList().reversed) {
      final hit = result.addWithPaintOffset(
        offset: (child.parentData! as BoxParentData).offset,
        position: position,
        hitTest: (result, transformed) => child.hitTest(result, position: transformed),
      );
      if (hit) return true;
    }
    return false;
  }
}

/// [child] under [direction] when one is set, so the text and the prefix inside a field read that way.
Widget _directed(TextDirection? direction, Widget child) =>
    direction == null ? child : Directionality(textDirection: direction, child: child);

/// [field] with [hint] under it inside the box, in the page's direction, when one is set. [line] wraps the hint as it
/// wraps a line of the box inside a [SheenSkeletonScope].
Widget _withHint(String? hint, SheenThemeData t, Widget Function(Widget) line, Widget field) => hint == null
    ? field
    : Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          field,
          const SizedBox(height: SheenSpace.xs),
          line(Text(hint, style: t.type.footnote.copyWith(color: t.colors.textSecondary))),
        ],
      );
