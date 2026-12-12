import '../../../../core/constants/app_strings.dart';
import '../../../../core/ui/material_export.dart';
import '../../../../core/widgets/app_top_bar.dart';

/// Placeholder for the Settings screen. Replaced in phase B1.3.
class SettingsScreen extends StatelessWidget {
  /// Creates the Settings screen.
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        AppTopBar(title: AppStrings.settingsTitle),
        Expanded(child: Center(child: Text('Settings'))),
      ],
    );
  }
}
