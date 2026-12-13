import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_motion.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/ui/material_export.dart';
import '../../application/editor_controller.dart';
import '../../domain/editor_sub_tool.dart';
import 'adjustment_slider_panel.dart';
import 'resize_panel.dart';

/// Panel above the tool pills. Hidden when the sub-tool has no panel.
class ContextualPanel extends ConsumerWidget {
  /// Creates the panel for [fileName].
  const ContextualPanel({super.key, required this.fileName});

  /// File name of the session, or null for the default image.
  final String? fileName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final provider = editorControllerProvider(fileName);
    final subTool = ref.watch(provider.select((state) => state.activeSubTool));

    return AnimatedSize(
      duration: AppMotion.toolbarSwitch,
      curve: AppMotion.toolbarSwitchCurve,
      alignment: Alignment.topCenter,
      child: subTool.panel == SubToolPanel.none
          ? const SizedBox(width: double.infinity)
          : Container(
              key: ValueKey(subTool.id),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.gutterMd,
                vertical: AppSpacing.gutterXs,
              ),
              decoration: BoxDecoration(
                color: tokens.surface,
                border: Border(bottom: BorderSide(color: tokens.outline)),
              ),
              child: switch (subTool.panel) {
                SubToolPanel.resize => ResizePanel(fileName: fileName),
                _ => AdjustmentSliderPanel(
                  fileName: fileName,
                  subTool: subTool,
                ),
              },
            ),
    );
  }
}
