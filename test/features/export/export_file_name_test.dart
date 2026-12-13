import 'package:flutter_test/flutter_test.dart';
import 'package:piccraft/features/export/domain/export_file_name.dart';

void main() {
  test('valid names pass', () {
    expect(ExportFileName.isValid('mountain_landscape'), isTrue);
    expect(ExportFileName.isValid('photo 2026-01-01'), isTrue);
    expect(ExportFileName.isValid('Ünïcode_名前'), isTrue);
    expect(ExportFileName.isValid(' padded '), isTrue);
  });

  test('empty, blank and dot-only names fail', () {
    expect(ExportFileName.isValid(''), isFalse);
    expect(ExportFileName.isValid('   '), isFalse);
    expect(ExportFileName.normalize('   '), '');
  });

  test('length limit is 100 characters', () {
    expect(ExportFileName.isValid('a' * 100), isTrue);
    expect(ExportFileName.isValid('a' * 101), isFalse);
    expect(ExportFileName.isValid('${' ' * 10}${'a' * 100}'), isTrue);
  });

  test('every forbidden character is removed', () {
    for (final char in [r'\', '/', ':', '*', '?', '"', '<', '>', '|']) {
      expect(ExportFileName.sanitize('a${char}b'), 'ab', reason: char);
    }
  });

  test('safe characters survive sanitizing', () {
    expect(ExportFileName.sanitize('my photo_01-final'), 'my photo_01-final');
    expect(ExportFileName.sanitize('Ünïcode 名前'), 'Ünïcode 名前');
    expect(ExportFileName.errorMessage, 'Enter a valid file name');
    expect(ExportFileName.extensionLabel('png'), '.png');
  });
}
