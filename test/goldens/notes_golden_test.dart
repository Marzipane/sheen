import 'package:flutter/widgets.dart';
import 'package:sheen/sheen.dart';

import 'variants.dart';

Widget _note(
  SheenBannerFill fill, {
  SheenTone tone = SheenTone.danger,
  SheenBannerIconColor iconColor = SheenBannerIconColor.tone,
  SheenBannerActionPlacement placement = SheenBannerActionPlacement.under,
  String? action,
}) => SizedBox(
  width: 340,
  child: SheenActionBanner(
    icon: SheenIcons.warning,
    iconStyle: SheenBannerIcon.flat,
    iconColor: iconColor,
    align: SheenBannerAlign.center,
    fill: fill,
    tone: tone,
    title: 'Code not valid',
    message: 'It ended on 29 Sep. Check the code.',
    messageColor: SheenBannerMessageColor.text,
    action: SheenBannerAction.button,
    actionPlacement: placement,
    actionLabel: action,
    onAction: action == null ? null : () {},
  ),
);

void main() {
  familyGoldens('notes', [
    ('Banner · alert, danger', () => _note(SheenBannerFill.alert)),
    (
      'Banner · alert, warning, a capsule under the words',
      () {
        return _note(SheenBannerFill.alert, tone: SheenTone.warning, action: 'See offers');
      },
    ),
    (
      'Banner · muted, the glyph in the text colour, a capsule at the end',
      () {
        return _note(
          SheenBannerFill.muted,
          tone: SheenTone.neutral,
          iconColor: SheenBannerIconColor.text,
          placement: SheenBannerActionPlacement.end,
          action: 'Remove',
        );
      },
    ),
    ('Banner · tinted', () => _note(SheenBannerFill.tinted)),
    (
      'Field · a red ring with no message under it',
      () => const SizedBox(
        width: 340,
        child: SheenTextField(
          label: 'Code',
          placeholder: 'CLEAN10',
          error: 'Code not valid',
          errorLine: SheenErrorLine.none,
        ),
      ),
    ),
    (
      'Stat row · figures too wide for three in a line',
      () => const SizedBox(
        width: 340,
        child: SheenStatRow(
          stats: [
            SheenStat(value: '12,756.94', label: 'This month'),
            SheenStat(value: '9,120.50', label: 'Last month'),
            SheenStat(value: '105,400.00', label: 'This year'),
          ],
        ),
      ),
    ),
  ]);
}
