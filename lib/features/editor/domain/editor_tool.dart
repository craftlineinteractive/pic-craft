import '../../../core/constants/app_icons.dart';
import '../../../core/ui/material_export.dart';

/// The ten primary editing tools, in toolbar order.
enum EditorTool {
  /// Crop ratios, rotate and flip.
  crop,

  /// Output size in pixels or percent.
  resize,

  /// Light and color sliders.
  adjust,

  /// Filter presets.
  filters,

  /// Blur strength and modes.
  blur,

  /// Text layers.
  text,

  /// Watermark layers.
  watermark,

  /// Background tools.
  background,

  /// Freehand drawing.
  draw,

  /// Border, frame, pixelate and mosaic.
  more;

  /// Toolbar label.
  String get label => switch (this) {
    EditorTool.crop => 'Crop',
    EditorTool.resize => 'Resize',
    EditorTool.adjust => 'Adjust',
    EditorTool.filters => 'Filters',
    EditorTool.blur => 'Blur',
    EditorTool.text => 'Text',
    EditorTool.watermark => 'Watermark',
    EditorTool.background => 'Background',
    EditorTool.draw => 'Draw',
    EditorTool.more => 'More',
  };

  /// Toolbar icon.
  IconData get icon => switch (this) {
    EditorTool.crop => AppIcons.crop,
    EditorTool.resize => AppIcons.maximize2,
    EditorTool.adjust => AppIcons.adjust,
    EditorTool.filters => AppIcons.filters,
    EditorTool.blur => AppIcons.blur,
    EditorTool.text => AppIcons.text,
    EditorTool.watermark => AppIcons.watermark,
    EditorTool.background => AppIcons.background,
    EditorTool.draw => AppIcons.draw,
    EditorTool.more => AppIcons.more,
  };
}
