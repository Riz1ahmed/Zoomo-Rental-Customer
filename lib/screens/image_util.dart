import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

class ImageUtil {
  static const int maxUploadBytes = 200 * 1024;
  static const int _maximumLongEdge = 1800;
  static const int _minimumLongEdge = 1000;

  static Future<Uint8List> prepareDocumentForUpload(File file) async {
    final bytes = await file.readAsBytes();
    return compute(compressDocument, bytes);
  }

  /// Encodes a readable JPEG below the upload limit, retaining the original
  /// aspect ratio and preferring larger dimensions and higher quality.
  static Uint8List compressDocument(Uint8List originalBytes) {
    var source = img.decodeImage(originalBytes);
    if (source == null) {
      throw const FormatException('Could not read the selected image.');
    }

    if (source.exif.imageIfd.hasOrientation &&
        source.exif.imageIfd.orientation != 1) {
      source = img.bakeOrientation(source);
    }
    // Remove camera metadata after applying the orientation.
    source.exif = img.ExifData();

    if (source.hasAlpha) {
      final background = img.Image(width: source.width, height: source.height);
      img.fill(background, color: img.ColorRgb8(255, 255, 255));
      source = img.compositeImage(background, source);
    }

    final originalLongEdge = math.max(source.width, source.height);
    var longEdge = math.min(originalLongEdge, _maximumLongEdge);
    final minimumLongEdge = math.min(originalLongEdge, _minimumLongEdge);

    while (true) {
      final current = originalLongEdge == longEdge
          ? source
          : img.copyResize(
              source,
              width: source.width >= source.height ? longEdge : null,
              height: source.height > source.width ? longEdge : null,
              interpolation: img.Interpolation.average,
            );
      for (final quality in [86, 78, 70, 62, 55]) {
        final bytes = img.encodeJpg(current,
            quality: quality, chroma: img.JpegChroma.yuv420);
        if (bytes.length <= maxUploadBytes) return bytes;
      }
      if (longEdge <= minimumLongEdge) break;
      longEdge = math.max(minimumLongEdge, (longEdge * 0.85).round());
    }
    throw const FormatException(
      'This image could not be reduced to 200 KB at usable quality. '
      'Please take a clear photo in good lighting and try again.',
    );
  }
}
