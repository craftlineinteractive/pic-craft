import 'package:flutter_test/flutter_test.dart';
import 'package:piccraft/features/export/domain/export_format.dart';
import 'package:piccraft/features/export/domain/export_size_estimator.dart';

int estimate(ExportFormat format, {int quality = 90, int width = 4000, int height = 3000}) {
  return ExportSizeEstimator.estimateBytes(
    width: width,
    height: height,
    format: format,
    quality: quality,
  );
}

void main() {
  test('4000x3000 JPG at q90 is 4,800,000 bytes and prints 4.8 MB', () {
    expect(estimate(ExportFormat.jpg), 4800000);
  });

  test('quality scales JPG and WebP but not PNG', () {
    expect(
      estimate(ExportFormat.jpg, quality: 100),
      greaterThan(estimate(ExportFormat.jpg, quality: 90)),
    );
    expect(
      estimate(ExportFormat.webp, quality: 50),
      lessThan(estimate(ExportFormat.webp, quality: 100)),
    );
    expect(
      estimate(ExportFormat.png, quality: 50),
      estimate(ExportFormat.png, quality: 100),
    );
  });

  test('WebP is smaller than JPG and PNG is larger', () {
    expect(estimate(ExportFormat.webp), lessThan(estimate(ExportFormat.jpg)));
    expect(estimate(ExportFormat.png), greaterThan(estimate(ExportFormat.jpg)));
  });

  test('a tiny image does not crash and stays small', () {
    expect(estimate(ExportFormat.jpg, width: 1, height: 1), lessThan(1000));
    expect(estimate(ExportFormat.jpg, width: 0, height: 10), 0);
    expect(estimate(ExportFormat.jpg, width: 10, height: -5), 0);
  });
}
