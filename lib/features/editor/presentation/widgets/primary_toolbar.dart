import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/services/haptics_service.dart';
import '../../../../core/ui/material_export.dart';
import '../../../../core/utils/coming_soon.dart';
import '../../application/editor_controller.dart';
import '../../domain/editor_tool.dart';
import 'tool_button.dart';

/// The ten editing tools, horizontally scrollable.
class PrimaryToolbar extends ConsumerWidget {
  /// Creates the toolbar for [fileName].
  const PrimaryToolbar({super.key, required this.fileName});

  /// File name of the session, or null for the default image.
  final String? fileName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = editorControllerProvider(fileName);
    final activeTool = ref.watch(provider.select((state) => state.activeTool));
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.gutterXs,
        vertical: 6,
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const ClampingScrollPhysics(),
        child: Row(
          children: [
            for (final tool in EditorTool.values) ...[
              if (tool != EditorTool.values.first)
                const SizedBox(width: AppSpacing.gutterXs),
              ToolButton(
                tool: tool,
                selected: tool == activeTool,
                onTap: () {
                  ref.read(hapticsServiceProvider).selection();
                  final hint = ref
                      .read(editorControllerProvider(fileName).notifier)
                      .selectTool(tool);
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
