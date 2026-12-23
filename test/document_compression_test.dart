import 'dart:math';
import 'dart:typed_data';

import 'package:ebike_customer/core/utils/image_util.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  test('Compresses a portrait document to a readable-size JPEG', () {
    final document = img.Image(width: 2480, height: 3508);
    img.fill(document, color: img.ColorRgb8(248, 248, 245));
    for (var y = 160; y < 3360; y += 84) {
      img.drawString(
        document,
        'Sample document: 1234567890 Address and name',
        x: 120,
        y: y,
        font: img.arial48,
        color: img.ColorRgb8(20, 20, 20),
      );
    }

    final compressed = ImageUtil.compressDocument(img.encodePng(document));
    final decoded = img.decodeJpg(compressed)!;
    expect(
      compressed.length,
      lessThanOrEqualTo(ImageUtil.preferredUploadBytes),
    );
    expect(decoded.width, 720);
    expect(decoded.height, 1018);
    expect(decoded.width / decoded.height, closeTo(2480 / 3508, 0.002));
  });

  test('Converts PNG to JPEG without enlarging a small image', () {
    final image = img.Image(width: 640, height: 480, numChannels: 4);
    img.fill(image, color: img.ColorRgba8(0, 0, 0, 0));
    final compressed = ImageUtil.compressDocument(img.encodePng(image));
    final decoded = img.decodeJpg(compressed)!;
    expect(decoded.width, 640);
    expect(decoded.height, 480);
    expect(decoded.getPixel(0, 0).r, greaterThan(240));
    expect(
      compressed.length,
      lessThanOrEqualTo(ImageUtil.preferredUploadBytes),
    );
  });

  test('Keeps the correct camera orientation in the JPEG', () {
    final image = img.Image(width: 640, height: 480);
    image.exif.imageIfd.orientation = 6;
    final compressed = ImageUtil.compressDocument(img.encodeJpg(image));
    final decoded = img.decodeJpg(compressed)!;
    expect(decoded.width, 480);
    expect(decoded.height, 640);
    expect(decoded.exif.imageIfd.orientation, isNull);
  });

  for (final (width, height, outputWidth, outputHeight) in [
    (1920, 1080, 1280, 720),
    (1080, 1920, 720, 1280),
    (1600, 1200, 960, 720),
    (1200, 1600, 720, 960),
    (1600, 1600, 720, 720),
    (960, 540, 960, 540),
    (720, 720, 720, 720),
    (719, 1000, 719, 1000),
  ]) {
    test(
      'Fits ${width}x$height to ${outputWidth}x$outputHeight without distortion',
      () {
        final image = img.Image(width: width, height: height);
        final output = ImageUtil.compressDocument(img.encodeJpg(image));
        final decoded = img.decodeJpg(output)!;
        expect(decoded.width, outputWidth);
        expect(decoded.height, outputHeight);
        expect(
          output.length,
          lessThanOrEqualTo(ImageUtil.preferredUploadBytes),
        );
      },
    );
  }

  test('Applies 720p box after large camera orientation is baked', () {
    final image = img.Image(width: 1600, height: 1200);
    image.exif.imageIfd.orientation = 6;
    final decoded = img.decodeJpg(
      ImageUtil.compressDocument(img.encodeJpg(image)),
    )!;
    expect(decoded.width, 720);
    expect(decoded.height, 960);
    expect(decoded.exif.imageIfd.orientation, isNull);
  });

  img.Image detailedDocument(int dimension) {
    final random = Random(42);
    final image = img.Image(width: dimension, height: dimension);
    for (var y = 0; y < image.height; y++) {
      for (var x = 0; x < image.width; x++) {
        final n = random.nextInt(256);
        image.setPixelRgb(x, y, n, n, n);
      }
    }
    for (var y = 80; y < dimension - 70; y += 55) {
      img.drawString(
        image,
        '12345 Sample document',
        x: 60,
        y: y,
        font: img.arial24,
        color: img.ColorRgb8(0, 0, 0),
      );
    }
    return image;
  }

  test(
    'Previously rejected 1000px detailed image now fits 720p and bounded cap',
    () {
      final image = detailedDocument(1000);
      final oldFloor = img.encodeJpg(
        image,
        quality: 55,
        chroma: img.JpegChroma.yuv420,
      );
      expect(oldFloor.length, greaterThan(ImageUtil.preferredUploadBytes));
      final compressed = ImageUtil.compressDocument(img.encodePng(image));
      final decoded = img.decodeJpg(compressed)!;
      expect(decoded.width, 720);
      expect(decoded.height, 720);
      expect(compressed.length, lessThanOrEqualTo(ImageUtil.maxUploadBytes));
    },
  );

  test('Already-720p high-detail image keeps dimensions and quality floor using fallback', () {
    final image = detailedDocument(720);
    final floor = img.encodeJpg(
      image,
      quality: 55,
      chroma: img.JpegChroma.yuv420,
    );
    expect(floor.length, greaterThan(ImageUtil.preferredUploadBytes));
    final compressed = ImageUtil.compressDocument(img.encodePng(image));
    final decoded = img.decodeJpg(compressed)!;
    expect(compressed.length, greaterThan(ImageUtil.preferredUploadBytes));
    expect(compressed.length, lessThanOrEqualTo(ImageUtil.maxUploadBytes));
    expect(decoded.width, 720);
    expect(decoded.height, 720);
    final expected = [86, 78, 70, 62, 55]
        .map(
          (quality) => img.encodeJpg(
            image,
            quality: quality,
            chroma: img.JpegChroma.yuv420,
          ),
        )
        .firstWhere((bytes) => bytes.length <= ImageUtil.maxUploadBytes);
    expect(compressed, expected);
  });

  test('Rejects an invalid image', () {
    expect(
      () => ImageUtil.compressDocument(Uint8List.fromList([1, 2, 3])),
      throwsFormatException,
    );
  });
}
