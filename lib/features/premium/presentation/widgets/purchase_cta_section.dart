import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/ui/material_export.dart';
import '../../../../core/utils/coming_soon.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../domain/plan_prices_state.dart';
import '../../domain/premium_plan.dart';
import 'plans_error_banner.dart';
import '../../../../app/theme/app_sizes.dart';

/// CTA, billing disclosure, trust badges and legal links.
class PurchaseCtaSection extends StatelessWidget {
  /// Creates the purchase section.
  const PurchaseCtaSection({
    super.key,
    required this.plan,
    required this.status,
    required this.onRetry,
  });

  /// Active plan.
  final PremiumPlan plan;

  /// Status of the price request.
  final PlanPricesStatus status;

  /// Reload handler of the error banner.
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final canBuy = status == PlanPricesStatus.loaded;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (status == PlanPricesStatus.error) ...[
          PlansErrorBanner(onRetry: onRetry),
          const SizedBox(height: AppSpacing.gutterSm),
        ],
        AppButton(
          label: '${AppStrings.continueWithPro}${plan.label}',
          disabledOpacity: 0.35,
          onPressed: canBuy
              ? () => showComingSoon(
                  context,
                  '${AppStrings.continueWithPro}${plan.label}',
                )
              : null,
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
