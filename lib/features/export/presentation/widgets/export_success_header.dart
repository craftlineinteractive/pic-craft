import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_sizes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/ui/material_export.dart';

/// Check badge, success headline and the short subline.
class ExportSuccessHeader extends StatelessWidget {
  /// Creates the header.
  const ExportSuccessHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.gutterMd),
      child: Column(
        children: [
          Container(
            width: AppSizes.control48,
            height: AppSizes.control48,
            decoration: BoxDecoration(
              color: isDark ? tokens.surface : tokens.surfaceSecondary,
              shape: BoxShape.circle,
              border: Border.all(color: tokens.outline),
            ),
            child: Icon(
              AppIcons.check,
              size: AppSizes.icon24,
              color: tokens.success,
            ),
          ),
          const SizedBox(height: AppSpacing.gutterSm),
          Text(
            AppStrings.exportSuccessTitle,
            textAlign: TextAlign.center,
            style: AppTypography.headlineMd.copyWith(
              color: tokens.onBackground,
            ),
          ),
          const SizedBox(height: AppSpacing.gutterSm),
          Text(
            AppStrings.exportSuccessSubtitle,
            textAlign: TextAlign.center,
            style: AppTypography.bodyMd.copyWith(color: tokens.textSecondary),
          ),
        ],
      ),
    );
  }
}
