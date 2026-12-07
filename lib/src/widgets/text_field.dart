// Flutter 3.47 deprecates this import for package:material_ui; sheen still supports 3.41, which has no material_ui.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:sheen/sheen.dart';

import '../foundation/material_bridge.dart';

/// A labelled text field: the label above, a 50-point field with 14-point corners and a hairline ring; focused, a
/// 2-point accent ring; with an [error], a red ring and the message under it.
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
  }) : assert(minLines == null || minLines > 0),
       assert(maxLines == null || maxLines > 0),
       assert(minLines == null || maxLines == null || minLines <= maxLines);

  /// The label above the field.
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

  @override
  State<SheenTextField> createState() => _SheenTextFieldState();
}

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
    final ring = hasError
        ? BorderSide(color: errorRing, width: 1.5)
        : _focus.hasFocus
        ? BorderSide(color: t.colors.accentText, width: 2)
        : widget.fill != null
        ? BorderSide(color: t.colors.separator, width: 1)
        : BorderSide.none;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.labelTrailing == null)
          Text(widget.label, style: t.type.footnote.copyWith(color: t.colors.textSecondary))
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(widget.label, style: t.type.footnote.copyWith(color: t.colors.textSecondary)),
              ),
              widget.labelTrailing!,
            ],
          ),
        const SizedBox(height: 6),
        Container(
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
          child: _withHint(
            widget.hint,
            t,
            _directed(
              widget.textDirection,
              Row(
                children: [
                  if (widget.leading != null) ...[widget.leading!, const SizedBox(width: SheenSpace.s)],
                  Expanded(
                    child: SheenMaterialBridge(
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
                        style: t.type.body.copyWith(color: t.colors.text),
                        decoration: InputDecoration(
                          isCollapsed: true,
                          border: InputBorder.none,
                          hintText: widget.placeholder,
                          hintStyle: t.type.body.copyWith(color: t.colors.textTertiary),
                        ),
                      ),
                    ),
                  ),
                  if (widget.trailing != null) ...[const SizedBox(width: SheenSpace.s), widget.trailing!],
                ],
              ),
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 6),
          Semantics(
            liveRegion: true,
            child: Text(widget.error!, style: t.type.caption.copyWith(color: errorText)),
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

/// [field] with [hint] under it inside the box, in the page's direction, when one is set.
Widget _withHint(String? hint, SheenThemeData t, Widget field) => hint == null
    ? field
    : Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          field,
          const SizedBox(height: SheenSpace.xs),
          Text(hint, style: t.type.footnote.copyWith(color: t.colors.textSecondary)),
        ],
      );
