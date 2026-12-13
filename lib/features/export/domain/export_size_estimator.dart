import 'export_format.dart';

/// MOCK output size estimate. No pixels are encoded in this phase.
abstract final class ExportSizeEstimator {
  /// Bytes for a [width] x [height] image in [format].
  ///
  /// JPG and WebP scale with [quality]; PNG ignores it. Replaced by the real
  /// encoder in the C-series.
  static int estimateBytes({
    required int width,
    required int height,
    required ExportFormat format,
    int quality = 90,
  }) {
    if (width <= 0 || height <= 0) {
      return 0;
    }
    final pixels = width * height;
    final qualityFactor = format.usesQuality ? quality / 90 : 1.0;
    final bytes = pixels * format.bytesPerPixel * qualityFactor;
    return bytes.round();
  }
}
