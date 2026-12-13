import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_sizes.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/ui/material_export.dart';
import '../../domain/editor_tool.dart';

/// One tool of the primary toolbar: icon above label, 64 dp minimum width.
class ToolButton extends StatelessWidget {
  /// Creates a tool button.
  const ToolButton({
    super.key,
    required this.tool,
    required this.selected,
    required this.onTap,
  });

  /// Tool shown by this button.
  final EditorTool tool;

  /// True when this tool is active.
  final bool selected;

  /// Tap handler.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final foreground = selected ? tokens.onSurface : tokens.textSecondary;
    return Semantics(
      button: true,
      selected: selected,
      label: tool.label,
      child: Material(
        color: selected ? tokens.surfaceSelected : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          onTap: () {
            Scrollable.ensureVisible(
              context,
              alignment: 0.5,
              duration: const Duration(milliseconds: 180),
            );
            onTap();
          },
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Container(
            constraints: const BoxConstraints(minWidth: 64),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.gutterSm,
              vertical: 6,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(tool.icon, size: AppSizes.icon20, color: foreground),
                const SizedBox(height: AppSpacing.gutterXs),
                Text(
                  tool.label,
                  style: AppTypography.labelSm.copyWith(color: foreground),
                  maxLines: 1,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
