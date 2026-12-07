import 'dart:async';
import 'dart:typed_data';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

/// A phone screen, as the apps frame one in their goldens.
const _phone = Size(393, 852);

/// Accepts a capture when it holds the four phone frames, and keeps no file: these tests prove that a whole page with
/// glass can be captured the way the apps take goldens, not how it looks (test/goldens does that).
class _WholeFrames extends GoldenFileComparator {
  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    // a PNG's IHDR chunk holds the width and the height at bytes 16 and 20
    final header = ByteData.sublistView(imageBytes);
    return header.getUint32(16) >= _phone.width * 4 && header.getUint32(20) >= _phone.height;
  }

  @override
  Future<void> update(Uri golden, Uint8List imageBytes) async {}
}

/// A page with every glass surface of its bar: the back button, the bar title capsule and a trailing button.
Widget _frame(Brightness brightness, TextDirection direction) => MediaQuery(
  data: const MediaQueryData(size: _phone),
  child: SizedBox.fromSize(
    size: _phone,
    child: Directionality(
      textDirection: direction,
      child: SheenScope(
        brightness: brightness,
        child: SheenPage(
          title: 'Choose a slot',
          barTitle: 'Delivery',
          barDetail: 'Step 2 of 3',
          onBack: () {},
          trailing: SheenIconButton(icon: SheenIcons.more, semanticLabel: 'More', onTap: () {}),
          bottom: SheenPrimaryButton(label: 'Continue', onPressed: () {}, expand: true),
          children: [
            SheenListGroup(
              children: [
                SheenListRow(title: 'Morning', onTap: () {}),
                SheenListRow(title: 'Evening', onTap: () {}),
              ],
            ),
          ],
        ),
      ),
    ),
  ),
);

/// A whole page inside [SheenPage], captured as the apps take their goldens (alchemist's CI variant: text as blocks, no
/// shadows). An app golden of such a page crashed flutter_tester ("operation failed", then a segfault) and the glass
/// was blamed. The glass captures; the crash comes from a scenario that throws in build, as the skipped test shows.
void main() {
  goldenFileComparator = _WholeFrames();

  unawaited(
    goldenTest(
      'a whole SheenPage with its glass bar captures in EN and AR, light and dark',
      fileName: 'page_capture',
      pumpBeforeTest: (tester) async => tester.pump(const Duration(seconds: 1)),
      builder: () => GoldenTestGroup(
        columns: 4,
        children: [
          for (final direction in TextDirection.values)
            for (final brightness in Brightness.values)
              GoldenTestScenario(name: '${direction.name} ${brightness.name}', child: _frame(brightness, direction)),
        ],
      ),
    ),
  );

  group(
    'the crash',
    () => unawaited(
      goldenTest(
        'a scenario that throws in build, with no glass',
        fileName: 'page_capture_throws',
        builder: () => GoldenTestGroup(
          columns: 4,
          children: [
            GoldenTestScenario(
              name: 'throws',
              child: Builder(builder: (_) => throw StateError('build')),
            ),
          ],
        ),
      ),
    ),
    skip:
        'flutter_tester segfaults: the error box takes 100000 x 100000 in the unbounded table, and a scene that size '
        'does not rasterize (Scene.toImage: "operation failed"). Bounded scenarios (scenarioConstraints) fail cleanly.',
  );
}
