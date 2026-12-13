/// Pure preview math. Mirrors the CSS filter formulas of the mockup script.
abstract final class EditorPreviewFilters {
  /// A 5x4 color matrix for Flutter, or null when every value is default.
  ///
  /// The matrix applies brightness, then contrast, then saturation, the same
  /// order as the mockup's CSS filter string.
  static List<double>? colorMatrix({
    double brightness = 0,
    double contrast = 0,
    double saturation = 0,
  }) {
    if (brightness == 0 && contrast == 0 && saturation == 0) {
      return null;
    }
    final brightnessFactor = (100 + brightness * 0.5) / 100;
    final contrastFactor = (100 + contrast * 0.5) / 100;
    final saturateFactor = (100 + saturation) / 100;

    // Column vector convention: the right-most matrix runs first.
    var matrix = brightnessMatrix(brightnessFactor);
    matrix = multiply(contrastMatrix(contrastFactor), matrix);
    matrix = multiply(saturationMatrix(saturateFactor), matrix);
    return matrix;
  }

  /// Identity color matrix.
  static const List<double> identity = <double>[
    1, 0, 0, 0, 0, //
    0, 1, 0, 0, 0, //
    0, 0, 1, 0, 0, //
    0, 0, 0, 1, 0, //
  ];

  /// Brightness per the CSS formula: each channel times [factor].
  static List<double> brightnessMatrix(double factor) => <double>[
    factor, 0, 0, 0, 0, //
    0, factor, 0, 0, 0, //
    0, 0, factor, 0, 0, //
    0, 0, 0, 1, 0, //
  ];

  /// Contrast per the CSS formula: out = c * in + 0.5 * (1 - c).
  static List<double> contrastMatrix(double factor) {
    final offset = (0.5 - 0.5 * factor) * 255;
    return <double>[
      factor, 0, 0, 0, offset, //
      0, factor, 0, 0, offset, //
      0, 0, factor, 0, offset, //
      0, 0, 0, 1, 0, //
    ];
  }

  /// Saturation matrix with the CSS luminance constants.
  static List<double> saturationMatrix(double factor) {
    final inverse = 1 - factor;
    final red = 0.213 * inverse;
    final green = 0.715 * inverse;
    final blue = 0.072 * inverse;
    return <double>[
      red + factor, green, blue, 0, 0, //
      red, green + factor, blue, 0, 0, //
      red, green, blue + factor, 0, 0, //
      0, 0, 0, 1, 0, //
    ];
  }

  /// Multiplies matrix [a] by [b], so [b] runs first.
  static List<double> multiply(List<double> a, List<double> b) {
    final result = List<double>.filled(20, 0);
    for (var row = 0; row < 4; row++) {
      for (var column = 0; column < 4; column++) {
        var sum = 0.0;
        for (var k = 0; k < 4; k++) {
          sum += a[row * 5 + k] * b[k * 5 + column];
        }
        result[row * 5 + column] = sum;
      }
      var offset = a[row * 5 + 4];
      for (var k = 0; k < 4; k++) {
        offset += a[row * 5 + k] * b[k * 5 + 4];
      }
      result[row * 5 + 4] = offset;
    }
    return result;
  }

  /// Blur sigma for a Blur > Normal value; 0 means no filter layer.
  static double blurSigma(double value) => value <= 0 ? 0 : value / 10;
}
