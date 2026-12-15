import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/services/haptics_service.dart';
import '../../../../core/ui/material_export.dart';
import '../../../../core/utils/coming_soon.dart';
import '../../../../core/widgets/app_pill_chip.dart';
import '../../application/editor_controller.dart';
import '../../domain/editor_tool_config.dart';

/// Sub-tools of the active tool, horizontally scrollable.
class SecondaryToolbar extends ConsumerWidget {
  /// Creates the toolbar for [fileName].
  const SecondaryToolbar({super.key, required this.fileName});

  /// File name of the session, or null for the default image.
  final String? fileName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final provider = editorControllerProvider(fileName);
    final activeTool = ref.watch(provider.select((state) => state.activeTool));
    final activeSubTool = ref.watch(
      provider.select((state) => state.activeSubTool),
    );
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? tokens.surface : tokens.surfaceSecondary,
        border: Border(bottom: BorderSide(color: tokens.outline)),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.gutterSm,
        vertical: 6,
      ),
      child: SingleChildScrollView(
        key: ValueKey(activeTool),
        scrollDirection: Axis.horizontal,
        physics: const ClampingScrollPhysics(),
        child: Row(
          children: [
            for (final subTool in EditorToolConfig.forTool(activeTool)) ...[
              if (subTool != EditorToolConfig.forTool(activeTool).first)
                const SizedBox(width: AppSpacing.gutterTiny),
              AppPillChip(
                label: subTool.label,
                selected: subTool.id == activeSubTool.id,
                tone: AppPillChipTone.toolOption,
                onTap: () {
                  final haptics = ref.read(hapticsServiceProvider);
                  if (subTool.id == 'crop.rotate' ||
                      subTool.id == 'crop.flip') {
                    haptics.light();
                  } else {
                    haptics.selection();
                  }
                  final hint = ref
                      .read(editorControllerProvider(fileName).notifier)
                      .selectSubTool(subTool);
                  if (hint != null) {
                    showComingSoon(context, hint);
                  }
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
