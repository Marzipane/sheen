import 'package:alchemist/alchemist.dart';
import 'package:flutter/widgets.dart';
import 'package:sheen/sheen.dart';
import 'package:sheen/social.dart';

import 'variants.dart';

void main() {
  // CI goldens only: this family was first drawn on Linux, where the macOS platform goldens cannot be made. A Mac that
  // wants them for people to look at turns this off and runs `flutter test --update-goldens` on this file.
  AlchemistConfig.runWithConfig(
    config: AlchemistConfig.current().merge(
      const AlchemistConfig(platformGoldensConfig: PlatformGoldensConfig(enabled: false)),
    ),
    run: () => familyGoldens('details', [
      (
        'Avatar stack · count',
        () => Row(
          children: [
            SheenAvatarStack(
              names: const ['Maria', 'Joy', 'Ana', 'Lea', 'Rose', 'Mia'],
              size: 30,
              moreLabel: (n) => '+$n',
            ),
            const SizedBox(width: 20),
            SheenAvatarStack(names: const ['Maria', 'Joy', 'Ana'], size: 30, moreLabel: (n) => '+$n'),
            const SizedBox(width: 20),
            const SheenAvatarStack(names: ['Maria', 'Joy', 'Ana', 'Lea', 'Rose', 'Mia'], size: 40, max: 4),
          ],
        ),
      ),
      (
        'Icons · van, spray',
        () => const Row(
          children: [
            SheenIcon(SheenIcons.van, size: 28),
            SizedBox(width: 16),
            SheenIcon(SheenIcons.spray, size: 28),
            SizedBox(width: 16),
            SheenIcon(SheenIcons.car, size: 28),
          ],
        ),
      ),
      (
        'Secondary · disabled',
        () => Row(
          children: [
            SheenSecondaryButton(label: 'Call', icon: SheenIcons.phone, onPressed: () {}),
            const SizedBox(width: 12),
            const SheenSecondaryButton(label: 'Call', icon: SheenIcons.phone, onPressed: null),
          ],
        ),
      ),
      (
        'Banner · flat icon',
        () => const SizedBox(
          width: 340,
          child: Column(
            children: [
              SheenActionBanner(
                icon: SheenIcons.info,
                iconStyle: SheenBannerIcon.flat,
                title: 'Notes',
                message: 'Keep the balcony door closed, please.',
              ),
              SizedBox(height: 10),
              SheenActionBanner(
                icon: SheenIcons.info,
                title: 'Notes',
                message: 'Keep the balcony door closed, please.',
              ),
            ],
          ),
        ),
      ),
    ]),
  );
}
