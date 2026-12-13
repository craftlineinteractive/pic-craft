import '../../../core/ui/material_export.dart';

/// Which contextual panel a sub-tool opens.
enum SubToolPanel {
  /// No panel.
  none,

  /// One slider with a value and a reset button.
  slider,

  /// Width and height fields with an aspect lock.
  resize,
}

/// One option inside a primary tool, such as Brightness or 1:1.
@immutable
class SubTool {
  /// Creates a sub-tool.
  const SubTool({
    required this.id,
    required this.label,
    this.panel = SubToolPanel.none,
    this.min = 0,
    this.max = 0,
    this.defaultValue = 0,
    this.hasPreview = false,
    this.isAction = false,
    this.isToggle = false,
  });

  /// Stable id, also the key in the slider value map.
  final String id;

  /// Visible label.
  final String label;

  /// Panel that this sub-tool opens.
  final SubToolPanel panel;

  /// Lowest slider value.
  final double min;

  /// Highest slider value.
  final double max;

  /// Value at reset.
  final double defaultValue;

  /// Applies a live preview on the canvas.
  final bool hasPreview;

  /// Runs an action on tap instead of opening a panel.
  final bool isAction;

  /// Flips a mode on tap instead of opening a panel.
  final bool isToggle;

  /// True when a tap only selects the pill and does something later.
  bool get isSelectionOnly =>
      panel == SubToolPanel.none && !isAction && !isToggle;
}
