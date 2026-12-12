import '../../app/theme/app_color_tokens.dart';
import '../../app/theme/app_radius.dart';
import '../../app/theme/app_typography.dart';
import '../ui/material_export.dart';

/// Filter chip with a 32 dp height and full radius.
class AppPillChip extends StatelessWidget {
  /// Creates a pill chip.
  const AppPillChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  /// Chip label.
  final String label;

  /// Fills the chip with the primary color.
  final bool selected;

  /// Tap handler.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: selected ? tokens.primary : tokens.surfaceSecondary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.full),
          side: selected ? BorderSide.none : BorderSide(color: tokens.outline),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.full),
          child: Container(
            height: 32,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.center,
            child: Text(
              label,
              style: AppTypography.labelSm.copyWith(
                color: selected ? tokens.onPrimary : tokens.textSecondary,
              ),
              maxLines: 1,
            ),
          ),
        ),
      ),
    );
  }
}
