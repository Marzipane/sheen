// Flutter 3.47 deprecates this import for package:material_ui; sheen still supports 3.41, which has no material_ui.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:sheen/sheen.dart';

import '../foundation/material_bridge.dart';

/// A labelled text field: the label above, a 50-point field with 14-point corners and a hairline ring; focused, a
/// 2-point accent ring; with an [error], a red ring and the message under it. With [look] [SheenFieldLook.inset] the
/// label sits inside the box, over the value.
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

  /// An error message; it turns the ring red and shows under the field.
  final String? error;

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

/// Where a [SheenTextField] puts its label, and how its box looks.
///
/// {@category Inputs}
enum SheenFieldLook {
  /// The label above the box in 13-point footnote type, 6 over a box at least 50 high with 14-point corners: on the
  /// page ground a card with its shadow in light, in a sheet the muted surface; focused, a 2-point ring in the accent
  /// text colour; with an error, a red ring.
  above,

  /// The label inside the box, over the value, as sheen's web fields set it: one box with 10 above and below and 16 at
  /// the sides, 16-point corners, [SheenColors.surface] (or [SheenTextField.fill]) and a 1-point ring in
  /// [SheenColors.separator]. The label is 12.5-point semibold in the secondary text colour, 2 over the 17-point value,
  /// both at a 1.5 line height. Focused, the ring is 1.5 points in the accent text colour with a 4-point halo of the
  /// accent at 24 % around the box, and the label takes the accent text colour. With an error the ring is 2 points in
  /// [SheenColors.danger], with no halo. A tap anywhere on the box focuses the field.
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

/// The ring of a [SheenFieldLook.inset] box at rest, focused and with an error.
const double _insetRing = 1, _insetFocusRing = 1.5, _insetErrorRing = 2;

/// The halo around a focused [SheenFieldLook.inset] box, and how much of the accent it takes.
const double _halo = 4, _haloAlpha = .24;

class _SheenTextFieldState extends State<SheenTextField> {
  late FocusNode _focus = widget.focusNode ?? FocusNode();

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

  /// A tap on an inset box outside the value: focuses the field, as a tap on the value does, and tells [SheenTextField.onTap].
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
    // at rest the field looks like the surfaces beside it: on the page ground a white card (its shadow in light), in a
    // sheet the flat nested grey; focus and errors draw a ring
    final nested = SheenNested.of(context);
    final lines = widget.maxLines != 1 || (widget.minLines ?? 1) > 1;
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
        Row(
          children: [
            if (widget.leading != null) ...[piece(widget.leading!), const SizedBox(width: SheenSpace.s)],
            Expanded(
              child: line(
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
                      hintText: widget.placeholder,
                      hintStyle: valueStyle.copyWith(color: t.colors.textTertiary),
                    ),
                  ),
                ),
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: SheenSpace.s),
              if (inset && skeleton) Visibility.maintain(visible: false, child: trailing) else trailing,
            ],
          ],
        ),
      ),
    );
    final Widget box;
    if (inset) {
      // the label sits in the box, so a tap on it, as on the value, is a tap on the field
      box = GestureDetector(
        behavior: HitTestBehavior.translucent,
        excludeFromSemantics: true,
        onTap: widget.enabled ? _tapBox : null,
        // a DecoratedBox, not a Container: the ring lies over the padding, as an inset box-shadow does, so the box
        // keeps its size when the ring thickens on focus or an error
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: widget.fill ?? t.colors.surface,
            // the halo goes with the focus ring; an error's ring stands alone, as on sheen's web fields
            shadows: _focus.hasFocus && !hasError
                ? [
                    BoxShadow(
                      color: t.colors.accent.withValues(alpha: _haloAlpha),
                      spreadRadius: _halo,
                    ),
                  ]
                : null,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(_insetRadius),
              side: hasError
                  ? BorderSide(color: t.colors.danger, width: _insetErrorRing)
                  : _focus.hasFocus
                  ? BorderSide(color: t.colors.accentText, width: _insetFocusRing)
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
          : _focus.hasFocus
          ? BorderSide(color: t.colors.accentText, width: 2)
          : widget.fill != null
          ? BorderSide(color: t.colors.separator, width: 1)
          : BorderSide.none;
      box = Container(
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
      );
    }
    // inside a SheenSkeletonScope the above look's box is a block of its size, and the label above it and the error
    // are blocks as wide as the field; an inset box stays drawn with its lines in it. The field then takes no focus,
    // no taps and says nothing
    return Column(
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
        if (hasError) ...[
          const SizedBox(height: 6),
          SheenSkeletonBlock(
            fit: SheenSkeletonFit.width,
            child: Semantics(
              liveRegion: true,
              child: Text(widget.error!, style: t.type.caption.copyWith(color: errorText)),
            ),
          ),
        ],
      ],
    );
  }
}

/// The space above and below the text of a field of several lines: a one-line field's room around its line, so the
/// first line sits where a one-line field's does.
const double _linesInset = SheenSpace.ml;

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
