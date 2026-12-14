import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/ui/material_export.dart';

/// Two static placeholder bars for a price that is still loading.
class PlanPriceSkeleton extends StatelessWidget {
  /// Creates the skeleton.
  const PlanPriceSkeleton({super.key, this.onSelectedCard = false});

  /// Uses a stronger bar on the selected card, where the default blends in.
  final bool onSelectedCard;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final barColor = onSelectedCard
        ? tokens.outlineStrong
        : tokens.surfaceSelected;
    Widget bar(double width, double height) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: barColor,
        borderRadius: BorderRadius.circular(AppRadius.xs),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        bar(56, AppSpacing.gutterMd),
        const SizedBox(height: AppSpacing.gutterXs),
        bar(40, AppSpacing.gutterSm + 2),
      ],
    );
  }
}
