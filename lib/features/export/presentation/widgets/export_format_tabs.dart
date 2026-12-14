import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_sizes.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/ui/material_export.dart';
import '../../domain/export_format.dart';
import '../../../../app/theme/app_spacing.dart';

/// Three format choices: JPG, PNG and WebP in a three-column grid.
class ExportFormatTabs extends StatelessWidget {
  /// Creates the tabs.
  const ExportFormatTabs({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  /// Current format.
  final ExportFormat selected;

  /// Called with the tapped format.
  final ValueChanged<ExportFormat> onSelected;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: AppStrings.exportFormatGroup,
      explicitChildNodes: true,
      child: Row(
        children: [
          for (final (index, format) in ExportFormat.values.indexed) ...[
            if (index > 0) const SizedBox(width: AppSpacing.gutterTiny),
            Expanded(
              child: _FormatTab(
                format: format,
                isSelected: format == selected,
                onTap: () => onSelected(format),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FormatTab extends StatelessWidget {
  const _FormatTab({
    required this.format,
    required this.isSelected,
    required this.onTap,
  });

  final ExportFormat format;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final foreground = isSelected ? tokens.onPrimary : tokens.onSurface;
    final background = isSelected
        ? tokens.primary
        : (isDark ? tokens.surface : tokens.surfaceSecondary);
    return Semantics(
      button: true,
      selected: isSelected,
      inMutuallyExclusiveGroup: true,
      label: format.label,
      excludeSemantics: true,
      child: SizedBox(
        height: AppSizes.control40,
        child: Material(
          color: background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            side: isSelected
                ? BorderSide.none
                : BorderSide(color: tokens.outline),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: Center(
              child: Text(
                format.label,
                style: AppTypography.labelSm.copyWith(color: foreground),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
