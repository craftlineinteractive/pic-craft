import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/routes.dart';
import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/services/haptics_service.dart';
import '../../../../core/ui/material_export.dart';
import '../../../../core/utils/coming_soon.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../application/plan_prices_controller.dart';
import '../../application/selected_plan_provider.dart';
import '../widgets/plan_selector.dart';
import '../widgets/premium_benefits_section.dart';
import '../widgets/premium_intro.dart';
import '../widgets/purchase_cta_section.dart';

/// Premium screen: benefits, plan choice and the purchase call to action.
class PremiumScreen extends ConsumerWidget {
  /// Creates the Premium screen.
  const PremiumScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final plan = ref.watch(selectedPlanProvider);
    final prices = ref.watch(planPricesControllerProvider);
    return Scaffold(
      backgroundColor: tokens.background,
      body: Column(
        children: [
          AppTopBar(
            title: AppStrings.premiumTitle,
            horizontalPadding: 8,
            leading: AppIconButton(
              icon: AppIcons.arrowLeft,
              semanticLabel: AppStrings.back,
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(AppRoutes.home);
                }
              },
            ),
            actions: [
              AppTextButton(
                label: AppStrings.restorePurchases,
                onPressed: () =>
                    showComingSoon(context, AppStrings.restorePurchases),
              ),
            ],
          ),
          Expanded(
            child: SafeArea(
              top: false,
              left: false,
              right: false,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageMargin,
                  AppSpacing.gutterMd,
                  AppSpacing.pageMargin,
                  AppSpacing.gutterXl,
                ),
                children: [
                  const PremiumIntro(),
                  const SizedBox(height: AppSpacing.gutterLg),
                  const PremiumBenefitsSection(),
                  const SizedBox(height: AppSpacing.gutterLg),
                  PlanSelector(
                    selected: plan,
                    prices: prices,
                    onSelected: (next) {
                      ref.read(hapticsServiceProvider).selection();
                      ref.read(selectedPlanProvider.notifier).select(next);
                    },
                  ),
                  const SizedBox(height: AppSpacing.gutterLg),
                  PurchaseCtaSection(
                    plan: plan,
                    status: prices.status,
                    onRetry: ref
                        .read(planPricesControllerProvider.notifier)
                        .retry,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
