import 'editor_sub_tool.dart';
import 'editor_tool.dart';

/// The single source of truth for the tool toolbar: which sub-tools each tool
/// shows, in order, with their panel, range, default and preview flag.
abstract final class EditorToolConfig {
  /// Tool selected when the editor opens.
  static const EditorTool defaultTool = EditorTool.adjust;

  /// Sub-tools of every tool, in toolbar and pill order.
  static const Map<EditorTool, List<SubTool>> tools = {
    EditorTool.crop: [
      SubTool(id: 'crop.free', label: 'Free'),
      SubTool(id: 'crop.1_1', label: '1:1'),
      SubTool(id: 'crop.4_3', label: '4:3'),
      SubTool(id: 'crop.3_4', label: '3:4'),
      SubTool(id: 'crop.16_9', label: '16:9'),
      SubTool(id: 'crop.9_16', label: '9:16'),
      SubTool(
        id: 'crop.rotate',
        label: 'Rotate',
        hasPreview: true,
        isAction: true,
      ),
      SubTool(
        id: 'crop.flip',
        label: 'Flip',
        hasPreview: true,
        isAction: true,
      ),
    ],
    EditorTool.resize: [
      SubTool(id: 'resize.custom', label: 'Custom', panel: SubToolPanel.resize),
      SubTool(
        id: 'resize.percentage',
        label: 'Percentage',
        panel: SubToolPanel.slider,
        min: 10,
        max: 200,
        defaultValue: 100,
      ),
      SubTool(id: 'resize.presets', label: 'Presets'),
      SubTool(
        id: 'resize.lock',
        label: 'Aspect Lock',
        panel: SubToolPanel.resize,
        isToggle: true,
      ),
    ],
    EditorTool.adjust: [
      SubTool(
        id: 'adjust.brightness',
        label: 'Brightness',
        panel: SubToolPanel.slider,
        min: -100,
        max: 100,
        hasPreview: true,
      ),
      SubTool(
        id: 'adjust.contrast',
        label: 'Contrast',
        panel: SubToolPanel.slider,
        min: -100,
        max: 100,
        hasPreview: true,
      ),
      SubTool(
        id: 'adjust.saturation',
        label: 'Saturation',
        panel: SubToolPanel.slider,
        min: -100,
        max: 100,
        hasPreview: true,
      ),
      SubTool(
        id: 'adjust.exposure',
        label: 'Exposure',
        panel: SubToolPanel.slider,
        min: -100,
        max: 100,
      ),
      SubTool(
        id: 'adjust.temperature',
        label: 'Temperature',
        panel: SubToolPanel.slider,
        min: -100,
        max: 100,
      ),
      SubTool(
        id: 'adjust.tint',
        label: 'Tint',
        panel: SubToolPanel.slider,
        min: -100,
        max: 100,
      ),
      SubTool(
        id: 'adjust.sharpness',
        label: 'Sharpness',
        panel: SubToolPanel.slider,
        max: 100,
      ),
    ],
    EditorTool.filters: [
      SubTool(id: 'filters.natural', label: 'Natural'),
      SubTool(id: 'filters.warm', label: 'Warm'),
      SubTool(id: 'filters.cool', label: 'Cool'),
      SubTool(id: 'filters.vintage', label: 'Vintage'),
      SubTool(id: 'filters.bw', label: 'B&W'),
      SubTool(id: 'filters.sepia', label: 'Sepia'),
      SubTool(id: 'filters.cinematic', label: 'Cinematic'),
    ],
    EditorTool.blur: [
      SubTool(
        id: 'blur.normal',
        label: 'Normal',
        panel: SubToolPanel.slider,
        max: 100,
        hasPreview: true,
      ),
      SubTool(
        id: 'blur.background',
        label: 'Background',
        panel: SubToolPanel.slider,
        max: 100,
      ),
      SubTool(
        id: 'blur.radial',
        label: 'Radial',
        panel: SubToolPanel.slider,
        max: 100,
      ),
      SubTool(
        id: 'blur.selective',
        label: 'Selective',
        panel: SubToolPanel.slider,
        max: 100,
      ),
    ],
    EditorTool.text: [
      SubTool(id: 'text.add', label: 'Add Text'),
      SubTool(id: 'text.font', label: 'Font'),
      SubTool(
        id: 'text.size',
        label: 'Size',
        panel: SubToolPanel.slider,
        min: 8,
        max: 96,
        defaultValue: 24,
      ),
      SubTool(id: 'text.color', label: 'Color'),
      SubTool(id: 'text.align', label: 'Align'),
      SubTool(
        id: 'text.opacity',
        label: 'Opacity',
        panel: SubToolPanel.slider,
        max: 100,
        defaultValue: 100,
      ),
    ],
    EditorTool.watermark: [
      SubTool(id: 'watermark.text', label: 'Text'),
      SubTool(id: 'watermark.logo', label: 'Logo'),
      SubTool(id: 'watermark.position', label: 'Position'),
      SubTool(
        id: 'watermark.opacity',
        label: 'Opacity',
        panel: SubToolPanel.slider,
        max: 100,
        defaultValue: 100,
      ),
      SubTool(
        id: 'watermark.size',
        label: 'Size',
        panel: SubToolPanel.slider,
        max: 100,
        defaultValue: 50,
      ),
    ],
    EditorTool.background: [
      SubTool(id: 'background.remove', label: 'Remove'),
      SubTool(id: 'background.replace', label: 'Replace'),
      SubTool(id: 'background.color', label: 'Color'),
      SubTool(id: 'background.blur', label: 'Blur'),
      SubTool(id: 'background.eraser', label: 'Eraser'),
      SubTool(id: 'background.restore', label: 'Restore'),
    ],
    EditorTool.draw: [
      SubTool(id: 'draw.pen', label: 'Pen'),
      SubTool(id: 'draw.highlighter', label: 'Highlighter'),
      SubTool(id: 'draw.eraser', label: 'Eraser'),
      SubTool(id: 'draw.color', label: 'Color'),
      SubTool(
        id: 'draw.size',
        label: 'Size',
        panel: SubToolPanel.slider,
        min: 1,
        max: 50,
        defaultValue: 8,
      ),
      SubTool(
        id: 'draw.opacity',
        label: 'Opacity',
        panel: SubToolPanel.slider,
        max: 100,
        defaultValue: 100,
      ),
    ],
    EditorTool.more: [
      SubTool(id: 'more.border', label: 'Border'),
      SubTool(id: 'more.frame', label: 'Frame'),
      SubTool(id: 'more.pixelate', label: 'Pixelate'),
      SubTool(id: 'more.mosaic', label: 'Mosaic'),
    ],
  };

  /// Sub-tools of [tool], in order.
  static List<SubTool> forTool(EditorTool tool) => tools[tool]!;

  /// First sub-tool of [tool].
  static SubTool firstOf(EditorTool tool) => tools[tool]!.first;

  /// Sub-tool with [id] inside [tool], or null.
  static SubTool? inTool(EditorTool tool, String id) {
    for (final subTool in tools[tool]!) {
      if (subTool.id == id) {
        return subTool;
      }
    }
    return null;
  }

  /// Sub-tool with [id] in any tool, or null.
  static SubTool? any(String id) {
    for (final list in tools.values) {
      for (final subTool in list) {
        if (subTool.id == id) {
          return subTool;
        }
      }
    }
    return null;
  }

  /// Every slider sub-tool of every tool.
  static Iterable<SubTool> get sliderSubTools sync* {
    for (final list in tools.values) {
      for (final subTool in list) {
        if (subTool.panel == SubToolPanel.slider) {
          yield subTool;
        }
      }
    }
  }
}
