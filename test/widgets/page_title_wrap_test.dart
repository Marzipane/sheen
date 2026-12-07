import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';

import '../helpers.dart';

// At the largest text sizes one word of a page's large title can be wider than a phone. Flutter breaks such a word at
// any letter; the large title wraps between words only. The test font draws every glyph a square, wider than real
// text, so these tests load what a phone draws: Roboto from the Flutter SDK and Noto Sans Arabic (test/fonts).

const largest = 3.1;
const en = 'Notifications';
const ar = 'الحجوزات';
const enTwo = 'Notification settings';
const arTwo = 'الحجوزات القادمة';

/// Two short words that each fit the line at the largest text, but not side by side.
const short = 'My day';

/// One word wider than a 375-point phone even at the smallest size a large title takes.
const huge = 'Pneumonoultramicroscopicsilicovolcanoconiosis';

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

/// The room a 375-point phone gives the large title: the page's 16-point insets and the title's 4 at each side.
const line = 375.0 - 2 * 16 - 2 * 4;

/// The large title, not the small one in the bar.
Finder large(String title) => find.descendant(of: find.byType(Scrollable), matching: find.text(title));

/// Shows a page titled [title] on a 375-point phone and returns its large title.
Future<RenderParagraph> titleOn375(
  WidgetTester t,
  String title, {
  double scale = largest,
  TextDirection direction = TextDirection.ltr,
}) async {
  t.view.physicalSize = const Size(1125, 2436);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    host(
      SheenPage(title: title, children: const [Text('Row')]),
      theme: theme,
      textScale: scale,
      direction: direction,
    ),
  );
  expect(t.takeException(), isNull);
  return t.renderObject<RenderParagraph>(large(title));
}

/// Word by word, the tops of the lines each word of [title] is drawn on: one top for a word on one line.
List<Set<double>> wordLines(RenderParagraph p, String title) => [
  for (final word in RegExp(r'\S+').allMatches(title))
    {
      for (final box in p.getBoxesForSelection(TextSelection(baseOffset: word.start, extentOffset: word.end)))
        box.top.roundToDouble(),
    },
];

/// The size the large title is set at.
double sizeOf(RenderParagraph p) => p.textScaler.scale(theme.type.largeTitle.fontSize!);

void main() {
  setUpAll(loadFonts);

  for (final (word, direction) in [(en, TextDirection.ltr), (ar, TextDirection.rtl)]) {
    testWidgets('at the largest text a word wider than the phone stays whole on one line, ${direction.name}', (
      t,
    ) async {
      final p = await titleOn375(t, word, direction: direction);
      expect(wordLines(p, word), [hasLength(1)], reason: 'the word is drawn on one line, not broken across two');
      // set smaller, but no smaller than the word needs: it takes nearly the whole line
      expect(sizeOf(p), lessThan(theme.type.largeTitle.fontSize! * largest));
      expect(sizeOf(p), greaterThan(theme.type.title.fontSize!));
      expect(p.getMaxIntrinsicWidth(double.infinity), inInclusiveRange(line * .95, line));
      expect(p.maxLines, isNull);
    });
  }

  testWidgets('screen readers hear the whole title as a header', (t) async {
    final semantics = t.ensureSemantics();
    await titleOn375(t, en);
    expect(find.bySemanticsLabel(en), findsOneWidget);
    expect(t.getSemantics(find.bySemanticsLabel(en)).flagsCollection.isHeader, isTrue);
    semantics.dispose();
  });

  for (final (title, direction) in [(enTwo, TextDirection.ltr), (arTwo, TextDirection.rtl)]) {
    testWidgets('a title of two long words wraps between them, each whole, ${direction.name}', (t) async {
      final p = await titleOn375(t, title, direction: direction);
      final words = wordLines(p, title);
      expect(words, everyElement(hasLength(1)), reason: 'each word is drawn on one line');
      expect(words.first.single, lessThan(words.last.single), reason: 'the second word starts the next line');
    });
  }

  testWidgets('words that each fit wrap between them at the size the text scale gives, as before', (t) async {
    final p = await titleOn375(t, short);
    final words = wordLines(p, short);
    expect(words, everyElement(hasLength(1)));
    expect(words.first.single, lessThan(words.last.single));
    expect(p.textScaler, const TextScaler.linear(largest));
    expect(p.maxLines, isNull);
    expect(p.overflow, TextOverflow.clip);
  });

  testWidgets('at the default text size a title whose words fit is unchanged', (t) async {
    final p = await titleOn375(t, en, scale: 1);
    expect(wordLines(p, en), [hasLength(1)]);
    expect(p.textScaler, TextScaler.noScaling);
    expect(p.maxLines, isNull);
    expect(p.overflow, TextOverflow.clip);
    final style = theme.type.largeTitle;
    expect(p.size.height, closeTo(style.fontSize! * style.height!, 1), reason: 'one line');
  });

  testWidgets('a word too wide even at the smallest size ends in an ellipsis on one line, heard whole', (t) async {
    final semantics = t.ensureSemantics();
    final p = await titleOn375(t, huge, scale: 1);
    expect(sizeOf(p), theme.type.title.fontSize, reason: "no smaller than a title's size");
    expect(p.maxLines, 1);
    expect(p.overflow, TextOverflow.ellipsis);
    expect(p.didExceedMaxLines, isTrue);
    expect(t.getSemantics(find.bySemanticsLabel(huge)).flagsCollection.isHeader, isTrue);
    semantics.dispose();
  });
}
