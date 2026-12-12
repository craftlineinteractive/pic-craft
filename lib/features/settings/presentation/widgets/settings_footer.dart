import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/ui/material_export.dart';

/// Product name and version at the end of Settings.
class SettingsFooter extends StatelessWidget {
  /// Creates the footer.
  const SettingsFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.pageMargin,
        vertical: AppSpacing.gutterLg,
      ),
      child: Column(
        children: [
          Text(
            AppStrings.appTitle,
            style: AppTypography.labelMd.copyWith(color: tokens.textSecondary),
          ),
          Text(
            AppStrings.versionLine,
            style: AppTypography.labelSm.copyWith(color: tokens.textSecondary),
          ),
        ],
      ),
    );
  }
}
