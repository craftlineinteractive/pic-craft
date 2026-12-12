import '../../../../core/constants/app_strings.dart';
import '../../../../core/ui/material_export.dart';
import '../../../../core/widgets/app_top_bar.dart';

/// Placeholder for the History screen. Replaced in phase B1.2.
class HistoryScreen extends StatelessWidget {
  /// Creates the History screen.
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        AppTopBar(title: AppStrings.historyTitle),
        Expanded(child: Center(child: Text('History'))),
      ],
    );
  }
}
