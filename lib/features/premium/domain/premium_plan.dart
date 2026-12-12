import '../../../core/constants/app_strings.dart';

/// The three subscription plans. Prices come from Play Billing later.
enum PremiumPlan {
  /// Yearly plan, selected by default.
  yearly(
    label: AppStrings.planYearly,
    period: 'every year',
    periodLine: AppStrings.periodYearly,
    sku: 'pro_yearly',
    badge: AppStrings.bestValue,
    storeCaption: AppStrings.largestSavings,
  ),

  /// Monthly plan.
  monthly(
    label: AppStrings.planMonthly,
    period: 'every month',
    periodLine: AppStrings.periodMonthly,
    sku: 'pro_monthly',
    badge: null,
    storeCaption: AppStrings.regularRate,
  ),

  /// Weekly plan.
  weekly(
    label: AppStrings.planWeekly,
    period: 'every 7 days',
    periodLine: AppStrings.periodWeekly,
    sku: 'pro_weekly',
    badge: AppStrings.flexiblePlan,
    storeCaption: AppStrings.localCurrency,
  );

  const PremiumPlan({
    required this.label,
    required this.period,
    required this.periodLine,
    required this.sku,
    required this.badge,
    required this.storeCaption,
  });

  /// Plan name shown on the card and the CTA.
  final String label;

  /// Period phrase used in the billing disclosure.
  final String period;

  /// Period line under the plan name.
  final String periodLine;

  /// Play Billing product id.
  final String sku;

  /// Optional badge text.
  final String? badge;

  /// Caption under the store name.
  final String storeCaption;
}
