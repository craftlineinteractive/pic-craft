import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/ui/material_export.dart';
import '../../../../core/utils/coming_soon.dart';
import '../../../../app/theme/app_sizes.dart';

/// Camera and Browse quick actions.
class QuickActionsRow extends StatelessWidget {
  /// Creates the quick actions row.
  const QuickActionsRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QuickAction(
            icon: AppIcons.camera,
            label: AppStrings.camera,
            onTap: () => showComingSoon(context, AppStrings.camera),
          ),
        ),
        const SizedBox(width: AppSpacing.gutterSm),
        Expanded(
          child: _QuickAction(
            icon: AppIcons.folder,
            label: AppStrings.browse,
            onTap: () => showComingSoon(context, AppStrings.browse),
          ),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: tokens.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(color: tokens.outline),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: SizedBox(
            height: AppSizes.control48,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: AppSizes.icon16, color: tokens.onSurface),
                const SizedBox(width: AppSpacing.gutterXs),
                Text(
                  label,
                  style: AppTypography.labelMd.copyWith(
                    color: tokens.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
