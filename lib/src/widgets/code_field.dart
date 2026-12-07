import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

/// The size of a [SheenCodeField]'s digits: the bold title style at 28 points, in tabular figures.
const double _digitSize = 28;

/// The ring of a [SheenCodeField] box at rest, in the separator colour, and of the next box to type in while the field
/// has focus, in the accent text colour.
const double _ring = 1.5, _ringNext = 2;

/// The corner radius of a [SheenCodeField] box, and of its block inside a [SheenSkeletonScope].
const double _boxRadius = 16;

/// A one-time-code field: one box per digit, its digit in 28-point bold tabular figures and a 1.5-point ring in the
/// separator colour around it, the next box ringed in the accent while the field has focus.
///
/// It takes digits only (Eastern Arabic ٠-٩ and Persian ۰-۹, typed, pasted or autofilled, become 0-9), offers one-time-code autofill (the code from a text message on iOS and Android) and calls
/// [onCompleted] once each time the code reaches [length] digits. The boxes shrink to fit narrow screens, always left
/// to right. Screen readers read it as one field with [semanticLabel].
///
/// Inside a [SheenSkeletonScope] each box is a block in the track colour at the box's size, place and 16-point
/// corners, its digit hidden. The field then takes no focus, no taps and says nothing, and [autofocus] waits until the
/// scope is gone.
///
/// ```dart
/// SheenCodeField(controller: code, length: 6, semanticLabel: 'Enter the 6-digit code', onCompleted: verify)
/// ```
///
/// {@category Inputs}
class SheenCodeField extends StatefulWidget {
  /// A code field of [length] digits over [controller].
  const SheenCodeField({
    super.key,
    required this.controller,
    required this.semanticLabel,
    this.length = 6,
    this.onCompleted,
    this.autofocus = true,
    this.focusNode,
  }) : assert(length > 0);

  /// Holds the code.
  final TextEditingController controller;

  /// What a screen reader says for the field, such as "Enter the 6-digit code".
  final String semanticLabel;

  /// The number of digits.
  final int length;

  /// Called with the code when it reaches [length] digits.
  final ValueChanged<String>? onCompleted;

  /// Focuses the field (and shows the keyboard) when it appears.
  final bool autofocus;

  /// The field's focus, for moving the focus to it yourself, such as back to the first empty box when a code is sent
  /// too short: `focusNode.requestFocus()` rings the next box to type in and shows the keyboard. When null the field
  /// keeps its own; one you give stays yours to dispose of.
  final FocusNode? focusNode;

  @override
  State<SheenCodeField> createState() => _SheenCodeFieldState();
}

class _SheenCodeFieldState extends State<SheenCodeField> {
  FocusNode? _own;
  late String _last = widget.controller.text;

