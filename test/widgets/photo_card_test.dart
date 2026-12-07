import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';
import 'package:sheen/src/glass/color_matrix.dart';

import '../helpers.dart';

/// An image that is ready at once, so the card shows it on its first frame.
class _ReadyImage extends ImageProvider<_ReadyImage> {
  const _ReadyImage(this.image);

  final ui.Image image;

  @override
  Future<_ReadyImage> obtainKey(ImageConfiguration configuration) => SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(_ReadyImage key, ImageDecoderCallback decode) =>
      OneFrameImageStreamCompleter(SynchronousFuture(ImageInfo(image: image.clone())));
}

/// An image that never arrives, so the card stays in its loading state.
class _PendingImage extends ImageProvider<_PendingImage> {
  const _PendingImage();

  @override
  Future<_PendingImage> obtainKey(ImageConfiguration configuration) => SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(_PendingImage key, ImageDecoderCallback decode) =>
      OneFrameImageStreamCompleter(Completer<ImageInfo>().future);
}

const _pending = _PendingImage();

Widget card({
  ImageProvider image = _pending,
  String title = 'Living room',
  String? subtitle = '3 items',
  double? height,
  VoidCallback? onTap,
}) => SizedBox(
  width: 360,
  child: height == null
      ? SheenPhotoCard(image: image, title: title, subtitle: subtitle, onTap: onTap)
      : SheenPhotoCard(image: image, title: title, subtitle: subtitle, height: height, onTap: onTap),
);

Finder get placeholder => find.byKey(const ValueKey('sheen-photo-card-placeholder'));

