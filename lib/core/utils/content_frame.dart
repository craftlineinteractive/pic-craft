import '../../app/theme/app_color_tokens.dart';
import '../constants/app_constants.dart';
import '../ui/material_export.dart';

/// Centres its child in a column of at most 430 logical pixels and fills the
/// rest of the window with the page background.
class ContentFrame extends StatelessWidget {
  /// Creates a content frame around [child].
  const ContentFrame({super.key, required this.child});

  /// The app content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.tokens.background,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppConstants.maxContentWidth,
          ),
          child: child,
        ),
      ),
    );
  }
}
