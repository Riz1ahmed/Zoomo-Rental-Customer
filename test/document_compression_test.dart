import 'dart:typed_data';

import 'package:ebike_customer/core/utils/image_util.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  test('Compresses a portrait document to a readable-size JPEG', () {
    final document = img.Image(width: 2480, height: 3508);
    img.fill(document, color: img.ColorRgb8(248, 248, 245));
    for (var y = 160; y < 3360; y += 84) {
      img.drawString(document, 'Sample document: 1234567890 Address and name',
          x: 120, y: y, font: img.arial48, color: img.ColorRgb8(20, 20, 20));
    }

    final compressed = ImageUtil.compressDocument(img.encodePng(document));
    final decoded = img.decodeJpg(compressed)!;
    expect(compressed.length, lessThanOrEqualTo(ImageUtil.maxUploadBytes));
    expect(decoded.height, inInclusiveRange(1000, 1800));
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
    expect(compressed.length, lessThanOrEqualTo(ImageUtil.maxUploadBytes));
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

  test('Rejects an invalid image', () {
    expect(() => ImageUtil.compressDocument(Uint8List.fromList([1, 2, 3])),
        throwsFormatException);
  });
}
