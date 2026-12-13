/// Pure math for the Resize tool: aspect lock, clamping and percentages.
abstract final class ResizeMath {
  /// Smallest accepted side, in pixels.
  static const int minSide = 1;

  /// Largest accepted side, in pixels.
  static const int maxSide = 20000;

  /// Clamps [value] to [minSide]..[maxSide].
  static int clampSide(int value) => value.clamp(minSide, maxSide);

  /// The height that keeps the source ratio for [width].
  static int heightForWidth({
    required int width,
    required int originalWidth,
    required int originalHeight,
  }) {
    if (originalWidth <= 0) {
      return clampSide(originalHeight);
    }
    final ratio = originalWidth / originalHeight;
    return clampSide((width / ratio).round());
  }

  /// The width that keeps the source ratio for [height].
  static int widthForHeight({
    required int height,
    required int originalWidth,
    required int originalHeight,
  }) {
    if (originalHeight <= 0) {
      return clampSide(originalWidth);
    }
    final ratio = originalWidth / originalHeight;
    return clampSide((height * ratio).round());
  }

  /// Width for [percent] of [originalWidth].
  static int widthForPercent(int originalWidth, double percent) =>
      clampSide((originalWidth * percent / 100).round());

  /// Height for [percent] of [originalHeight].
  static int heightForPercent(int originalHeight, double percent) =>
      clampSide((originalHeight * percent / 100).round());

  /// Percentage of [originalWidth] that [width] represents.
  static double percentForWidth(int width, int originalWidth) {
    if (originalWidth <= 0) {
      return 100;
    }
    return (width / originalWidth * 100).roundToDouble();
  }
}
