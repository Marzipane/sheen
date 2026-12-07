import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

List<FontFeature>? featuresOf(WidgetTester t, String text) => t.widget<Text>(find.text(text)).style!.fontFeatures;

void main() {
  testWidgets('proportional, the default, sets the value as the body text does', (t) async {
    await t.pumpWidget(
      host(
        const SizedBox(
          width: 360,
          child: SheenListRow(title: 'Items', value: '1,110'),
        ),
      ),
    );
    expect(featuresOf(t, '1,110'), isNull);
  });

  testWidgets('tabular sets the value in tabular figures and keeps its size and colour', (t) async {
    await t.pumpWidget(
      host(
        const SizedBox(
          width: 360,
          child: SheenListRow(title: 'Items', value: '1,110', valueFigures: SheenFigures.tabular),
        ),
      ),
    );
    expect(featuresOf(t, '1,110'), contains(const FontFeature.tabularFigures()));
    final style = t.widget<Text>(find.text('1,110')).style!;
    expect(style.fontSize, 17);
    expect(style.color, t.element(find.text('1,110')).sheen.colors.textSecondary);
  });

  testWidgets('a value on the title\'s line keeps its tabular figures', (t) async {
    await t.pumpWidget(
      host(
        const SizedBox(
          width: 360,
          child: SheenListRow(
            title: 'Items',
            subtitle: 'Today',
            value: '1,110',
            valueFigures: SheenFigures.tabular,
            trailingAlign: SheenRowTrailingAlign.firstLine,
          ),
        ),
      ),
    );
    expect(featuresOf(t, '1,110'), contains(const FontFeature.tabularFigures()));
  });

  test('SheenFigures.apply adds tabular figures to the features a style has', () {
    const style = TextStyle(fontFeatures: [FontFeature.enable('ss01')]);
    expect(SheenFigures.proportional.apply(style), same(style));
    expect(SheenFigures.tabular.apply(style).fontFeatures, const [
      FontFeature.enable('ss01'),
      FontFeature.tabularFigures(),
    ]);
  });
}
