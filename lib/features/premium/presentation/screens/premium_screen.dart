import '../../../../core/constants/app_strings.dart';
import '../../../../core/ui/material_export.dart';
import '../../../../core/widgets/app_top_bar.dart';

/// Placeholder for the Premium screen. Replaced in phase B1.4.
class PremiumScreen extends StatelessWidget {
  /// Creates the Premium screen.
  const PremiumScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        AppTopBar(title: AppStrings.premiumTitle),
        Expanded(child: Center(child: Text('Premium'))),
      ],
    );
  }
}
