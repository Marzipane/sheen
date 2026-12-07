import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheen/sheen.dart';
import 'package:sheen/src/glass/color_matrix.dart';

import '../helpers.dart';

/// An image that is ready at once, so the tile shows it on its first frame.
class _ReadyImage extends ImageProvider<_ReadyImage> {
  const _ReadyImage(this.image);

  final ui.Image image;

  @override
  Future<_ReadyImage> obtainKey(ImageConfiguration configuration) => SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(_ReadyImage key, ImageDecoderCallback decode) =>
      OneFrameImageStreamCompleter(SynchronousFuture(ImageInfo(image: image.clone())));
}

/// An image that never arrives, so the tile stays in its loading state.
class _PendingImage extends ImageProvider<_PendingImage> {
  const _PendingImage();

  @override
  Future<_PendingImage> obtainKey(ImageConfiguration configuration) => SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(_PendingImage key, ImageDecoderCallback decode) =>
      OneFrameImageStreamCompleter(Completer<ImageInfo>().future);
}

const _pending = _PendingImage();

/// Two photos with captions, one without, and the add tile: four cells, two rows.
Widget _grid({
  TextDirection direction = TextDirection.ltr,
  Brightness brightness = Brightness.light,
  ImageProvider image = _pending,
  VoidCallback? onAdd,
  bool skeleton = false,
  double textScale = 1,
}) {
  final grid = SizedBox(
    width: 360,
    child: SheenPhotoGrid(
      children: [
        SheenPhotoThumbnail(image: image, caption: 'Kitchen'),
        SheenPhotoThumbnail(image: image, caption: 'Bathroom'),
        SheenPhotoThumbnail(image: image, semanticLabel: 'Photo 3'),
        SheenPhotoAddThumbnail(semanticLabel: 'Take a photo', onTap: onAdd),
      ],
    ),
  );
  return host(
    skeleton ? SheenSkeletonScope(label: 'Loading', child: grid) : grid,
    direction: direction,
    brightness: brightness,
    textScale: textScale,
  );
}

final _tiles = find.byWidgetPredicate((w) => w is SheenPhotoThumbnail || w is SheenPhotoAddThumbnail);

SheenColors _colors(Brightness b) => b == Brightness.light ? SheenColors.light() : SheenColors.dark();

/// The caption chip around [text]: its decorated box.
Finder _chip(String text) => find.ancestor(of: find.text(text), matching: find.byType(DecoratedBox)).first;

