import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/ui/material_export.dart';
import '../../../../core/widgets/app_logo_mark.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../app/router/app_router.dart';
import '../../../../app/theme/app_sizes.dart';
import '../../../../app/theme/app_spacing.dart';

/// Home top bar: logo tile, product name and the PRO pill.
class HomeTopBar extends StatelessWidget {
  /// Creates the Home top bar.
  const HomeTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppTopBar(
      title: AppStrings.appTitle,
      leading: Container(
        width: AppSizes.control32,
        height: AppSizes.control32,
        decoration: BoxDecoration(
          color: isDark ? tokens.surfaceElevated : tokens.surfaceSecondary,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: tokens.outline),
        ),
        child: const Center(child: AppLogoMark(size: AppSizes.icon16)),
      ),
      actions: [
        Semantics(
          button: true,
          label: AppStrings.proTitle,
          child: Material(
            color: isDark ? tokens.surfaceElevated : tokens.surfaceSecondary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.full),
              side: BorderSide(color: tokens.outlineStrong),
            ),
            child: InkWell(
              onTap: () => goToPremium(context),
              borderRadius: BorderRadius.circular(AppRadius.full),
              child: Container(
                height: AppSizes.control28,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      AppIcons.crown,
                      size: AppSizes.icon14,
                      color: tokens.onSurface,
                    ),
                    const SizedBox(width: AppSpacing.gutterXs),
                    Text(
                      AppStrings.pro,
                      style: AppTypography.labelSm.copyWith(
                        color: tokens.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
