import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/ui/material_export.dart';
import '../../../../core/widgets/app_button.dart';

/// Share, Edit Again and Done actions of the complete screen.
class ExportCompleteActions extends StatelessWidget {
  /// Creates the actions.
  const ExportCompleteActions({
    super.key,
    required this.onShare,
    required this.onEditAgain,
    required this.onDone,
  });

  /// Share handler.
  final VoidCallback onShare;

  /// Edit Again handler.
  final VoidCallback onEditAgain;

  /// Done handler.
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppButton(
          label: AppStrings.exportShareImage,
          icon: AppIcons.share,
          onPressed: onShare,
        ),
        const SizedBox(height: AppSpacing.gutterSm),
        AppButton(
          label: AppStrings.exportEditAgain,
          icon: AppIcons.draw,
          variant: AppButtonVariant.secondary,
          onPressed: onEditAgain,
        ),
        const SizedBox(height: AppSpacing.gutterSm),
        AppButton(
          label: AppStrings.exportDone,
          variant: AppButtonVariant.text,
          size: AppButtonSize.h40,
          onPressed: onDone,
        ),
      ],
    );
  }
}
