import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

/// Hosts [child] the way an app without Material would: a plain WidgetsApp with a SheenScope, the text direction,
/// text scale and Reduce Motion set above the navigator (as the platform sets them, so dialogs and sheets get them
/// too), and [child] at the top start of a page on the theme's background.
Widget host(
  Widget child, {
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
  SheenThemeData? theme,
  double textScale = 1,
  bool reduceMotion = false,
  SheenStrings strings = const SheenStrings(),
}) => WidgetsApp(
  color: const Color(0xFF000000),
  debugShowCheckedModeBanner: false,
  // WidgetsApp, unlike MaterialApp and CupertinoApp, adds no HeroController.
  navigatorObservers: [HeroController()],
  pageRouteBuilder: <T>(settings, builder) =>
      PageRouteBuilder<T>(settings: settings, pageBuilder: (context, _, _) => builder(context)),
  builder: (context, navigator) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale), disableAnimations: reduceMotion),
    child: Directionality(
      textDirection: direction,
      child: SheenScope(brightness: brightness, theme: theme, darkTheme: theme, strings: strings, child: navigator!),
    ),
  ),
  home: Builder(
    builder: (c) => ColoredBox(
      color: c.sheen.colors.background,
      child: Align(alignment: AlignmentDirectional.topStart, child: child),
    ),
  ),
);

/// Loads the fonts a phone draws text in: Roboto from the Flutter SDK and Noto Sans Arabic (test/fonts). The test font
/// draws every glyph a square, wider than real text, so tests of where text wraps load these first.
Future<void> loadPhoneFonts() async {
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

/// The light theme set in the fonts [loadPhoneFonts] loads.
final phoneFontTheme = SheenThemeData.of(
  Brightness.light,
).copyWith(type: SheenType.material.withFamily('Roboto', fallback: const ['Noto Sans Arabic']));

/// iOS's largest accessibility text size, about 3.1 times the default (Settings › Accessibility › Larger Text).
const largestTextScale = 3.1;

/// The words that the paragraphs under [within] split across lines, as "word" strings; none when every word keeps to
/// one line.
List<String> wordsSplit(WidgetTester t, Finder within) => [
  for (final paragraph in t.renderObjectList<RenderParagraph>(
    find.descendant(of: within, matching: find.byWidgetPredicate((w) => w is RichText)),
  ))
    for (final word in RegExp(r'\S+').allMatches(paragraph.text.toPlainText()))
      if (paragraph
              .getBoxesForSelection(TextSelection(baseOffset: word.start, extentOffset: word.end))
              .map((box) => box.top.round())
              .toSet()
              .length >
          1)
        word.group(0)!,
];
