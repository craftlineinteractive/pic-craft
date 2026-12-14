import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/ui/material_export.dart';
import '../../../../app/theme/app_sizes.dart';
import '../../../../app/theme/app_spacing.dart';

/// Crown, headline and one-line pitch at the top of Premium.
class PremiumIntro extends StatelessWidget {
  /// Creates the intro block.
  const PremiumIntro({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Column(
      children: [
        Container(
          width: AppSizes.control48,
          height: AppSizes.control48,
          decoration: BoxDecoration(
            color: tokens.surfaceSecondary,
            shape: BoxShape.circle,
            border: Border.all(color: tokens.outlineStrong),
          ),
          child: Icon(
            AppIcons.crown,
            size: AppSizes.icon24,
            color: tokens.accent,
          ),
        ),
        const SizedBox(height: AppSpacing.gutterSm),
        Text(
          AppStrings.premiumIntro,
          style: AppTypography.titleLg.copyWith(color: tokens.onBackground),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.gutterXs),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.contentMax),
          child: Text(
            AppStrings.premiumIntroBody,
            style: AppTypography.bodyMd.copyWith(color: tokens.textSecondary),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}
