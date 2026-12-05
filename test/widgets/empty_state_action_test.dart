import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

Widget empty(double width, {Widget? action, String? message = 'Book a clean and it shows here.'}) => SizedBox(
  width: width,
  child: SheenEmptyState(icon: SheenIcons.calendar, title: 'No visits yet', message: message, action: action),
);

const _book = SheenPrimaryButton(label: 'Book a clean', expand: true, onPressed: null);

void main() {
  testWidgets('the action sits 18 under the message, 280 wide and centred, stretched to that width', (t) async {
    await t.pumpWidget(host(empty(371, action: _book)));
    final message = t.getRect(find.text('Book a clean and it shows here.'));
    final button = t.getRect(find.byType(SheenPrimaryButton));
    final state = t.getRect(find.byType(SheenEmptyState));
    expect(button.top - message.bottom, 18);
    expect(button.width, 280);
    expect(button.center.dx, moreOrLessEquals(state.center.dx));
  });

  testWidgets('in less room than 280 the action takes the room', (t) async {
    await t.pumpWidget(host(empty(240, action: _book)));
    expect(t.getRect(find.byType(SheenPrimaryButton)).width, 240);
  });

  testWidgets('without a message the action sits 18 under the title', (t) async {
    await t.pumpWidget(host(empty(371, action: _book, message: null)));
    final title = t.getRect(find.text('No visits yet'));
    expect(t.getRect(find.byType(SheenPrimaryButton)).top - title.bottom, 18);
  });

  testWidgets('its tap reaches the action, in the compact form too', (t) async {
    var booked = 0;
    await t.pumpWidget(
      host(
        SizedBox(
          width: 300,
          child: SheenEmptyState(
            icon: SheenIcons.calendar,
            title: 'No visits yet',
            compact: true,
            action: SheenPrimaryButton(label: 'Book', expand: true, onPressed: () => booked++),
          ),
        ),
      ),
    );
    await t.tap(find.text('Book'));
    expect(booked, 1);
  });

  testWidgets('without an action the state ends at its message', (t) async {
    await t.pumpWidget(host(empty(371)));
    final message = t.getRect(find.text('Book a clean and it shows here.'));
    expect(t.getRect(find.byType(SheenEmptyState)).bottom, message.bottom);
  });
}
