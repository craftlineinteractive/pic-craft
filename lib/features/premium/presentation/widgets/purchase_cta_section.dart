import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/ui/material_export.dart';
import '../../../../core/utils/coming_soon.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../domain/premium_plan.dart';
import '../../../../app/theme/app_sizes.dart';

/// CTA, billing disclosure, trust badges and legal links.
class PurchaseCtaSection extends StatelessWidget {
  /// Creates the purchase section.
  const PurchaseCtaSection({super.key, required this.plan});

  /// Active plan.
  final PremiumPlan plan;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppButton(
          label: '${AppStrings.continueWithPro}${plan.label}',
          onPressed: () => showComingSoon(
            context,
            '${AppStrings.continueWithPro}${plan.label}',
          ),
        ),
        const SizedBox(height: AppSpacing.gutterSm),
        Text(
          AppStrings.billingDisclosure(plan.period),
          style: AppTypography.labelSm.copyWith(color: tokens.textSecondary),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.gutterSm),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: AppSpacing.gutterMd,
          runSpacing: AppSpacing.gutterXs,
          children: const [
            _TrustBadge(
              icon: AppIcons.shieldCheck,
              label: AppStrings.secureBilling,
            ),
            _TrustBadge(
              icon: AppIcons.checkCircle,
              label: AppStrings.cancelAnytime,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.gutterSm),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: AppSpacing.gutterMd,
          children: [
            AppTextButton(
              label: AppStrings.restorePurchases,
              underline: true,
              onPressed: () =>
                  showComingSoon(context, AppStrings.restorePurchases),
            ),
            AppTextButton(
              label: AppStrings.manageSubscription,
              underline: true,
              onPressed: () =>
                  showComingSoon(context, AppStrings.manageSubscription),
            ),
          ],
        ),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.gutterMd,
          children: [
            AppTextButton(
              label: AppStrings.termsOfService,
              onPressed: () =>
                  showComingSoon(context, AppStrings.termsOfService),
            ),
            Text(
              AppStrings.dotSeparator,
              style: AppTypography.labelSm.copyWith(
                color: tokens.textSecondary,
              ),
            ),
            AppTextButton(
              label: AppStrings.privacyPolicy,
              onPressed: () =>
                  showComingSoon(context, AppStrings.privacyPolicy),
            ),
          ],
        ),
      ],
    );
  }
}

class _TrustBadge extends StatelessWidget {
  const _TrustBadge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: AppSizes.icon14, color: tokens.textSecondary),
        const SizedBox(width: AppSpacing.gutterXs),
        Text(
          label,
          style: AppTypography.labelSm.copyWith(color: tokens.textSecondary),
        ),
      ],
    );
  }
}