void main() {
  test('the photo radius token holds 20, the mockup\'s --sheen-radius-photo', () {
    expect(SheenRadius.photo, 20);
  });

  testWidgets('120 high by default, clipped to SheenRadius.photo, the text 16 in from the foot\'s start', (t) async {
    await t.pumpWidget(host(card()));
    final box = t.getRect(find.byType(SheenPhotoCard));
    expect(box.size, const Size(360, 120));
    final clip = t.widget<ClipRRect>(
      find.descendant(of: find.byType(SheenPhotoCard), matching: find.byType(ClipRRect)),
    );
    expect(clip.borderRadius, BorderRadius.circular(SheenRadius.photo));
    final title = t.getRect(find.text('Living room'));
    final line = t.getRect(find.text('3 items'));
    expect(title.left - box.left, SheenSpace.l);
    expect(line.left - box.left, SheenSpace.l);
    expect(box.bottom - line.bottom, SheenSpace.l);
    expect(line.top, moreOrLessEquals(title.bottom, epsilon: .01), reason: 'the line sits right under the title');
  });

  testWidgets('a set height', (t) async {
    await t.pumpWidget(host(card(height: 220)));
    expect(t.getSize(find.byType(SheenPhotoCard)).height, 220);
  });

  testWidgets('without a line the title sits 16 over the foot', (t) async {
    await t.pumpWidget(host(card(subtitle: null)));
    final box = t.getRect(find.byType(SheenPhotoCard));
    expect(box.bottom - t.getRect(find.text('Living room')).bottom, SheenSpace.l);
  });

  testWidgets('the title is 17/600 and the line 13, both in the on-photo text colour, in both themes', (t) async {
    for (final b in Brightness.values) {
      await t.pumpWidget(host(card(), brightness: b));
      final title = t.widget<Text>(find.text('Living room')).style!;
      final line = t.widget<Text>(find.text('3 items')).style!;
      expect((title.fontSize, title.fontWeight, title.color), (17, FontWeight.w600, SheenOnPhoto.text), reason: '$b');
      expect((line.fontSize, line.fontWeight, line.color), (13, FontWeight.w400, SheenOnPhoto.text), reason: '$b');
    }
  });

  testWidgets('a darkened foot: the on-photo scrim from 28 over the text down to the foot, the full width', (t) async {
    await t.pumpWidget(host(card()));
    final scrim = find.byWidgetPredicate(
      (w) =>
          w is DecoratedBox &&
          w.decoration is BoxDecoration &&
          (w.decoration as BoxDecoration).gradient == SheenOnPhoto.scrim,
    );
    expect(scrim, findsOneWidget);
    final box = t.getRect(find.byType(SheenPhotoCard));
    final foot = t.getRect(scrim);
    expect((foot.left, foot.right, foot.bottom), (box.left, box.right, box.bottom));
    expect(t.getRect(find.text('Living room')).top - foot.top, 28);
    // drawn under the text: it comes first in paint order
    final under = t.widget(scrim), over = t.widget(find.text('Living room'));
    final order = find.byWidgetPredicate((w) => identical(w, under) || identical(w, over));
    expect(identical(t.widget(order.first), under), isTrue);
  });

  test('the scrim is the one SheenCityTile darkens its foot with', () {
    expect(
      SheenOnPhoto.scrim,
      const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0x00000000), Color(0xB8000000)],
      ),
    );
  });

  testWidgets('the placeholder gradient while the image loads', (t) async {
    await t.pumpWidget(host(card()));
    expect(placeholder, findsOneWidget);
    // the same gradient as SheenImagePlaceholder draws
    await t.pumpWidget(host(const SizedBox(width: 40, height: 40, child: SheenImagePlaceholder())));
    final expected =
        (t
                    .widget<DecoratedBox>(
                      find
                          .descendant(of: find.byType(SheenImagePlaceholder), matching: find.byType(DecoratedBox))
                          .first,
                    )
                    .decoration
                as BoxDecoration)
            .gradient;
    await t.pumpWidget(host(card()));
    final drawn = (t.widget<DecoratedBox>(placeholder).decoration as BoxDecoration).gradient;
    expect(drawn, expected);
    expect(t.getSize(placeholder), const Size(360, 120), reason: 'it fills the card');
  });

  testWidgets('the placeholder when the image fails', (t) async {
    await t.pumpWidget(host(card(image: MemoryImage(Uint8List.fromList([1, 2, 3])))));
    await t.pumpAndSettle();
    expect(placeholder, findsOneWidget);
    expect(find.byType(RawImage), findsNothing);
  });

  testWidgets('a loaded photo replaces the placeholder; the dark theme dims it to 78 %, as the mockup\'s filter', (
    t,
  ) async {
    final image = (await t.runAsync(() => createTestImage(width: 4, height: 4)))!;
    ColorFiltered? dim() {
      final f = find.ancestor(of: find.byType(RawImage), matching: find.byType(ColorFiltered));
      return f.evaluate().isEmpty ? null : t.widget<ColorFiltered>(f.first);
    }

    await t.pumpWidget(host(card(image: _ReadyImage(image))));
    expect(find.byType(RawImage), findsOneWidget);
    expect(placeholder, findsNothing);
    expect(dim(), isNull, reason: 'light: the photo as it is');
    await t.pumpWidget(host(card(image: _ReadyImage(image)), brightness: Brightness.dark));
    expect(dim()!.colorFilter, ColorFilter.matrix(sheenColorMatrix(saturation: .9, brightness: .78)));
    // the text over it keeps its white
    expect(find.ancestor(of: find.text('Living room'), matching: find.byType(ColorFiltered)), findsNothing);
    image.dispose();
  });

  testWidgets('a screen reader hears the title and the line as one label', (t) async {
    final h = t.ensureSemantics();
    await t.pumpWidget(host(card()));
    expect(find.bySemanticsLabel('Living room, 3 items'), findsOneWidget);
    expect(find.bySemanticsLabel('Living room'), findsNothing);
    final node = t.getSemantics(find.bySemanticsLabel('Living room, 3 items')).getSemanticsData();
    expect(node.flagsCollection.isButton, isFalse, reason: 'without onTap it is not a button');
    h.dispose();
  });

  testWidgets('with onTap it is a button that takes the tap', (t) async {
    final h = t.ensureSemantics();
    var taps = 0;
    await t.pumpWidget(host(card(onTap: () => taps++)));
    final node = t.getSemantics(find.bySemanticsLabel('Living room, 3 items')).getSemanticsData();
    expect(node.flagsCollection.isButton, isTrue);
    expect(node.hasAction(SemanticsAction.tap), isTrue);
    await t.tap(find.byType(SheenPhotoCard));
    await t.pumpAndSettle();
    expect(taps, 1);
    expect(find.byType(SheenPressable), findsOneWidget);
    h.dispose();
  });

  testWidgets('right to left the text sits at the start, the right, 16 in', (t) async {
    await t.pumpWidget(host(card(), direction: TextDirection.rtl));
    final box = t.getRect(find.byType(SheenPhotoCard));
    expect(box.right - t.getRect(find.text('Living room')).right, SheenSpace.l);
    expect(box.right - t.getRect(find.text('3 items')).right, SheenSpace.l);
  });

  testWidgets('at the largest text the card grows to hold its text instead of cutting it', (t) async {
    await t.pumpWidget(host(card(title: 'Living room and kitchen'), textScale: 3.1));
    expect(t.takeException(), isNull);
    final box = t.getRect(find.byType(SheenPhotoCard));
    expect(box.height, greaterThan(120));
    expect(box.bottom - t.getRect(find.text('3 items')).bottom, SheenSpace.l);
    expect(t.getRect(find.text('Living room and kitchen')).top - box.top, SheenSpace.l, reason: 'padding 16 on top');
  });
}
