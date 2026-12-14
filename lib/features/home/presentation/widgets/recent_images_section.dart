import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/ui/material_export.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../history/domain/history_entry.dart';
import 'recent_image_tile.dart';

/// Recent images heading, four-column grid and empty block.
class RecentImagesSection extends StatelessWidget {
  /// Creates the recent images section.
  const RecentImagesSection({
    super.key,
    required this.entries,
    required this.onViewAll,
    required this.onOpenEntry,
  });

  /// Up to four recent entries.
  final List<HistoryEntry> entries;

  /// Called when View All is tapped.
  final VoidCallback onViewAll;

  /// Called when a tile is tapped.
  final ValueChanged<HistoryEntry> onOpenEntry;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                AppStrings.recentImages,
                style: AppTypography.titleMd.copyWith(
                  color: tokens.onBackground,
                ),
              ),
            ),
            InkWell(
              onTap: onViewAll,
              borderRadius: BorderRadius.circular(4),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 4,
                  vertical: AppSpacing.gutterXs,
                ),
                child: Text(
                  AppStrings.viewAll,
                  style: AppTypography.labelSm.copyWith(
                    color: tokens.textSecondary,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.gutterSm),
        if (entries.isEmpty)
          const AppEmptyState(
            icon: AppIcons.images,
            title: AppStrings.noRecentImages,
            message: AppStrings.noRecentImagesBody,
            compact: true,
          )
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var index = 0; index < entries.length; index++) ...[
                if (index > 0) const SizedBox(width: AppSpacing.gutterXs),
                Expanded(
                  child: RecentImageTile(
                    entry: entries[index],
                    onTap: () => onOpenEntry(entries[index]),
                  ),
                ),
              ],
            ],
          ),
      ],
    );
  }
}
