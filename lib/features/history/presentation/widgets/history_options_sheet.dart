import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/ui/material_export.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../core/widgets/app_sheet_action_row.dart';
import '../../application/history_controller.dart';

/// Opens the History options sheet: sort order and clear history.
Future<void> showHistoryOptionsSheet(
  BuildContext context, {
  required HistorySort sort,
  required ValueChanged<HistorySort> onSort,
  required VoidCallback onClearHistory,
}) {
  return AppBottomSheet.show<void>(
    context,
    title: AppStrings.historyOptionsTitle,
    child: AppSheetActionList(
      children: [
        AppSheetActionRow(
          icon: AppIcons.sortNewest,
          label: AppStrings.sortByNewest,
          isSelected: sort == HistorySort.newest,
          onTap: () {
            onSort(HistorySort.newest);
            Navigator.of(context, rootNavigator: true).pop();
          },
        ),
        AppSheetActionRow(
          icon: AppIcons.sortOldest,
          label: AppStrings.sortByOldest,
          isSelected: sort == HistorySort.oldest,
          onTap: () {
            onSort(HistorySort.oldest);
            Navigator.of(context, rootNavigator: true).pop();
          },
        ),
        AppSheetActionRow(
          icon: AppIcons.trash,
          label: AppStrings.clearHistory,
          destructive: true,
          onTap: () {
            Navigator.of(context, rootNavigator: true).pop();
            onClearHistory();
          },
        ),
      ],
    ),
  );
}
