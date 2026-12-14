import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/ui/material_export.dart';
import '../../../../core/widgets/app_icon_button.dart';

/// Inline banner shown when the plan prices fail to load.
class PlansErrorBanner extends StatelessWidget {
  /// Creates the banner.
  const PlansErrorBanner({super.key, required this.onRetry});

  /// Retry handler.
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.gutterMd),
        decoration: BoxDecoration(
          color: tokens.surfaceSecondary,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: tokens.outline),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    AppStrings.plansErrorTitle,
                    style: AppTypography.labelMd.copyWith(
                      color: tokens.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.gutterXs),
                  Text(
                    AppStrings.plansErrorBody,
                    style: AppTypography.labelSm.copyWith(
                      color: tokens.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            AppTextButton(label: AppStrings.retry, onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}
