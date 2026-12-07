import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

// The toast measures its message and action to place the action. The test font draws every glyph a square, wider than
// real text, so these tests load what a phone draws: Roboto from the Flutter SDK and Noto Sans Arabic (test/fonts).

const en = (message: 'No connection. Saved; it will send when online.', action: 'Retry');
const ar = (message: 'لا اتصال. حُفظ وسيُرسل عند الاتصال.', action: 'أعيدي المحاولة');
const long = (
  message:
      'Your changes are saved on this phone and go out when the connection comes back. Keep working meanwhile, please.',
  action: 'Retry',
);
const arLong = (
  message: 'تغييراتك محفوظة على هذا الهاتف وتُرسل عند عودة الاتصال. تابعي العمل في هذه الأثناء من فضلك.',
  action: 'أعيدي المحاولة',
);

Future<void> loadFonts() async {
  final root = Platform.environment['FLUTTER_ROOT']!;
  final roboto = FontLoader('Roboto');
  for (final weight in ['Regular', 'Medium', 'Bold']) {
    final bytes = File('$root/bin/cache/artifacts/material_fonts/Roboto-$weight.ttf').readAsBytesSync();
    roboto.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await roboto.load();
  final arabic = FontLoader('Noto Sans Arabic')
    ..addFont(Future.value(ByteData.sublistView(File('test/fonts/NotoSansArabic-Bold.ttf').readAsBytesSync())));
  await arabic.load();
}

final theme = SheenThemeData.of(
  Brightness.light,
).copyWith(type: SheenType.material.withFamily('Roboto', fallback: const ['Noto Sans Arabic']));

/// Shows a toast on a 360 wide phone and returns where its parts are.
Future<({Rect toast, Rect message, Rect action, bool cut})> toastOn360(
  WidgetTester t,
  ({String message, String action}) words, {
  required TextDirection direction,
  required double scale,
}) async {
  t.view.physicalSize = const Size(360, 800);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    host(
      Builder(
        builder: (c) => GestureDetector(
          onTap: () => SheenToast.show(c, words.message, actionLabel: words.action, onAction: () {}),
          child: const Text('show'),
        ),
      ),
      direction: direction,
      textScale: scale,
      theme: theme,
    ),
  );
  await t.tap(find.text('show'));
  await t.pump(const Duration(milliseconds: 300));
  expect(t.takeException(), isNull);
  final parts = (
    toast: t.getRect(find.byKey(const ValueKey('sheen-toast'))),
    message: t.getRect(find.text(words.message)),
    action: t.getRect(find.byKey(const ValueKey('sheen-toast-action'))),
    cut: t.renderObject<RenderParagraph>(find.text(words.message)).didExceedMaxLines,
  );
  SheenToast.hide();
  return parts;
}

void main() {
  setUpAll(loadFonts);
  tearDown(SheenToast.hide);

  for (final (name, short, longer, direction) in [
    ('EN', en, long, TextDirection.ltr),
    ('AR', ar, arLong, TextDirection.rtl),
  ]) {
    testWidgets('$name at 100 %: a short message keeps its action in the row, whole', (t) async {
      final p = await toastOn360(t, short, direction: direction, scale: 1);
      expect(p.action.top, lessThan(p.message.bottom));
      expect(p.cut, isFalse);
    });

    testWidgets('$name at 100 %: a long message that would be cut beside the action gets the action under it, whole', (
      t,
    ) async {
      final p = await toastOn360(t, longer, direction: direction, scale: 1);
      expect(p.action.top, greaterThanOrEqualTo(p.message.bottom));
      expect(p.cut, isFalse);
    });
  }

  for (final (name, words, direction) in [('EN', en, TextDirection.ltr), ('AR', ar, TextDirection.rtl)]) {
    for (final scale in [2.0, 3.0]) {
      testWidgets('$name at ${(scale * 100).round()} %: the action goes under the message, inside the toast', (
        t,
      ) async {
        final p = await toastOn360(t, words, direction: direction, scale: scale);
        expect(p.action.top, greaterThanOrEqualTo(p.message.bottom));
        expect(p.toast.contains(p.action.topLeft), isTrue);
        expect(p.toast.contains(p.action.bottomRight - const Offset(1, 1)), isTrue);
        // at 200 % the whole message shows; at 300 % only the message's own line limit may cut it
        if (scale == 2) expect(p.cut, isFalse);
      });
    }
  }
}
