import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/ui/material_export.dart';
import '../../../../core/widgets/app_logo_mark.dart';
import '../../../../app/theme/app_sizes.dart';

/// Header of the processing screen: the logo tile and the product name.
class ProcessingHeader extends StatelessWidget {
  /// Creates the header.
  const ProcessingHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SafeArea(
      bottom: false,
      child: Container(
        constraints: const BoxConstraints(minHeight: AppSizes.control56),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.gutterMd,
          vertical: 6,
        ),
        child: Row(
          children: [
            Container(
              width: AppSizes.control32,
              height: AppSizes.control32,
              decoration: BoxDecoration(
                color: isDark
                    ? tokens.surfaceElevated
                    : tokens.surfaceSecondary,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: tokens.outline),
              ),
              child: const Center(child: AppLogoMark(size: AppSizes.icon16)),
            ),
            const SizedBox(width: AppSpacing.gutterSm),
            Expanded(
              child: Text(
                AppStrings.appTitle,
                style: AppTypography.titleLg.copyWith(
                  color: tokens.onBackground,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
