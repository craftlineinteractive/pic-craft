/// Pure math for the Resize tool: aspect lock, clamping and percentages.
abstract final class ResizeMath {
  /// Smallest accepted side, in pixels.
  static const int minSide = 1;

  /// Largest accepted side, in pixels.
  static const int maxSide = 20000;

  /// Clamps [value] to [minSide]..[maxSide].
  static int clampSide(int value) => value.clamp(minSide, maxSide);

  /// Source width after [quarterTurns] turns: odd turns swap the sides.
  static int orientedWidth(
    int originalWidth,
    int originalHeight,
    int quarterTurns,
  ) => quarterTurns.isOdd ? originalHeight : originalWidth;

  /// Source height after [quarterTurns] turns: odd turns swap the sides.
  static int orientedHeight(
    int originalWidth,
    int originalHeight,
    int quarterTurns,
  ) => quarterTurns.isOdd ? originalWidth : originalHeight;

  /// The height that keeps the oriented source ratio for [width].
  static int heightForWidth({
    required int width,
    required int originalWidth,
    required int originalHeight,
    int quarterTurns = 0,
  }) {
    final sourceWidth = orientedWidth(
      originalWidth,
      originalHeight,
      quarterTurns,
    );
    final sourceHeight = orientedHeight(
      originalWidth,
      originalHeight,
      quarterTurns,
    );
    if (sourceWidth <= 0) {
      return clampSide(sourceHeight);
    }
    return clampSide((width * sourceHeight / sourceWidth).round());
  }

  /// The width that keeps the oriented source ratio for [height].
  static int widthForHeight({
    required int height,
    required int originalWidth,
    required int originalHeight,
    int quarterTurns = 0,
  }) {
    final sourceWidth = orientedWidth(
      originalWidth,
      originalHeight,
      quarterTurns,
    );
    final sourceHeight = orientedHeight(
      originalWidth,
      originalHeight,
      quarterTurns,
    );
    if (sourceHeight <= 0) {
      return clampSide(sourceWidth);
    }
    return clampSide((height * sourceWidth / sourceHeight).round());
  }

  /// Width for [percent] of the oriented source width.
  static int widthForPercent(int orientedSourceWidth, double percent) =>
      clampSide((orientedSourceWidth * percent / 100).round());

  /// Height for [percent] of the oriented source height.
  static int heightForPercent(int orientedSourceHeight, double percent) =>
      clampSide((orientedSourceHeight * percent / 100).round());

  /// Percentage of [orientedSourceWidth] that [width] represents, rounded.
  static double percentForWidth(int width, int orientedSourceWidth) {
    if (orientedSourceWidth <= 0) {
      return 100;
    }
    return (width / orientedSourceWidth * 100).roundToDouble();
  }
}
