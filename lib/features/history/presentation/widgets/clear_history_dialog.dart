import '../../../../core/constants/app_strings.dart';
import '../../../../core/ui/material_export.dart';
import '../../../../core/widgets/app_confirm_dialog.dart';

/// Asks the user before the whole history is removed.
Future<bool> confirmClearHistory(BuildContext context) async {
  final result = await AppConfirmDialog.show(
    context,
    title: AppStrings.clearHistoryQuestion,
    message: AppStrings.clearHistoryBody,
    cancelLabel: AppStrings.cancel,
    confirmLabel: AppStrings.clear,
  );
  return result ?? false;
}
