import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_sizes.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/ui/material_export.dart';
import '../../../../app/theme/app_spacing.dart';

/// Size and format caption plus the Fit button, overlaid on the canvas.
class CanvasInfoChip extends StatelessWidget {
  /// Creates the overlay row.
  const CanvasInfoChip({
    super.key,
    required this.width,
    required this.height,
    required this.formatLabel,
    required this.onFit,
  });

  /// Current output width in pixels.
  final int width;

  /// Current output height in pixels.
  final int height;

  /// Format caption such as JPG.
  final String formatLabel;

  /// Fit handler.
  final VoidCallback onFit;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IgnorePointer(
          child: _Chip(
            child: Text(
              '$width \u00D7 $height \u00B7 $formatLabel',
              style: AppTypography.tabularSm.copyWith(
                color: context.tokens.textSecondary,
              ),
            ),
          ),
        ),
        Semantics(
          button: true,
          label: AppStrings.editorFit,
          child: Tooltip(
            message: AppStrings.editorFit,
            child: InkResponse(
              onTap: onFit,
              radius: 24,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 12,
                ),
                child: _Chip(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        AppIcons.fitToScreen,
                        size: AppSizes.icon12,
                        color: context.tokens.onSurface,
                      ),
                      const SizedBox(width: AppSpacing.gutterXs),
                      Text(
                        AppStrings.editorFit,
                        style: AppTypography.tabularSm.copyWith(
                          color: context.tokens.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: isDark ? tokens.surfaceElevated : tokens.surface,
        borderRadius: BorderRadius.circular(AppRadius.base),
        border: Border.all(color: tokens.outline),
      ),
      child: child,
    );
  }
}
