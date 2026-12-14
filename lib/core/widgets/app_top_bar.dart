import '../../app/theme/app_color_tokens.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import '../constants/app_constants.dart';
import '../ui/material_export.dart';

/// App bar used by every screen: a title, an optional leading widget and
/// optional actions.
class AppTopBar extends StatelessWidget {
  /// Creates a top bar.
  const AppTopBar({
    super.key,
    required this.title,
    this.leading,
    this.actions = const [],
    this.horizontalPadding = 16,
    this.showBottomBorder = true,
  });

  /// Bar title.
  final String title;

  /// Widget before the title.
  final Widget? leading;

  /// Widgets after the title.
  final List<Widget> actions;

  /// Left and right padding.
  final double horizontalPadding;

  /// Draws the 1 px bottom border.
  final bool showBottomBorder;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return SafeArea(
      bottom: false,
      child: Container(
        constraints: const BoxConstraints(
          minHeight: AppConstants.topBarMinHeight,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding,
          vertical: AppConstants.topBarVerticalPadding,
        ),
        decoration: BoxDecoration(
          color: tokens.background,
          border: showBottomBorder
              ? Border(bottom: BorderSide(color: tokens.outline))
              : null,
        ),
        child: Row(
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: AppSpacing.gutterSm),
            ],
            Expanded(
              child: Text(
                title,
                style: AppTypography.titleLg.copyWith(
                  color: tokens.onBackground,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            ...actions,
          ],
        ),
      ),
    );
  }
}
