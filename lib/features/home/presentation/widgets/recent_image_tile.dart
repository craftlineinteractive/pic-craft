import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/ui/material_export.dart';
import '../../../../core/widgets/app_thumbnail.dart';
import '../../../history/domain/history_entry.dart';
import '../../../../app/theme/app_spacing.dart';

/// One cell of the Home recent grid.
class RecentImageTile extends StatelessWidget {
  /// Creates a recent image tile.
  const RecentImageTile({super.key, required this.entry, required this.onTap});

  /// Entry shown by the tile.
  final HistoryEntry entry;

  /// Tap handler.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Semantics(
      button: true,
      label: entry.fileName,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: AppThumbnail(assetPath: entry.thumbnailAsset),
            ),
            const SizedBox(height: AppSpacing.gutterXs),
            Text(
              entry.fileName,
              style: AppTypography.labelSm.copyWith(color: tokens.onSurface),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              entry.homeMeta,
              style: AppTypography.tabularSm.copyWith(
                color: tokens.textSecondary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
