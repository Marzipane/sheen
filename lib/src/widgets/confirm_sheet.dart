import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'package:sheen/sheen.dart';

import 'grabber.dart';

/// The dim behind a confirm sheet: black at 35 %, the shadow colour sheen lays over photos.
const Color _dim = SheenOnPhoto.shadow;

/// The confirm sheet's shadow: how dark it is, how far up it is cast and how soft it is.
const double _shadowAlpha = .18, _shadowRise = 8, _shadowBlur = 30;

/// The space under the confirm sheet's grabber.
const double _grabberGap = 4;

/// The space above the grabber, at the sides, and between the title, the message and the buttons.
const double _top = 14, _side = SheenSpace.xl, _gap = 10;

/// The space under a confirm sheet's buttons when the screen has no bottom inset of its own.
const double _bottom = SheenSpace.xl;

/// The extra space between the message and the buttons.
const double _messageBottom = SheenSpace.s;

/// The confirm sheet's shadow, cast upwards.
final List<BoxShadow> _shadow = [
  BoxShadow(
    color: SheenOnPhoto.shadow.withValues(alpha: _shadowAlpha),
    offset: const Offset(0, -_shadowRise),
    blurRadius: _shadowBlur,
  ),
];

/// Shows a sheet that asks before an action, such as "Publish this post?", and returns true for the primary action,
/// false for the secondary one and null when it is dismissed (a tap on the dim, or the back button).
///
/// The sheet rises from the bottom with a grabber, a centred [title] and [message], and two buttons that span it, the
/// primary over the secondary. It keeps the theme of the screen that opens it; with Reduce Motion it fades in.
///
/// [primaryTone] [SheenTone.danger] makes the primary button red with a white label ([SheenPrimaryButton.tone]), for
/// an action that can't be undone, such as cancelling a booking. Null, the default, keeps the accent.
/// [primaryVariant] gives the primary button its look ([SheenPrimaryButton.variant]): glass, the default, or
/// [SheenPrimaryVariant.flat] for the plain red of a web page's danger button.
///
/// ```dart
/// final publish = await showSheenConfirmSheet(
///   context: context,
///   title: 'Publish this post?',
///   message: 'Everyone who follows you will see it.',
///   primaryLabel: 'Publish',
///   secondaryLabel: 'Not now',
/// );
/// ```
///
/// {@category Sheets}
Future<bool?> showSheenConfirmSheet({
  required BuildContext context,
  required String title,
  required String primaryLabel,
  required String secondaryLabel,
  String? message,
  SheenTone? primaryTone,
  SheenPrimaryVariant primaryVariant = SheenPrimaryVariant.glass,
}) {
  final reduced = SheenMotion.reduced(context);
  final navigator = Navigator.of(context, rootNavigator: true);
  // the sheet's route sits above the screen's theme; carry it over, as showSheenAlert does
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  return showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: secondaryLabel,
    barrierColor: _dim,
    transitionDuration: reduced ? SheenMotion.reducedFade : SheenMotion.smoothSettle,
    pageBuilder: (c, a, b) => themes.wrap(
      Align(
        alignment: Alignment.bottomCenter,
        child: SheenConfirmSheetBody(
          title: title,
          message: message,
          primaryLabel: primaryLabel,
          secondaryLabel: secondaryLabel,
          onPrimary: () => Navigator.of(c).pop(true),
          onSecondary: () => Navigator.of(c).pop(false),
          primaryTone: primaryTone,
          primaryVariant: primaryVariant,
        ),
      ),
    ),
    transitionBuilder: (c, a, b, child) {
      if (reduced) {
        return FadeTransition(
          opacity: CurvedAnimation(parent: a, curve: SheenMotion.easeOut),
          child: child,
        );
      }
      final slide = Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero).animate(
        CurvedAnimation(parent: a, curve: SheenMotion.curveOf(SheenMotion.smooth), reverseCurve: SheenMotion.easeIn),
      );
      return SlideTransition(position: slide, child: child);
    },
  );
}

/// The sheet that [showSheenConfirmSheet] shows, for apps that present it themselves: on [SheenColors.sheet] with
/// [SheenRadius.sheet] top corners, the grabber of a [SheenSheetBody], the [title] in [SheenType.title] and the
/// [message] in the secondary text colour, both centred, then a primary button over a secondary one, each
/// [SheenControlSize.button] high and [SheenSpace.s] apart. 14 above the grabber, 20 at the sides, and under the
/// buttons the screen's bottom inset (20 at least). At most [SheenLayout.sheet] wide.
///
/// {@category Sheets}
class SheenConfirmSheetBody extends StatelessWidget {
  /// A confirm sheet titled [title].
  const SheenConfirmSheetBody({
    super.key,
    required this.title,
    required this.primaryLabel,
    required this.onPrimary,
    required this.secondaryLabel,
    required this.onSecondary,
    this.message,
    this.primaryTone,
    this.primaryVariant = SheenPrimaryVariant.glass,
  });

  /// The question, such as "Publish this post?".
  final String title;

  /// What the action does, under the title.
  final String? message;

  /// The primary button's [SheenPrimaryButton.tone]: [SheenTone.danger] makes it red with a white label, for an action
  /// that can't be undone. Null, the default, keeps the accent.
  final SheenTone? primaryTone;

  /// The primary button's [SheenPrimaryButton.variant]: accent glass, the default, the satin capsule, or
  /// [SheenPrimaryVariant.flat], a flat capsule of the fill (with [primaryTone] [SheenTone.danger], the plain red of a
  /// web page's danger button).
  final SheenPrimaryVariant primaryVariant;

  /// The action's label.
  final String primaryLabel;

  /// Called by the primary button; null dims it.
  final VoidCallback? onPrimary;

  /// The way back, such as "Not now".
  final String secondaryLabel;

  /// Called by the secondary button.
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final t = context.sheen;
    final bottom = math.max(MediaQuery.paddingOf(context).bottom, _bottom);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: SheenLayout.sheet),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.colors.sheet,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(SheenRadius.sheet)),
          boxShadow: _shadow,
        ),
        child: SafeArea(
          top: false,
          bottom: false,
          child: Semantics(
            scopesRoute: true,
            namesRoute: true,
            explicitChildNodes: true,
            child: Padding(
              padding: EdgeInsets.fromLTRB(_side, _top, _side, bottom),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: SheenGrabber()),
                  const SizedBox(height: _grabberGap + _gap),
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      style: t.type.title.copyWith(color: t.colors.text),
                    ),
                  ),
                  if (message != null) ...[
                    const SizedBox(height: _gap),
                    Text(
                      message!,
                      textAlign: TextAlign.center,
                      style: t.type.subhead.copyWith(color: t.colors.textSecondary),
                    ),
                    const SizedBox(height: _messageBottom),
                  ],
                  const SizedBox(height: _gap),
                  SheenPrimaryButton(
                    label: primaryLabel,
                    expand: true,
                    height: SheenControlSize.button,
                    onPressed: onPrimary,
                    tone: primaryTone,
                    variant: primaryVariant,
                  ),
                  const SizedBox(height: SheenSpace.s),
                  SheenSecondaryButton(label: secondaryLabel, expand: true, onPressed: onSecondary),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
