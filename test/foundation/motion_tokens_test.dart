import 'dart:convert';
import 'dart:io';

import 'package:flutter/animation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../../tool/motion_tokens.dart';

/// tool/motion.json is what sheen-web copies into tokens.json; its CI compares the two. After changing a motion value:
/// UPDATE_MOTION=1 flutter test test/foundation/motion_tokens_test.dart
void main() {
  const path = 'tool/motion.json';

  test('tool/motion.json matches SheenMotion', () {
    final current = '${const JsonEncoder.withIndent('  ').convert(motionTokens())}\n';
    if (Platform.environment['UPDATE_MOTION'] == '1') File(path).writeAsStringSync(current);
    expect(File(path).readAsStringSync(), current);
  });

  test('the settle times are the ones the springs really take', () {
    expect(SheenMotion.settleOf(SheenMotion.press), SheenMotion.pressSettle);
    expect(SheenMotion.settleOf(SheenMotion.snappy), SheenMotion.snappySettle);
  });

  test('the pulse is 1.4 seconds, and easeInOut is CSS ease-in-out', () {
    expect(SheenMotion.pulse, const Duration(milliseconds: 1400));
    for (var t = 0.0; t <= 1; t += .125) {
      expect(SheenMotion.easeInOut.transform(t), moreOrLessEquals(Curves.easeInOut.transform(t), epsilon: 1e-9));
    }
    final easing = motionTokens()['easing']! as Map<String, Object>;
    expect(easing['easeInOut'], 'cubic-bezier(0.42, 0, 0.58, 1)');
    expect((motionTokens()['durationsMs']! as Map<String, Object>)['pulse'], 1400);
  });

  test('each spring goes from 0 to 1 in linear()', () {
    final springs = motionTokens()['springs']! as Map<String, Object>;
    for (final spring in springs.values.cast<Map<String, Object>>()) {
      expect(spring['linear'], allOf(startsWith('linear(0, '), endsWith(', 1)')));
    }
  });
}
