import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

/// The Arabic words an app gives sheen for the four states.
const _arabic = SheenStrings(stepDone: 'تم', stepCurrent: 'الحالية', stepUpcoming: 'التالية', stepFailed: 'تعذّر');

Widget _timeline(List<SheenTimelineStep> steps, {SheenStrings strings = const SheenStrings(), bool rtl = false}) =>
    host(
      SizedBox(width: 320, child: SheenTimeline(steps: steps)),
      strings: strings,
      direction: rtl ? TextDirection.rtl : TextDirection.ltr,
    );

String _label(WidgetTester t, String text) => t.getSemantics(find.text(text)).getSemanticsData().label;

void main() {
  test('the English words for the four states, and copyWith replaces them', () {
    const s = SheenStrings();
    expect([s.stepDone, s.stepCurrent, s.stepUpcoming, s.stepFailed], ['done', 'current', 'upcoming', 'failed']);
    final c = s.copyWith(stepDone: 'fait', stepCurrent: 'en cours', stepUpcoming: 'à venir', stepFailed: 'échoué');
    expect([c.stepDone, c.stepCurrent, c.stepUpcoming, c.stepFailed], ['fait', 'en cours', 'à venir', 'échoué']);
    expect(c, isNot(s));
    expect(s.copyWith(), s);
  });

  testWidgets('a screen reader hears each step\'s state after its label, with no label from the app', (t) async {
    final h = t.ensureSemantics();
    await t.pumpWidget(
      _timeline(const [
        SheenTimelineStep('Picked up', state: SheenStepState.done, detail: 'Mon 2 Mar, 9:12'),
        SheenTimelineStep('On the way', state: SheenStepState.current, time: '10:40'),
        SheenTimelineStep('Lost', state: SheenStepState.failed),
        SheenTimelineStep('Delivered', state: SheenStepState.upcoming),
      ]),
    );
    expect(_label(t, 'Picked up'), startsWith('Picked up, done'));
    expect(_label(t, 'Picked up'), contains('Mon 2 Mar, 9:12'));
    expect(_label(t, 'On the way'), startsWith('On the way, current'));
    expect(_label(t, 'On the way'), contains('10:40'));
    expect(_label(t, 'Lost'), 'Lost, failed');
    expect(_label(t, 'Delivered'), 'Delivered, upcoming');
    // the current step still says it is the selected one
    expect(t.getSemantics(find.text('On the way')), isSemantics(isSelected: true));
    h.dispose();
  });

  testWidgets('in Arabic it reads the words the app gives sheen', (t) async {
    final h = t.ensureSemantics();
    await t.pumpWidget(
      _timeline(
        const [
          SheenTimelineStep('تم الاستلام', state: SheenStepState.done),
          SheenTimelineStep('في الطريق', state: SheenStepState.current),
          SheenTimelineStep('فُقد', state: SheenStepState.failed),
          SheenTimelineStep('التسليم', state: SheenStepState.upcoming),
        ],
        strings: _arabic,
        rtl: true,
      ),
    );
    expect(_label(t, 'تم الاستلام'), 'تم الاستلام, تم');
    expect(_label(t, 'في الطريق'), 'في الطريق, الحالية');
    expect(_label(t, 'فُقد'), 'فُقد, تعذّر');
    expect(_label(t, 'التسليم'), 'التسليم, التالية');
    h.dispose();
  });

  testWidgets('a step\'s own semanticLabel still replaces its texts and the state word', (t) async {
    final h = t.ensureSemantics();
    await t.pumpWidget(
      _timeline(const [SheenTimelineStep('Picked up', state: SheenStepState.done, semanticLabel: 'Picked up at 9:12')]),
    );
    expect(find.bySemanticsLabel('Picked up at 9:12'), findsOneWidget);
    h.dispose();
  });
}