  FocusNode get _focus => widget.focusNode ?? (_own ??= FocusNode());

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_changed);
    _focus.addListener(_refresh);
  }

  @override
  void didUpdateWidget(SheenCodeField old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller.removeListener(_changed);
      widget.controller.addListener(_changed);
      _last = widget.controller.text;
    }
    final before = old.focusNode ?? _own;
    if (before != _focus) {
      before?.removeListener(_refresh);
      _focus.addListener(_refresh);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    _focus.removeListener(_refresh);
    _own?.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  void _changed() {
    final v = widget.controller.text;
    if (v == _last) return;
    _last = v;
    _refresh();
    if (v.length == widget.length) widget.onCompleted?.call(v);
  }

  @override
  Widget build(BuildContext context) {
    // inside a SheenSkeletonScope the boxes are blocks; the field takes no focus, no taps and says nothing, and its
    // autofocus waits until the scope is gone
    final skeleton = SheenSkeletonScope.pulseOf(context) != null;
    return IgnorePointer(
      ignoring: skeleton,
      child: ExcludeFocus(
        excluding: skeleton,
        child: ExcludeSemantics(excluding: skeleton, child: _field(context)),
      ),
    );
  }

  Widget _field(BuildContext context) {
    final t = context.sheen;
    // inside a SheenSkeletonScope the autofocus waits until the scope is gone
    final loading = SheenSkeletonScope.pulseOf(context) != null;
    final v = widget.controller.text;
    final n = widget.length;
    final next = v.length.clamp(0, n - 1);
    final digits = t.type.sized(t.type.title, _digitSize).copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    return LayoutBuilder(
      builder: (context, box) {
        const gap = 12.0;
        final width = box.maxWidth.isFinite ? ((box.maxWidth - gap * n) / n).clamp(28.0, 56.0) : 56.0;
        final height = width * 64 / 56;
        // Flutter reveals the caret's line, which sits at the top of the boxes: the rest of their height goes into the
        // bottom padding, so the whole boxes come clear
        final line = TextPainter(
          text: TextSpan(text: '0', style: digits),
          textDirection: TextDirection.ltr,
          textScaler: MediaQuery.textScalerOf(context),
        )..layout();
        final below = math.max(0.0, height - line.height);
        line.dispose();
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _focus.requestFocus,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // the real field: invisible, under the boxes
              Opacity(
                opacity: 0,
                child: SizedBox(
                  height: height,
                  child: EditableText(
                    // as a SheenTextField: Flutter's 20 points around the focused boxes, plus any bar floating over
                    // the bottom and the boxes' height under the caret's line, so the keyboard never leaves them
                    // under a page's bottom bar
                    scrollPadding: EdgeInsets.fromLTRB(
                      SheenSpace.xl,
                      SheenSpace.xl,
                      SheenSpace.xl,
                      SheenSpace.xl + SheenBottomBarSpace.of(context) + below,
                    ),
                    controller: widget.controller,
                    focusNode: _focus,
                    autofocus: widget.autofocus && !loading,
                    style: digits,
                    cursorColor: const Color(0x00000000),
                    backgroundCursorColor: const Color(0x00000000),
                    showCursor: false,
                    enableInteractiveSelection: false,
                    keyboardType: TextInputType.number,
                    keyboardAppearance: t.brightness,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    inputFormatters: [
                      const _WesternDigits(),
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(n),
                    ],
                  ),
                ),
              ),
              Semantics(
                label: widget.semanticLabel,
                value: v,
                textField: true,
                focused: _focus.hasFocus,
                onTap: _focus.requestFocus,
                child: ExcludeSemantics(
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < n; i++)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: gap / 2),
                            // inside a SheenSkeletonScope, a block of the box's size and corners, its digit hidden
                            child: SheenSkeletonBlock(
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.all(Radius.circular(_boxRadius)),
                              ),
                              child: Container(
                                key: ValueKey('sheen-code-box-$i'),
                                width: width,
                                height: height,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: SheenNested.of(context) ? t.colors.surfaceMuted : t.colors.surface,
                                  borderRadius: const BorderRadius.all(Radius.circular(_boxRadius)),
                                  border: Border.all(
                                    color: _focus.hasFocus && i == next ? t.colors.accentText : t.colors.separator,
                                    width: _focus.hasFocus && i == next ? _ringNext : _ring,
                                  ),
                                ),
                                child: Text(i < v.length ? v[i] : '', style: digits.copyWith(color: t.colors.text)),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Eastern Arabic (U+0660-0669) and Persian (U+06F0-06F9) digits as 0-9, so a code typed on an Arabic or Persian
/// keyboard, or pasted from a message written in one, is not dropped by the digits-only filter after it.
class _WesternDigits extends TextInputFormatter {
  const _WesternDigits();

  static const _arabicZero = 0x0660, _persianZero = 0x06F0, _zero = 0x30;

  static int _western(int unit) => switch (unit) {
    >= _arabicZero && <= _arabicZero + 9 => _zero + unit - _arabicZero,
    >= _persianZero && <= _persianZero + 9 => _zero + unit - _persianZero,
    _ => unit,
  };

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) =>
      // each of these digits is one UTF-16 unit, as its 0-9 is, so the selection and composing ranges stay right
      newValue.copyWith(text: String.fromCharCodes(newValue.text.codeUnits.map(_western)));
}
