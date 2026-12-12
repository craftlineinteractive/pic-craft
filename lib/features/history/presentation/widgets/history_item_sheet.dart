import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/ui/material_export.dart';
import '../../../../core/utils/coming_soon.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../core/widgets/app_sheet_action_row.dart';
import '../../domain/history_entry.dart';

/// Opens the per-entry action sheet.
Future<void> showHistoryItemSheet(
  BuildContext context, {
  required HistoryEntry entry,
  required VoidCallback onOpen,
  required VoidCallback onDelete,
}) {
  return AppBottomSheet.show<void>(
    context,
    title: entry.fileName,
    child: AppSheetActionList(
      children: [
        AppSheetActionRow(
          icon: AppIcons.slidersHorizontal,
          label: AppStrings.openInEditor,
          onTap: () => _popThen(context, onOpen),
        ),
        AppSheetActionRow(
          icon: AppIcons.share,
          label: AppStrings.share,
          onTap: () => _popThen(
            context,
            () => showComingSoon(context, AppStrings.share),
          ),
        ),
        AppSheetActionRow(
          icon: AppIcons.download,
          label: AppStrings.saveToGallery,
          onTap: () => _popThen(
            context,
            () => showComingSoon(context, AppStrings.saveToGallery),
          ),
        ),
        AppSheetActionRow(
          icon: AppIcons.info,
          label: AppStrings.viewImageDetails,
          onTap: () => _popThen(
            context,
            () => showComingSoon(context, AppStrings.viewImageDetails),
          ),
        ),
        AppSheetActionRow(
          icon: AppIcons.trash,
          label: AppStrings.deleteFromHistory,
          destructive: true,
          onTap: () => _popThen(context, onDelete),
        ),
      ],
    ),
  );
}

void _popThen(BuildContext context, VoidCallback action) {
  Navigator.of(context, rootNavigator: true).pop();
  action();
}
