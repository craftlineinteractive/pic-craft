import '../../app/theme/app_color_tokens.dart';
import '../../app/theme/app_sizes.dart';
import '../../app/theme/app_radius.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import '../ui/material_export.dart';
import 'app_button.dart';

/// Confirmation dialog used before a destructive action.
abstract final class AppConfirmDialog {
  /// Shows the dialog. Resolves to true when the user confirms.
  static Future<bool?> show(
    BuildContext context, {
    required String title,
    required String message,
    String cancelLabel = 'Cancel',
    String confirmLabel = 'Clear',
  }) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => _AppConfirmDialog(
        title: title,
        message: message,
        cancelLabel: cancelLabel,
        confirmLabel: confirmLabel,
      ),
    );
  }
}

class _AppConfirmDialog extends StatelessWidget {
  const _AppConfirmDialog({
    required this.title,
    required this.message,
    required this.cancelLabel,
    required this.confirmLabel,
  });

  final String title;
  final String message;
  final String cancelLabel;
  final String confirmLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      backgroundColor: tokens.surfaceElevated,
      surfaceTintColor: tokens.surfaceElevated,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: tokens.outline),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.dialogMaxWidth),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.gutterLg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                style: AppTypography.titleMd.copyWith(color: tokens.onSurface),
              ),
              const SizedBox(height: AppSpacing.gutterXs),
              Text(
                message,
                style: AppTypography.bodyMd.copyWith(
                  color: tokens.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.gutterMd),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  AppButton(
                    label: cancelLabel,
                    onPressed: () => Navigator.of(context).pop(false),
                    variant: AppButtonVariant.tertiary,
                    size: AppButtonSize.h36,
                    expand: false,
                  ),
                  const SizedBox(width: AppSpacing.gutterSm),
                  AppButton(
                    label: confirmLabel,
                    onPressed: () => Navigator.of(context).pop(true),
                    size: AppButtonSize.h36,
                    expand: false,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
