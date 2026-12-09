import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';
import 'package:sheen/social.dart';

import '../helpers.dart';

TextStyle _style(WidgetTester t, String text) => t.widget<Text>(find.text(text)).style!;

void main() {
  test('SheenAvatarSize.medium is 40 points, the size an avatar takes by default', () {
    expect(SheenAvatarSize.medium, 40);
    expect(const SheenAvatar().size, SheenAvatarSize.medium);
  });

  // the web avatar: 40 across with 15-point letters, the small one 30 with 12, the extra small one 18 with 9, all bold
  for (final (size, letters) in [
    (SheenAvatarSize.medium, 15.0),
    (SheenAvatarSize.small, 12.0),
    (SheenAvatarSize.xs, 9.0),
  ]) {
    for (final initials in SheenInitials.values) {
      testWidgets('a $size-point face with $initials sets its letters at $letters points, bold, in white', (t) async {
        await t.pumpWidget(host(SheenAvatar(name: 'Maria Santos', size: size, initials: initials)));
        final text = initials == SheenInitials.one ? 'M' : 'MS';
        expect(t.getSize(find.byType(SheenAvatar)), Size.square(size));
        expect(_style(t, text).fontSize, letters);
        expect(_style(t, text).fontWeight, SheenWeight.bold);
        expect(_style(t, text).color, const Color(0xFFFFFFFF));
      });
    }
  }

  testWidgets('another size keeps its letters at 0.38 of it, bold', (t) async {
    await t.pumpWidget(host(const SheenAvatar(name: 'Maria Santos', size: 54)));
    expect(_style(t, 'MS').fontSize, closeTo(54 * .38, 1e-9));
    expect(_style(t, 'MS').fontWeight, SheenWeight.bold);
  });

  testWidgets('a stack of small faces sets their one letter at 12 points', (t) async {
    await t.pumpWidget(
      host(
        const SheenAvatarStack(
          names: ['Maria Santos', 'Joy Reyes'],
          size: SheenAvatarSize.small,
          overlap: SheenAvatarSize.smallOverlap,
          initials: SheenInitials.one,
        ),
      ),
    );
    expect(_style(t, 'M').fontSize, 12);
    expect(_style(t, 'J').fontSize, 12);
  });

  testWidgets('the letters keep their size at the largest text size', (t) async {
    await t.pumpWidget(
      host(
        const SheenAvatar(name: 'Maria Santos', size: SheenAvatarSize.small, initials: SheenInitials.one),
        textScale: 2,
      ),
    );
    expect(t.getSize(find.text('M')).height, 12);
  });
}
