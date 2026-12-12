import '../../../../core/constants/app_strings.dart';
import '../../../../core/ui/material_export.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../core/widgets/app_sheet_action_row.dart';

/// Opens the theme picker. The choice applies immediately.
Future<void> showThemeSheet(
  BuildContext context, {
  required ThemeMode current,
  required ValueChanged<ThemeMode> onSelected,
}) {
  return AppBottomSheet.show<void>(
    context,
    title: AppStrings.theme,
    child: AppSheetActionList(
      children: [
        for (final option in _options)
          AppSheetActionRow(
            label: option.label,
            isSelected: current == option.mode,
            onTap: () {
              onSelected(option.mode);
              Navigator.of(context, rootNavigator: true).pop();
            },
          ),
      ],
    ),
  );
}

const List<({ThemeMode mode, String label})> _options = [
  (mode: ThemeMode.light, label: AppStrings.light),
  (mode: ThemeMode.dark, label: AppStrings.dark),
  (mode: ThemeMode.system, label: AppStrings.systemDefault),
];
