import 'package:flutter_test/flutter_test.dart';
import 'package:piccraft/features/editor/domain/editor_sub_tool.dart';
import 'package:piccraft/features/editor/domain/editor_tool.dart';
import 'package:piccraft/features/editor/domain/editor_tool_config.dart';

void main() {
  test('config holds the ten tools in toolbar order', () {
    expect(EditorTool.values, hasLength(10));
    expect(
      EditorTool.values.map((tool) => tool.label),
      ['Crop', 'Resize', 'Adjust', 'Filters', 'Blur', 'Text', 'Watermark', 'Background', 'Draw', 'More'],
    );
    expect(EditorToolConfig.tools.keys, EditorTool.values);
  });

  test('sub-tool labels follow the mockup table', () {
    const expected = {
      EditorTool.crop: ['Free', '1:1', '4:3', '3:4', '16:9', '9:16', 'Rotate', 'Flip'],
      EditorTool.resize: ['Custom', 'Percentage', 'Presets', 'Aspect Lock'],
      EditorTool.adjust: ['Brightness', 'Contrast', 'Saturation', 'Exposure', 'Temperature', 'Tint', 'Sharpness'],
      EditorTool.filters: ['Natural', 'Warm', 'Cool', 'Vintage', 'B&W', 'Sepia', 'Cinematic'],
      EditorTool.blur: ['Normal', 'Background', 'Radial', 'Selective'],
      EditorTool.text: ['Add Text', 'Font', 'Size', 'Color', 'Align', 'Opacity'],
      EditorTool.watermark: ['Text', 'Logo', 'Position', 'Opacity', 'Size'],
      EditorTool.background: ['Remove', 'Replace', 'Color', 'Blur', 'Eraser', 'Restore'],
      EditorTool.draw: ['Pen', 'Highlighter', 'Eraser', 'Color', 'Size', 'Opacity'],
      EditorTool.more: ['Border', 'Frame', 'Pixelate', 'Mosaic'],
    };
    for (final tool in EditorTool.values) {
      expect(
        EditorToolConfig.forTool(tool).map((sub) => sub.label).toList(),
        expected[tool],
        reason: tool.label,
      );
    }
  });

  test('every slider has the documented range and default', () {
    for (final sub in EditorToolConfig.sliderSubTools) {
      expect(sub.min, lessThan(sub.max), reason: sub.id);
      expect(sub.defaultValue, inInclusiveRange(sub.min, sub.max), reason: sub.id);
    }
    final sharpness = EditorToolConfig.any('adjust.sharpness')!;
    expect((sharpness.min, sharpness.max), (0.0, 100.0));

    final brightness = EditorToolConfig.any('adjust.brightness')!;
    expect((brightness.min, brightness.max, brightness.defaultValue), (-100.0, 100.0, 0.0));

    final textSize = EditorToolConfig.any('text.size')!;
    expect((textSize.min, textSize.max, textSize.defaultValue), (8.0, 96.0, 24.0));

    final drawSize = EditorToolConfig.any('draw.size')!;
    expect((drawSize.min, drawSize.max, drawSize.defaultValue), (1.0, 50.0, 8.0));

    final percent = EditorToolConfig.any('resize.percentage')!;
    expect((percent.min, percent.max, percent.defaultValue), (10.0, 200.0, 100.0));

    final watermarkSize = EditorToolConfig.any('watermark.size')!;
    expect(watermarkSize.defaultValue, 50);
  });

  test('only the six simulated sub-tools carry a preview', () {
    final previews = [
      for (final tool in EditorTool.values)
        for (final sub in EditorToolConfig.forTool(tool))
          if (sub.hasPreview) sub.id,
    ];
    expect(previews, [
      'crop.rotate',
      'crop.flip',
      'adjust.brightness',
      'adjust.contrast',
      'adjust.saturation',
      'blur.normal',
    ]);
  });

  test('panel kinds match the mockup', () {
    expect(EditorToolConfig.tools[EditorTool.crop]!.every((sub) => sub.panel == SubToolPanel.none), isTrue);
    expect(EditorToolConfig.tools[EditorTool.filters]!.every((sub) => sub.panel == SubToolPanel.none), isTrue);
    expect(EditorToolConfig.tools[EditorTool.background]!.every((sub) => sub.panel == SubToolPanel.none), isTrue);
    expect(EditorToolConfig.tools[EditorTool.more]!.every((sub) => sub.panel == SubToolPanel.none), isTrue);
    expect(EditorToolConfig.any('resize.custom')!.panel, SubToolPanel.resize);
    expect(EditorToolConfig.any('resize.lock')!.panel, SubToolPanel.resize);
    expect(EditorToolConfig.any('resize.lock')!.isToggle, isTrue);
    expect(EditorToolConfig.forTool(EditorTool.adjust).every((sub) => sub.panel == SubToolPanel.slider), isTrue);
    expect(EditorToolConfig.defaultTool, EditorTool.adjust);
    expect(EditorToolConfig.firstOf(EditorTool.adjust).label, 'Brightness');
  });
}