void main() {
  group('SheenPhotoGrid', () {
    for (final dir in TextDirection.values) {
      testWidgets('three equal square columns, 8 apart across and down, from the start (${dir.name})', (t) async {
        await t.pumpWidget(_grid(direction: dir));
        expect(t.takeException(), isNull);
        final grid = t.getRect(find.byType(SheenPhotoGrid));
        final cells = [for (var i = 0; i < 4; i++) t.getRect(_tiles.at(i))];
        const side = (360 - 2 * 8) / 3;
        for (final c in cells) {
          expect(c.width, moreOrLessEquals(side, epsilon: .01));
          expect(c.height, moreOrLessEquals(side, epsilon: .01));
        }
        final ltr = dir == TextDirection.ltr;
        // the first row: three across, 8 apart, the first at the start
        expect(ltr ? cells[0].left : grid.right - cells[0].right, ltr ? grid.left : 0);
        final across = ltr ? cells[1].left - cells[0].right : cells[0].left - cells[1].right;
        expect(across, moreOrLessEquals(8, epsilon: .01));
        expect(cells[2].top, cells[0].top);
        // the fourth on a row of its own, 8 down, at the start
        expect(cells[3].top - cells[0].bottom, moreOrLessEquals(8, epsilon: .01));
        expect(ltr ? cells[3].left : cells[3].right, ltr ? cells[0].left : cells[0].right);
        expect(grid.height, moreOrLessEquals(2 * side + 8, epsilon: .01));
      });
    }

    testWidgets('an empty grid takes no room', (t) async {
      await t.pumpWidget(host(const SizedBox(width: 360, child: SheenPhotoGrid(children: []))));
      expect(t.getSize(find.byType(SheenPhotoGrid)).height, 0);
    });
  });

  group('SheenPhotoThumbnail', () {
    testWidgets('clipped to 14-point corners', (t) async {
      await t.pumpWidget(_grid());
      final clip = t.widget<ClipRRect>(
        find.descendant(of: find.byType(SheenPhotoThumbnail).first, matching: find.byType(ClipRRect)),
      );
      expect(clip.borderRadius, BorderRadius.circular(14));
    });

    for (final dir in TextDirection.values) {
      testWidgets('the caption chip: 10.5/700 white on black at 45 %, 2 and 6 inside, radius 6, 6 from the start and '
          'the foot (${dir.name})', (t) async {
        await t.pumpWidget(_grid(direction: dir));
        final style = t.widget<Text>(find.text('Kitchen')).style!;
        expect((style.fontSize, style.fontWeight, style.color), (10.5, FontWeight.w700, SheenOnPhoto.text));
        final chip = _chip('Kitchen');
        final deco = t.widget<DecoratedBox>(chip).decoration as BoxDecoration;
        expect(deco.color, const Color.fromRGBO(0, 0, 0, .45));
        expect(deco.borderRadius, BorderRadius.circular(6));
        final box = t.getRect(chip);
        final text = t.getRect(find.text('Kitchen'));
        expect(text.top - box.top, 2);
        expect(box.bottom - text.bottom, 2);
        expect(text.left - box.left, 6);
        expect(box.right - text.right, 6);
        final tile = t.getRect(find.byType(SheenPhotoThumbnail).first);
        expect(tile.bottom - box.bottom, 6);
        if (dir == TextDirection.ltr) {
          expect(box.left - tile.left, 6);
        } else {
          expect(tile.right - box.right, 6);
        }
      });
    }

    testWidgets('a long caption ends in an ellipsis inside the tile, also at large text', (t) async {
      for (final scale in [1.0, 2.0]) {
        await t.pumpWidget(
          host(
            const SizedBox(
              width: 120,
              height: 120,
              child: SheenPhotoThumbnail(image: _pending, caption: 'The kitchen cupboards and the oven'),
            ),
            textScale: scale,
          ),
        );
        expect(t.takeException(), isNull, reason: '$scale');
        final text = t.widget<Text>(find.text('The kitchen cupboards and the oven'));
        expect((text.maxLines, text.overflow), (1, TextOverflow.ellipsis));
        final tile = t.getRect(find.byType(SheenPhotoThumbnail));
        final chip = t.getRect(_chip('The kitchen cupboards and the oven'));
        expect(chip.right, lessThanOrEqualTo(tile.right - 6), reason: '$scale');
      }
    });

    testWidgets('the placeholder gradient of SheenImagePlaceholder while the photo loads', (t) async {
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
      await t.pumpWidget(_grid());
      final drawn = find.descendant(
        of: find.byType(SheenPhotoThumbnail).first,
        matching: find.byWidgetPredicate(
          (w) => w is DecoratedBox && w.decoration is BoxDecoration && (w.decoration as BoxDecoration).gradient != null,
        ),
      );
      expect((t.widget<DecoratedBox>(drawn).decoration as BoxDecoration).gradient, expected);
      expect(t.getSize(drawn), t.getSize(find.byType(SheenPhotoThumbnail).first), reason: 'it fills the tile');
    });

    testWidgets('a loaded photo dims in the dark theme as SheenPhotoCard\'s does; the caption keeps its white', (
      t,
    ) async {
      final image = (await t.runAsync(() => createTestImage(width: 4, height: 4)))!;
      ColorFiltered? dim() {
        final f = find.ancestor(of: find.byType(RawImage).first, matching: find.byType(ColorFiltered));
        return f.evaluate().isEmpty ? null : t.widget<ColorFiltered>(f.first);
      }

      await t.pumpWidget(_grid(image: _ReadyImage(image)));
      expect(find.byType(RawImage), findsNWidgets(3));
      expect(dim(), isNull, reason: 'light: the photo as it is');
      await t.pumpWidget(_grid(image: _ReadyImage(image), brightness: Brightness.dark));
      expect(dim()!.colorFilter, ColorFilter.matrix(sheenColorMatrix(saturation: .9, brightness: .78)));
      expect(find.ancestor(of: find.text('Kitchen'), matching: find.byType(ColorFiltered)), findsNothing);
      image.dispose();
    });

    testWidgets('a screen reader hears the caption, or the semantic label in its place, as an image', (t) async {
      final h = t.ensureSemantics();
      await t.pumpWidget(_grid());
      for (final label in ['Kitchen', 'Bathroom', 'Photo 3']) {
        final node = t.getSemantics(find.bySemanticsLabel(label)).getSemanticsData();
        expect(node.flagsCollection.isImage, isTrue, reason: label);
        expect(node.flagsCollection.isButton, isFalse, reason: label);
      }
      h.dispose();
    });

    testWidgets('with onTap it is a button that takes the tap; a semantic label wins over the caption', (t) async {
      final h = t.ensureSemantics();
      var taps = 0;
      await t.pumpWidget(
        host(
          SizedBox.square(
            dimension: 120,
            child: SheenPhotoThumbnail(
              image: _pending,
              caption: 'Kitchen',
              semanticLabel: 'Kitchen, before',
              onTap: () => taps++,
            ),
          ),
        ),
      );
      final node = t.getSemantics(find.bySemanticsLabel('Kitchen, before')).getSemanticsData();
      expect(node.flagsCollection.isButton, isTrue);
      expect(node.hasAction(SemanticsAction.tap), isTrue);
      expect(find.bySemanticsLabel('Kitchen'), findsNothing);
      await t.tap(find.byType(SheenPhotoThumbnail));
      await t.pumpAndSettle();
      expect(taps, 1);
      h.dispose();
    });
  });

  group('SheenPhotoAddThumbnail', () {
    testWidgets('the tonal fill with 14-point corners, a 25-point camera in the accent text colour, centred', (
      t,
    ) async {
      for (final b in Brightness.values) {
        await t.pumpWidget(_grid(brightness: b, onAdd: () {}));
        final add = find.byType(SheenPhotoAddThumbnail);
        final fill = find.descendant(
          of: add,
          matching: find.byWidgetPredicate((w) => w is DecoratedBox && w.decoration is BoxDecoration),
        );
        final deco = t.widget<DecoratedBox>(fill.first).decoration as BoxDecoration;
        expect(deco.color, _colors(b).fillTonalOnMuted, reason: '$b');
        expect(deco.borderRadius, BorderRadius.circular(14), reason: '$b');
        expect(t.getRect(fill.first), t.getRect(add), reason: 'it fills its cell');
        final glyph = t.widget<SheenIcon>(find.descendant(of: add, matching: find.byType(SheenIcon)));
        expect((glyph.name, glyph.size, glyph.color), (SheenIcons.camera, 25, _colors(b).accentText), reason: '$b');
        expect(t.getCenter(find.byType(SheenIcon)), t.getCenter(add), reason: '$b');
      }
    });

    testWidgets('a button with its label that calls onTap; with onTap null it dims and offers no tap', (t) async {
      final h = t.ensureSemantics();
      var adds = 0;
      await t.pumpWidget(_grid(onAdd: () => adds++));
      final node = t.getSemantics(find.bySemanticsLabel('Take a photo')).getSemanticsData();
      expect(node.flagsCollection.isButton, isTrue);
      expect(node.hasAction(SemanticsAction.tap), isTrue);
      await t.tap(find.byType(SheenPhotoAddThumbnail));
      await t.pumpAndSettle();
      expect(adds, 1);
      await t.pumpWidget(_grid());
      final dim = t.widget<Opacity>(
        find.descendant(of: find.byType(SheenPhotoAddThumbnail), matching: find.byType(Opacity)).first,
      );
      expect(dim.opacity, SheenOpacity.disabled);
      expect(
        t.getSemantics(find.bySemanticsLabel('Take a photo')).getSemanticsData().hasAction(SemanticsAction.tap),
        isFalse,
      );
      h.dispose();
    });

    testWidgets('another glyph in its place', (t) async {
      await t.pumpWidget(
        host(
          SizedBox.square(
            dimension: 100,
            child: SheenPhotoAddThumbnail(semanticLabel: 'Add a photo', icon: SheenIcons.image, onTap: () {}),
          ),
        ),
      );
      expect(t.widget<SheenIcon>(find.byType(SheenIcon)).name, SheenIcons.image);
    });
  });

  testWidgets('inside a SheenSkeletonScope every tile is a block of its cell with 14-point corners, silent', (t) async {
    final h = t.ensureSemantics();
    await t.pumpWidget(_grid(onAdd: () {}));
    final live = t.getSize(find.byType(SheenPhotoGrid));
    await t.pumpWidget(_grid(onAdd: () {}, skeleton: true));
    expect(t.getSize(find.byType(SheenPhotoGrid)), live);
    final blocks = find.byKey(const ValueKey('sheen-skeleton-block'));
    expect(blocks, findsNWidgets(4));
    for (var i = 0; i < 4; i++) {
      expect(t.getRect(blocks.at(i)), t.getRect(_tiles.at(i)));
      final shape =
          (t
                      .widget<DecoratedBox>(
                        find.descendant(of: blocks.at(i), matching: find.byType(DecoratedBox)).first,
                      )
                      .decoration
                  as ShapeDecoration)
              .shape;
      expect(shape, RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)));
    }
    for (final label in ['Kitchen', 'Photo 3', 'Take a photo']) {
      expect(find.bySemanticsLabel(label), findsNothing, reason: label);
    }
    h.dispose();
  });
}
