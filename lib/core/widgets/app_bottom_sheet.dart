import '../../app/theme/app_color_tokens.dart';
import '../../app/theme/app_sizes.dart';
import '../../app/theme/app_radius.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import '../constants/app_icons.dart';
import '../ui/material_export.dart';
import 'app_icon_button.dart';

/// Bottom sheet shell with a drag handle, a title and an optional close button.
abstract final class AppBottomSheet {
  /// Shows the sheet above the bottom navigation bar.
  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required Widget child,
    bool showClose = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (sheetContext) =>
          _AppBottomSheetBody(title: title, showClose: showClose, child: child),
    );
  }
}

class _AppBottomSheetBody extends StatelessWidget {
  const _AppBottomSheetBody({
    required this.title,
    required this.showClose,
    required this.child,
  });

  final String title;
  final bool showClose;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? tokens.surfaceElevated
            : tokens.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.xl),
        ),
        border: Border(top: BorderSide(color: tokens.outline)),
      ),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.gutterLg,
        AppSpacing.gutterSm,
        AppSpacing.gutterLg,
        AppSpacing.gutterLg + bottomInset,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: AppSizes.control40,
              height: 2,
              decoration: BoxDecoration(
                color: tokens.outlineStrong,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.gutterMd),
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.titleMd.copyWith(
                    color: tokens.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (showClose)
                AppIconButton(
                  icon: AppIcons.close,
                  semanticLabel: 'Close',
                  visualSize: AppSizes.control36,
                  onPressed: () => Navigator.of(context).pop(),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.gutterSm),
          child,
        ],
      ),
    );
  }
}
