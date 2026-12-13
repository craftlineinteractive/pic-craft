import 'package:flutter_test/flutter_test.dart';
import 'package:piccraft/features/export/domain/export_format.dart';
import 'package:piccraft/features/settings/domain/settings_values.dart' as settings;

void main() {
  test('three formats with labels and extensions', () {
    expect(ExportFormat.values, hasLength(3));
    expect(ExportFormat.values.map((f) => f.label), ['JPG', 'PNG', 'WebP']);
    expect(ExportFormat.values.map((f) => f.extension), ['jpg', 'png', 'webp']);
  });

  test('file name parsing falls back to JPG', () {
    expect(ExportFormat.fromFileName('a.png'), ExportFormat.png);
    expect(ExportFormat.fromFileName('a.WEBP'), ExportFormat.webp);
    expect(ExportFormat.fromFileName('a.jpg'), ExportFormat.jpg);
    expect(ExportFormat.fromFileName('a.heic'), ExportFormat.jpg);
    expect(ExportFormat.fromFileName('noext'), ExportFormat.jpg);
  });

  test('settings drive the first format, Original follows the source', () {
    expect(
      ExportFormat.fromSettings(settings.ExportFormat.original, 'x.png'),
      ExportFormat.png,
    );
    expect(
      ExportFormat.fromSettings(settings.ExportFormat.original, 'x.webp'),
      ExportFormat.webp,
    );
    expect(
      ExportFormat.fromSettings(settings.ExportFormat.jpg, 'x.png'),
      ExportFormat.jpg,
    );
    expect(
      ExportFormat.fromSettings(settings.ExportFormat.webp, 'x.jpg'),
      ExportFormat.webp,
    );
  });

  test('only PNG ignores quality and WebP is the smallest estimate', () {
    expect(ExportFormat.png.usesQuality, isFalse);
    expect(ExportFormat.jpg.usesQuality, isTrue);
    expect(ExportFormat.webp.bytesPerPixel, lessThan(ExportFormat.jpg.bytesPerPixel));
    expect(ExportFormat.png.bytesPerPixel, greaterThan(ExportFormat.jpg.bytesPerPixel));
  });
}
