import '../../../../core/constants/app_strings.dart';
import '../../../../core/ui/material_export.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../core/widgets/app_sheet_action_row.dart';
import '../../domain/settings_values.dart';

/// Opens the default export format picker. ADDITION: no mockup exists.
Future<void> showFormatSheet(
  BuildContext context, {
  required ExportFormat selected,
  required ValueChanged<ExportFormat> onSelected,
}) {
  return AppBottomSheet.show<void>(
    context,
    title: AppStrings.defaultExportFormat,
    child: AppSheetActionList(
      children: [
        for (final format in ExportFormat.values)
          AppSheetActionRow(
            label: format.label,
            isSelected: selected == format,
            onTap: () {
              onSelected(format);
              Navigator.of(context, rootNavigator: true).pop();
            },
          ),
      ],
    ),
  );
}
