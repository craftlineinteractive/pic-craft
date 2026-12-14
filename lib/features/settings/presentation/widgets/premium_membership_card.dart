import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/ui/material_export.dart';
import '../../../../app/theme/app_sizes.dart';

/// Compact PRO card at the top of Settings.
class PremiumMembershipCard extends StatelessWidget {
  /// Creates the premium card.
  const PremiumMembershipCard({super.key, required this.onManagePremium});

  /// Called when Manage Premium is tapped.
  final VoidCallback onManagePremium;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageMargin,
        AppSpacing.gutterMd,
        AppSpacing.pageMargin,
        AppSpacing.gutterSm,
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isDark ? tokens.surface : tokens.surfaceSecondary,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: tokens.outline),
        ),
        child: Row(
          children: [
            Container(
              width: AppSizes.control36,
              height: AppSizes.control36,
              decoration: BoxDecoration(
                color: isDark ? tokens.surfaceElevated : tokens.surface,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: tokens.outline),
              ),
              child: Icon(
                AppIcons.crown,
                size: AppSizes.icon16,
                color: tokens.onSurface,
              ),
            ),
            const SizedBox(width: AppSpacing.gutterSm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    AppStrings.proTitle,
                    style: AppTypography.titleMd.copyWith(
                      color: tokens.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    AppStrings.proCardBody,
                    style: AppTypography.labelSm.copyWith(
                      color: tokens.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.gutterSm),
            Material(
              color: tokens.primary,
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: InkWell(
                onTap: onManagePremium,
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: Container(
                  height: AppSizes.control32,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  alignment: Alignment.center,
                  child: Text(
                    AppStrings.managePremium,
                    style: AppTypography.labelSm.copyWith(
                      color: tokens.onPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
