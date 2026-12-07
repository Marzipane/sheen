import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

Widget _secondary({bool? loading, VoidCallback? onPressed, String? icon, bool expand = false}) => loading == null
    ? SheenSecondaryButton(label: 'Later', onPressed: onPressed, icon: icon, expand: expand)
    : SheenSecondaryButton(label: 'Later', onPressed: onPressed, icon: icon, expand: expand, loading: loading);

double _opacity(WidgetTester t) => t
    .widget<Opacity>(find.descendant(of: find.byType(SheenSecondaryButton), matching: find.byType(Opacity)).first)
    .opacity;

void main() {
  group('SheenSecondaryButton.loading', () {
    testWidgets('false by default: no spinner', (t) async {
      await t.pumpWidget(host(Center(child: _secondary(onPressed: () {}))));
      expect(t.widget<SheenSecondaryButton>(find.byType(SheenSecondaryButton)).loading, isFalse);
      expect(find.byType(SheenSpinner), findsNothing);
    });

    for (final b in Brightness.values) {
      testWidgets('the primary\'s spinner in the text colour, 8 before the label, the button 48 high ($b)', (t) async {
        await t.pumpWidget(
          host(
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SheenPrimaryButton(label: 'Pay', loading: true, onPressed: () {}),
                  _secondary(loading: true, onPressed: () {}),
                ],
              ),
            ),
            brightness: b,
          ),
        );
        final colors = b == Brightness.light ? SheenColors.light() : SheenColors.dark();
        final spinners = t.widgetList<SheenSpinner>(find.byType(SheenSpinner)).toList();
        final (primary, secondary) = (spinners.first, spinners.last);
        expect(
          find.descendant(of: find.byType(SheenSecondaryButton), matching: find.byType(SheenSpinner)),
          findsOneWidget,
        );
        expect((secondary.size, secondary.stroke), (primary.size, primary.stroke), reason: 'the primary\'s spinner');
        expect(secondary.color, colors.text);
        final spin = t.getRect(find.byWidget(secondary));
        final label = t.getRect(find.text('Later'));
        expect(label.left - spin.right, SheenSpace.s);
        expect(spin.center.dy, moreOrLessEquals(label.center.dy, epsilon: .5));
        expect(t.getSize(find.byType(SheenSecondaryButton)).height, SheenControlSize.button);
      });
    }

    testWidgets('right to left the spinner sits after the label, on its right', (t) async {
      await t.pumpWidget(
        host(
          Center(child: _secondary(loading: true, onPressed: () {})),
          direction: TextDirection.rtl,
        ),
      );
      final spin = t.getRect(find.byType(SheenSpinner));
      final label = t.getRect(find.text('Later'));
      expect(spin.left - label.right, SheenSpace.s);
    });

    testWidgets('the content stays centred: the button grows by the spinner and its gap', (t) async {
      await t.pumpWidget(host(Center(child: _secondary(onPressed: () {}))));
      final plain = t.getSize(find.byType(SheenSecondaryButton));
      await t.pumpWidget(host(Center(child: _secondary(loading: true, onPressed: () {}))));
      final spinner = t.widget<SheenSpinner>(find.byType(SheenSpinner));
      expect(t.getSize(find.byType(SheenSecondaryButton)).width, plain.width + spinner.size + SheenSpace.s);

      await t.pumpWidget(host(SizedBox(width: 320, child: _secondary(loading: true, expand: true, onPressed: () {}))));
      final button = t.getRect(find.byType(SheenSecondaryButton));
      final content = t.getRect(find.byType(SheenSpinner)).expandToInclude(t.getRect(find.text('Later')));
      expect(content.center.dx, moreOrLessEquals(button.center.dx));
    });

    testWidgets('as the primary, the spinner takes the icon\'s place', (t) async {
      await t.pumpWidget(
        host(
          Center(
            child: _secondary(loading: true, icon: SheenIcons.calendar, onPressed: () {}),
          ),
        ),
      );
      expect(find.byType(SheenSpinner), findsOneWidget);
      expect(find.byType(SheenIcon), findsNothing);
    });

    testWidgets('it ignores taps without dimming; with onPressed null it dims as before', (t) async {
      var taps = 0;
      await t.pumpWidget(host(Center(child: _secondary(loading: true, onPressed: () => taps++))));
      await t.tap(find.text('Later'));
      expect(taps, 0);
      expect(_opacity(t), 1);

      await t.pumpWidget(host(Center(child: _secondary(loading: true))));
      expect(_opacity(t), SheenOpacity.disabled);

      await t.pumpWidget(host(Center(child: _secondary(loading: false, onPressed: () => taps++))));
      await t.tap(find.text('Later'));
      expect(taps, 1);
    });

    testWidgets('a screen reader still hears the label once, and not as a button it can press', (t) async {
      final h = t.ensureSemantics();
      await t.pumpWidget(host(Center(child: _secondary(loading: true, onPressed: () {}))));
      final node = t.getSemantics(
        find.descendant(of: find.byType(SheenSecondaryButton), matching: find.byType(GestureDetector)).first,
      );
      expect(node.label, 'Later');
      expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
      h.dispose();
    });

    testWidgets('the small size takes the same spinner', (t) async {
      await t.pumpWidget(
        host(
          Center(
            child: SheenSecondaryButton(label: 'Retry', size: SheenButtonSize.small, loading: true, onPressed: () {}),
          ),
        ),
      );
      expect(find.byType(SheenSpinner), findsOneWidget);
      expect(t.getSize(find.byType(SheenSecondaryButton)).height, SheenControlSize.buttonSmall);
    });

    testWidgets('in a SheenButtonRow the loading button keeps its label whole', (t) async {
      await t.pumpWidget(
        host(
          SizedBox(
            width: 360,
            child: SheenButtonRow(
              children: [
                SheenPrimaryButton(label: 'Pay now', expand: true, height: SheenControlSize.button, onPressed: () {}),
                _secondary(loading: true, expand: true, onPressed: () {}),
              ],
            ),
          ),
        ),
      );
      expect(t.takeException(), isNull);
      expect(
        find.descendant(of: find.byType(SheenSecondaryButton), matching: find.byType(SheenSpinner)),
        findsOneWidget,
      );
      expect(t.renderObject<RenderParagraph>(find.text('Later')).didExceedMaxLines, isFalse);
      final row = t.getRect(find.byType(SheenButtonRow));
      expect(t.getRect(find.byType(SheenSecondaryButton)).top, row.top, reason: 'both fit one line');
    });
  });
}
