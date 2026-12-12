import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/ui/material_export.dart';
import '../../domain/premium_plan.dart';

/// Selectable plan card with name, period line and store column.
class PlanOptionTile extends StatelessWidget {
  /// Creates a plan card.
  const PlanOptionTile({
    super.key,
    required this.plan,
    required this.selected,
    required this.onTap,
  });

  /// Plan shown by the card.
  final PremiumPlan plan;

  /// Whether this plan is selected.
  final bool selected;

  /// Tap handler.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = selected
        ? (isDark ? tokens.surfaceElevated : tokens.surfaceSelected)
        : (isDark ? tokens.surface : tokens.surfaceSecondary);
    final borderColor = selected ? tokens.onSurface : tokens.outline;
    final captionColor = plan == PremiumPlan.yearly && isDark
        ? tokens.accent
        : tokens.textSecondary;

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
                        spacing: 8,
                        runSpacing: 2,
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
                      const SizedBox(height: 2),
                      Text(
                        plan.periodLine,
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
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      AppStrings.googlePlay,
                      style: AppTypography.titleMd.copyWith(
                        color: tokens.onSurface,
                        fontFeatures: AppTypography.tabularMd.fontFeatures,
                      ),
                      maxLines: 1,
                    ),
                    Text(
                      plan.storeCaption,
                      style: AppTypography.labelSm.copyWith(
                        color: captionColor,
                      ),
                      maxLines: 1,
                    ),
                  ],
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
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
