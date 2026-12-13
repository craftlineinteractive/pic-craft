/// Pure file-name cleaning and validation for the export form.
abstract final class ExportFileName {
  /// Characters that may not appear in a file name.
  static const String forbidden = r'\/:*?"<>|';

  /// Longest accepted name.
  static const int maxLength = 100;

  /// Message shown when the name is not usable.
  static const String errorMessage = 'Enter a valid file name';

  /// Removes every forbidden character from [input].
  static String sanitize(String input) {
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      final char = String.fromCharCode(rune);
      if (!forbidden.contains(char)) {
        buffer.write(char);
      }
    }
    return buffer.toString();
  }

  /// Trims [input]; a usable name is 1 to 100 characters long.
  static String normalize(String input) => input.trim();

  /// True when [input] is a usable file name.
  static bool isValid(String input) {
    final name = normalize(input);
    return name.isNotEmpty && name.length <= maxLength;
  }

  /// Short label for the extension chip, for example `.jpg`.
  static String extensionLabel(String extension) => '.$extension';
}
