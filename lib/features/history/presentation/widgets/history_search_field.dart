import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/ui/material_export.dart';
import '../../../../app/theme/app_sizes.dart';
import '../../../../app/theme/app_spacing.dart';

/// Search input with a leading icon and a clear button.
class HistorySearchField extends StatelessWidget {
  /// Creates the search field.
  const HistorySearchField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onClear,
  });

  /// Text controller.
  final TextEditingController controller;

  /// Focus node used by the top bar search button.
  final FocusNode focusNode;

  /// Called on every change.
  final ValueChanged<String> onChanged;

  /// Called by the clear button.
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final hasText = controller.text.isNotEmpty;
    return Container(
      height: AppSizes.control40,
      decoration: BoxDecoration(
        color: tokens.surfaceSecondary,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: tokens.outline),
      ),
      child: Row(
        children: [
          const SizedBox(width: AppSpacing.gutterInner),
          Icon(
            AppIcons.search,
            size: AppSizes.icon16,
            color: tokens.textSecondary,
          ),
          const SizedBox(width: AppSpacing.gutterTiny),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              onChanged: onChanged,
              textInputAction: TextInputAction.search,
              style: AppTypography.bodyMd.copyWith(color: tokens.onSurface),
              cursorColor: tokens.accent,
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: AppStrings.searchPlaceholder,
                hintStyle: AppTypography.bodyMd.copyWith(
                  color: tokens.textSecondary,
                ),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          if (hasText)
            Semantics(
              button: true,
              label: AppStrings.clearSearch,
              child: InkResponse(
                onTap: onClear,
                radius: AppRadius.full,
                child: SizedBox(
                  width: AppSizes.control28,
                  height: AppSizes.control28,
                  child: Icon(
                    AppIcons.close,
                    size: AppSizes.icon16,
                    color: tokens.textSecondary,
                  ),
                ),
              ),
            ),
          const SizedBox(width: AppSpacing.gutterTiny),
        ],
      ),
    );
  }
}
