import '../constants/app_strings.dart';
import '../ui/material_export.dart';

/// Shows the standard message for an action that belongs to a later prompt.
void showComingSoon(BuildContext context, String featureName) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(AppStrings.comingSoon(featureName)),
      duration: const Duration(seconds: 2),
    ),
  );
}
