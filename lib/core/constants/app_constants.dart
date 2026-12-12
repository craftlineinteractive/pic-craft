/// Fixed values shared by the app.
abstract final class AppConstants {
  /// Product name.
  static const String appName = 'PicCraft';

  /// Temporary version string. A real version lookup comes in a later prompt.
  static const String appVersion = '1.0.0';

  /// Widest content column, in logical pixels.
  static const double maxContentWidth = 430;

  /// Folder that exported images go to.
  static const String saveFolder = 'Pictures/PicCraft';

  /// Minimum top bar height.
  static const double topBarMinHeight = 56;

  /// Vertical padding inside the top bar.
  static const double topBarVerticalPadding = 6;
}
