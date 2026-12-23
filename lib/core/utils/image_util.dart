import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

class ImageUtil {
  // These are the only photo preparation messages intended for riders.
  static const unreadablePhoto =
      'Could not read the selected image. Please select a valid photo.';
  static const unopenedPhoto =
      'Could not open the selected image. Please select it again.';
  static const smallerPhoto =
      'Please upload a clear, smaller photo of your document and try again.';
  static const int preferredUploadBytes = 200 * 1024;
  static const int maxUploadBytes = 500 * 1024;
  static const int _maximumLongEdge = 1280;
  static const int _maximumShortEdge = 720;
  static const int _minimumLongEdge = 1000;

  static Future<Uint8List> prepareDocumentForUpload(File file) async {
    Uint8List bytes;
    try {
      bytes = await file.readAsBytes();
    } on FileSystemException {
      throw const FormatException(unopenedPhoto);
    }
    return compute(compressDocument, bytes);
  }

  /// Prefers a readable JPEG at or below 200 KiB, retaining aspect ratio.
  /// High-detail images may use up to 500 KiB rather than sacrificing
  /// readable resolution or quality to the smaller target.
  static Uint8List compressDocument(Uint8List originalBytes) {
    img.Image? source;
    try {
      source = img.decodeImage(originalBytes);
    } on Exception {
      throw const FormatException(unreadablePhoto);
    }
    if (source == null) {
      throw const FormatException(unreadablePhoto);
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
    final originalShortEdge = math.min(source.width, source.height);
    // Fit the orientation-corrected image inside a 1280×720 landscape /
    // 720×1280 portrait box. Both dimensions are limited without upscaling.
    var longEdge = math.min(
      math.min(originalLongEdge, _maximumLongEdge),
      originalLongEdge * _maximumShortEdge ~/ originalShortEdge,
    );
    // For non-widescreen photos the 720p box can already require a
    // long edge below 1000px. Never try to enlarge those or reduce them
    // further just to meet the preferred file size.
    final minimumLongEdge = math.min(longEdge, _minimumLongEdge);

    // Keep the first candidate below the hard maximum. Iteration order
    // prefers the largest readable dimensions, then highest JPEG quality.
    // Continue seeking the smaller target without re-encoding the fallback.
    Uint8List? fallback;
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
        final bytes = img.encodeJpg(
          current,
          quality: quality,
          chroma: img.JpegChroma.yuv420,
        );
        if (bytes.length <= preferredUploadBytes) return bytes;
        if (fallback == null && bytes.length <= maxUploadBytes) {
          fallback = bytes;
        }
      }
      if (longEdge <= minimumLongEdge) break;
      longEdge = math.max(minimumLongEdge, (longEdge * 0.85).round());
    }
    if (fallback != null) return fallback;
    throw const FormatException(smallerPhoto);
  }
}
