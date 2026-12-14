import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/ui/material_export.dart';
import '../../../editor/domain/editor_edits.dart';
import '../../../editor/domain/editor_session.dart';
import '../../../editor/presentation/widgets/edited_image_view.dart';
import '../../../../app/theme/app_sizes.dart';

/// Preview of the exported image with the file info line.
class ExportPreviewSection extends StatelessWidget {
  /// Creates the section.
  const ExportPreviewSection({
    super.key,
    required this.session,
    required this.edits,
    required this.infoLabel,
  });

  /// Source image.
  final EditorSession session;

  /// Edits to preview.
  final EditorEdits edits;

  /// "JPG · 4000 × 3000 px · 4.8 MB".
  final String infoLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.gutterMd,
        vertical: AppSpacing.gutterMd,
      ),
      decoration: BoxDecoration(
        color: isDark ? tokens.surface : tokens.surfaceSecondary,
        border: Border(bottom: BorderSide(color: tokens.outline)),
      ),
      child: Column(
        children: [
          SizedBox(
            height: AppSizes.previewLg,
            width: double.infinity,
            child: EditedImageView(
              session: session,
              edits: edits,
              radius: AppRadius.base,
            ),
          ),
          const SizedBox(height: AppSpacing.gutterSm),
          Text(
            infoLabel,
            textAlign: TextAlign.center,
            style: AppTypography.tabularSm.copyWith(
              color: tokens.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
