import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/ui/material_export.dart';

/// File name, format line and save folder under the result preview.
class ExportResultInfo extends StatelessWidget {
  /// Creates the info block.
  const ExportResultInfo({
    super.key,
    required this.fileName,
    required this.infoLabel,
    required this.savePath,
  });

  /// Name with the extension.
  final String fileName;

  /// "JPG · 4000 × 3000 px · 4.8 MB".
  final String infoLabel;

  /// Folder shown to the user.
  final String savePath;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Column(
      children: [
        Text(
          fileName,
          textAlign: TextAlign.center,
          style: AppTypography.titleMd.copyWith(color: tokens.onBackground),
        ),
        const SizedBox(height: AppSpacing.gutterXs),
        Text(
          infoLabel,
          textAlign: TextAlign.center,
          style: AppTypography.tabularSm.copyWith(color: tokens.textSecondary),
        ),
        const SizedBox(height: AppSpacing.gutterXs),
        Text(
          savePath,
          textAlign: TextAlign.center,
          style: AppTypography.labelSm.copyWith(color: tokens.textSecondary),
        ),
      ],
    );
  }
}
