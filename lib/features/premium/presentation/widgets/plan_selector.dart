import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/ui/material_export.dart';
import '../../domain/plan_prices_state.dart';
import '../../domain/premium_plan.dart';
import 'plan_option_tile.dart';

/// Heading and the three plan cards.
class PlanSelector extends StatelessWidget {
  /// Creates the plan selector.
  const PlanSelector({
    super.key,
    required this.selected,
    required this.onSelected,
    required this.prices,
  });

  /// Active plan.
  final PremiumPlan selected;

  /// Called with the tapped plan.
  final ValueChanged<PremiumPlan> onSelected;

  /// Price state shared by the three cards.
  final PlanPricesState prices;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AppStrings.chooseYourPlan,
          style: AppTypography.labelMd.copyWith(color: tokens.onBackground),
        ),
        const SizedBox(height: AppSpacing.gutterSm),
        for (final plan in PremiumPlan.values) ...[
          if (plan != PremiumPlan.values.first)
            const SizedBox(height: AppSpacing.gutterSm),
          PlanOptionTile(
            plan: plan,
            selected: plan == selected,
            status: prices.status,
            price: prices.priceOf(plan),
            onTap: () => onSelected(plan),
          ),
        ],
      ],
    );
  }
}
