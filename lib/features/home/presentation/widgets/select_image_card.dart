import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/ui/material_export.dart';
import '../../../../core/utils/coming_soon.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../app/theme/app_sizes.dart';

/// Large card that starts the image flow.
class SelectImageCard extends StatelessWidget {
  /// Creates the select image card.
  const SelectImageCard({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.gutterLg,
        vertical: AppSpacing.gutterXl,
      ),
      decoration: BoxDecoration(
        color: isDark ? tokens.surface : tokens.surfaceSecondary,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: tokens.outline),
      ),
      child: Column(
        children: [
          Container(
            width: AppSizes.control56,
            height: AppSizes.control56,
            decoration: BoxDecoration(
              color: isDark ? tokens.surfaceElevated : tokens.surface,
              shape: BoxShape.circle,
              border: Border.all(color: tokens.outline),
            ),
            child: Icon(
              AppIcons.imagePlus,
              size: AppSizes.icon28,
              color: tokens.onSurface,
            ),
          ),
          const SizedBox(height: AppSpacing.gutterMd),
          Text(
            AppStrings.selectImage,
            style: AppTypography.titleLg.copyWith(color: tokens.onSurface),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.gutterXs),
          Text(
            AppStrings.selectImageBody,
            style: AppTypography.bodyMd.copyWith(color: tokens.textSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.gutterMd + AppSpacing.gutterXs),
          AppButton(
            label: AppStrings.chooseImage,
            icon: AppIcons.images,
            size: AppButtonSize.h44,
            onPressed: () => showComingSoon(context, AppStrings.chooseImage),
          ),
          const SizedBox(height: AppSpacing.gutterXs),
          AppButton(
            label: AppStrings.browseFiles,
            icon: AppIcons.folderOpen,
            variant: AppButtonVariant.tertiary,
            size: AppButtonSize.h40,
            onPressed: () => showComingSoon(context, AppStrings.browseFiles),
          ),
        ],
      ),
    );
  }
}
