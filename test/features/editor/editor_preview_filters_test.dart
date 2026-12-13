import 'package:flutter_test/flutter_test.dart';
import 'package:piccraft/features/editor/application/editor_preview_filters.dart';

void main() {
  test('identity returns null so no filter layer is built', () {
    expect(EditorPreviewFilters.colorMatrix(), isNull);
    expect(EditorPreviewFilters.colorMatrix(brightness: 0, contrast: 0, saturation: 0), isNull);
    expect(EditorPreviewFilters.blurSigma(0), 0);
  });

  test('brightness 100 scales every channel by 1.5', () {
    final matrix = EditorPreviewFilters.colorMatrix(brightness: 100)!;
    expect(matrix[0], closeTo(1.5, 1e-9));
    expect(matrix[6], closeTo(1.5, 1e-9));
    expect(matrix[12], closeTo(1.5, 1e-9));
    expect(matrix[4], 0);
  });

  test('contrast 100 uses factor 1.5 with a negative offset', () {
    final matrix = EditorPreviewFilters.colorMatrix(contrast: 100)!;
    expect(matrix[0], closeTo(1.5, 1e-9));
    expect(matrix[4], closeTo(-63.75, 1e-9));
    expect(matrix[9], closeTo(-63.75, 1e-9));
  });

  test('saturation -100 gives grayscale rows', () {
    final matrix = EditorPreviewFilters.colorMatrix(saturation: -100)!;
    const red = 0.213;
    const green = 0.715;
    const blue = 0.072;
    for (final row in [0, 5, 10]) {
      expect(matrix[row], closeTo(red, 1e-9));
      expect(matrix[row + 1], closeTo(green, 1e-9));
      expect(matrix[row + 2], closeTo(blue, 1e-9));
      expect(matrix[row + 3], 0);
      expect(matrix[row + 4], 0);
    }
  });

  test('composition runs brightness, then contrast, then saturation', () {
    final matrix = EditorPreviewFilters.colorMatrix(brightness: 100, contrast: 100)!;
    expect(matrix[0], closeTo(2.25, 1e-9));
    expect(matrix[4], closeTo(-63.75, 1e-9));

    final full = EditorPreviewFilters.colorMatrix(brightness: 100, contrast: 100, saturation: 100)!;
    expect(full[0], closeTo(2.25 * 2 + 0.213 * -1 * 2.25, 1e-9));
    expect(full.length, 20);
  });

  test('multiply applies the right-hand matrix first', () {
    final first = EditorPreviewFilters.brightnessMatrix(2);
    final second = EditorPreviewFilters.contrastMatrix(2);
    final combined = EditorPreviewFilters.multiply(second, first);
    expect(combined[0], closeTo(4, 1e-9));
    expect(combined[4], closeTo(-127.5, 1e-9));
  });

  test('blur sigma is a tenth of the slider value', () {
    expect(EditorPreviewFilters.blurSigma(50), 5);
    expect(EditorPreviewFilters.blurSigma(-4), 0);
  });
}
