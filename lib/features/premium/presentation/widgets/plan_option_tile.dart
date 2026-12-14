import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/ui/material_export.dart';
import '../../domain/plan_price.dart';
import '../../domain/plan_prices_state.dart';
import '../../domain/premium_plan.dart';
import 'plan_price_column.dart';

/// Selectable plan card with name, period line and price.
class PlanOptionTile extends StatelessWidget {
  /// Creates a plan card.
  const PlanOptionTile({
    super.key,
    required this.plan,
    required this.selected,
    required this.onTap,
    required this.status,
    this.price,
  });

  /// Plan shown by the card.
  final PremiumPlan plan;

  /// Whether this plan is selected.
  final bool selected;

  /// Tap handler.
  final VoidCallback onTap;

  /// Status of the price request.
  final PlanPricesStatus status;

  /// Loaded price of this plan, or null.
  final PlanPrice? price;

  String get _subtitle {
    final equivalent = price?.formattedMonthlyEquivalent;
    if (status == PlanPricesStatus.loaded &&
        plan == PremiumPlan.yearly &&
        equivalent != null) {
      return '${AppStrings.periodYearlyPlain} · '
          '${AppStrings.aboutMonthly(equivalent)}';
    }
    return plan.periodLine;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = selected
        ? (isDark ? tokens.surfaceElevated : tokens.surfaceSelected)
        : (isDark ? tokens.surface : tokens.surfaceSecondary);
    final borderColor = selected ? tokens.onSurface : tokens.outline;

    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      checked: selected,
      label: plan.label,
      child: Material(
        color: background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: borderColor, width: selected ? 2 : 1),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.gutterMd),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Wrap(
                        spacing: AppSpacing.gutterSm,
                        runSpacing: AppSpacing.gutterXs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            plan.label,
                            style: AppTypography.titleMd.copyWith(
                              color: tokens.onSurface,
                            ),
                          ),
                          if (plan.badge != null)
                            _Badge(
                              text: plan.badge!,
                              highlighted: plan == PremiumPlan.yearly,
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.gutterXs),
                      Text(
                        _subtitle,
                        style: AppTypography.labelSm.copyWith(
                          color: tokens.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.gutterSm),
                PlanPriceColumn(
                  plan: plan,
                  price: price,
                  status: status,
                  onSelectedCard: selected,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.text, required this.highlighted});

  final String text;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.gutterSm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: highlighted ? tokens.accent : tokens.surface,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: highlighted ? null : Border.all(color: tokens.outline),
      ),
      child: Text(
        text,
        style: AppTypography.labelSm.copyWith(
          color: highlighted ? tokens.onAccent : tokens.textSecondary,
        ),
      ),
    );
  }
}
