import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/ui/material_export.dart';
import '../../domain/plan_price.dart';
import '../../domain/plan_prices_state.dart';
import '../../domain/premium_plan.dart';
import 'plan_price_skeleton.dart';

/// Price and caption in the right column of a plan card.
class PlanPriceColumn extends StatelessWidget {
  /// Creates the column.
  const PlanPriceColumn({
    super.key,
    required this.plan,
    required this.price,
    required this.status,
    this.onSelectedCard = false,
  });

  /// Plan shown by the card.
  final PremiumPlan plan;

  /// Loaded price, or null.
  final PlanPrice? price;

  /// Status of the price request.
  final PlanPricesStatus status;

  /// Draws a stronger skeleton on the selected card.
  final bool onSelectedCard;

  String get _caption => switch (plan) {
    PremiumPlan.yearly => AppStrings.perYear,
    PremiumPlan.monthly => AppStrings.perMonth,
    PremiumPlan.weekly => AppStrings.perWeek,
  };

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    if (status == PlanPricesStatus.loading) {
      return Semantics(
        label: AppStrings.loadingPrice,
        child: PlanPriceSkeleton(onSelectedCard: onSelectedCard),
      );
    }
    if (status == PlanPricesStatus.error || price == null) {
      return Text(
        AppStrings.priceUnavailable,
        style: AppTypography.labelSm.copyWith(color: tokens.textSecondary),
        maxLines: 1,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          price!.formattedPrice,
          style: AppTypography.titleMd.copyWith(
            color: tokens.onSurface,
            fontFeatures: AppTypography.tabularMd.fontFeatures,
          ),
          maxLines: 1,
        ),
        Text(
          _caption,
          style: AppTypography.labelSm.copyWith(color: tokens.textSecondary),
          maxLines: 1,
        ),
      ],
    );
  }
}
