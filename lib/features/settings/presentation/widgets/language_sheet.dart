import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/ui/material_export.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../core/widgets/app_sheet_action_row.dart';

/// Opens the language picker. ADDITION: no mockup exists. English is the only
/// choice for now.
Future<void> showLanguageSheet(
  BuildContext context, {
  required String selected,
  required VoidCallback onSelected,
}) {
  return AppBottomSheet.show<void>(
    context,
    title: AppStrings.language,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSheetActionRow(
          label: AppStrings.english,
          isSelected: selected == AppStrings.english,
          onTap: () {
            onSelected();
            Navigator.of(context, rootNavigator: true).pop();
          },
        ),
        const SizedBox(height: AppSpacing.gutterSm),
        Text(
          AppStrings.languageSheetNote,
          style: AppTypography.labelSm.copyWith(
            color: context.tokens.textSecondary,
          ),
        ),
      ],
    ),
  );
}
