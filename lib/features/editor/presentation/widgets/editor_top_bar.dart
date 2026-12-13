import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_sizes.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/ui/material_export.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../../../core/widgets/app_top_bar.dart';

/// Compact editor top bar: back, title, undo, redo and Export.
class EditorTopBar extends StatelessWidget {
  /// Creates the top bar.
  const EditorTopBar({
    super.key,
    required this.canUndo,
    required this.canRedo,
    required this.onBack,
    required this.onUndo,
    required this.onRedo,
    required this.onExport,
  });

  /// Enables the undo button.
  final bool canUndo;

  /// Enables the redo button.
  final bool canRedo;

  /// Back handler.
  final VoidCallback onBack;

  /// Undo handler.
  final VoidCallback onUndo;

  /// Redo handler.
  final VoidCallback onRedo;

  /// Export handler.
  final VoidCallback onExport;

  @override
  Widget build(BuildContext context) {
    return AppTopBar(
      title: AppStrings.editorTitle,
      horizontalPadding: 8,
      leading: AppIconButton(
        icon: AppIcons.arrowLeft,
        semanticLabel: AppStrings.back,
        onPressed: onBack,
      ),
      actions: [
        _HistoryButton(
          icon: AppIcons.undo,
          label: AppStrings.editorUndo,
          enabled: canUndo,
          onPressed: onUndo,
        ),
        _HistoryButton(
          icon: AppIcons.redo,
          label: AppStrings.editorRedo,
          enabled: canRedo,
          onPressed: onRedo,
        ),
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: AppButton(
            label: AppStrings.editorExport,
            icon: AppIcons.share,
            onPressed: onExport,
            size: AppButtonSize.h36,
            expand: false,
          ),
        ),
      ],
    );
  }
}

class _HistoryButton extends StatelessWidget {
  const _HistoryButton({
    required this.icon,
    required this.label,
    required this.enabled,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: Opacity(
        opacity: enabled ? 1 : 0.35,
        child: SizedBox(
          width: AppSizes.control48,
          height: AppSizes.control48,
          child: InkResponse(
            onTap: enabled ? onPressed : null,
            radius: 20,
            child: Center(
              child: SizedBox(
                width: AppSizes.control36,
                height: AppSizes.control36,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    size: AppSizes.icon16,
                    color: tokens.onBackground,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
