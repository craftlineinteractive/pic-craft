import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/ui/material_export.dart';
import '../../../../core/utils/date_label.dart';
import '../../../../core/widgets/app_thumbnail.dart';
import '../../domain/history_entry.dart';
import '../../../../app/theme/app_sizes.dart';

/// One row of the History list.
class HistoryItemTile extends StatelessWidget {
  /// Creates a history row.
  const HistoryItemTile({
    super.key,
    required this.entry,
    required this.onTap,
    required this.onMore,
  });

  /// Entry shown by the row.
  final HistoryEntry entry;

  /// Tapping the row text or thumbnail.
  final VoidCallback onTap;

  /// Tapping the overflow button.
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Semantics(
      button: true,
      label: entry.fileName,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pageMargin,
            vertical: AppSpacing.gutterSm,
          ),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: tokens.outline)),
          ),
          child: Row(
            children: [
              AppThumbnail(
                assetPath: entry.thumbnailAsset,
                size: AppSizes.control48,
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      entry.fileName,
                      style: AppTypography.titleMd.copyWith(
                        color: tokens.onSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${entry.action.label} · '
                      '${DateLabel.entryLabel(entry.timestamp)}',
                      style: AppTypography.labelSm.copyWith(
                        color: tokens.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      entry.formatAndSize,
                      style: AppTypography.tabularSm.copyWith(
                        color: tokens.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Semantics(
                button: true,
                label: AppStrings.moreActionsFor(entry.fileName),
                child: InkResponse(
                  onTap: onMore,
                  radius: 20,
                  child: SizedBox(
                    width: AppSizes.control40,
                    height: AppSizes.control40,
                    child: Icon(
                      AppIcons.moreVertical,
                      size: AppSizes.icon16,
                      color: tokens.textSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
