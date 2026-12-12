/// Formats a byte count as "850 KB" or "1.2 MB".
abstract final class FileSizeLabel {
  static const int _kilobyte = 1024;
  static const int _megabyte = 1024 * 1024;

  /// Returns the short label for [bytes].
  static String format(int bytes) {
    if (bytes >= _megabyte) {
      final value = bytes / _megabyte;
      return '${value.toStringAsFixed(1)} MB';
    }
    if (bytes >= _kilobyte) {
      return '${(bytes / _kilobyte).round()} KB';
    }
    return '$bytes B';
  }
}
