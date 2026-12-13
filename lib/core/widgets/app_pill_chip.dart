import '../../app/theme/app_color_tokens.dart';
import '../../app/theme/app_sizes.dart';
import '../../app/theme/app_radius.dart';
import '../../app/theme/app_typography.dart';
import '../ui/material_export.dart';

/// Visual styles of [AppPillChip].
enum AppPillChipTone {
  /// Primary fill when selected, used by the History filters.
  primary,

  /// Surface fill with a border when selected, used by the editor pills.
  toolOption,
}

/// Filter chip with a 32 dp height and full radius.
class AppPillChip extends StatelessWidget {
  /// Creates a pill chip.
  const AppPillChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.tone = AppPillChipTone.primary,
  });

  /// Chip label.
  final String label;

  /// Fills the chip with the primary color.
  final bool selected;

  /// Tap handler.
  final VoidCallback onTap;

  /// Color style of the chip.
  final AppPillChipTone tone;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (background, foreground, border) = switch (tone) {
      AppPillChipTone.primary => (
        selected ? tokens.primary : tokens.surfaceSecondary,
        selected ? tokens.onPrimary : tokens.textSecondary,
        selected ? null : tokens.outline,
      ),
      AppPillChipTone.toolOption => (
        selected
            ? tokens.surfaceSelected
            : (isDark ? tokens.surfaceElevated : tokens.surface),
        selected ? tokens.onSurface : tokens.textSecondary,
        selected ? tokens.outlineStrong : tokens.outline,
      ),
    };
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.full),
          side: border == null
              ? BorderSide.none
              : BorderSide(color: border, width: 1),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.full),
          child: Container(
            height: AppSizes.control32,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.center,
            child: Text(
              label,
              style: AppTypography.labelSm.copyWith(color: foreground),
              maxLines: 1,
            ),
          ),
        ),
      ),
    );
  }
}
