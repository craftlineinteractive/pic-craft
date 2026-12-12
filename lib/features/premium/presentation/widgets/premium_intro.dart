import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/ui/material_export.dart';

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
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: tokens.surfaceSecondary,
            shape: BoxShape.circle,
            border: Border.all(color: tokens.outlineStrong),
          ),
          child: Icon(AppIcons.crown, size: 24, color: tokens.accent),
        ),
        const SizedBox(height: 8),
        Text(
          AppStrings.premiumIntro,
          style: AppTypography.titleLg.copyWith(color: tokens.onBackground),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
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
