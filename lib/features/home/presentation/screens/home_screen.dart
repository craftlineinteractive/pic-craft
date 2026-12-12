import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/ui/material_export.dart';
import '../../../../core/widgets/app_top_bar.dart';

/// Placeholder for the Home screen. Replaced in phase B1.1.
class HomeScreen extends StatelessWidget {
  /// Creates the Home screen.
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const AppTopBar(title: AppStrings.appTitle),
        Expanded(
          child: Center(
            child: Text(
              AppStrings.appTitle,
              style: AppTypography.titleMd.copyWith(
                color: context.tokens.onBackground,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
