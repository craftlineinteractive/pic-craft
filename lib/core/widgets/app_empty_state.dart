import '../../app/theme/app_color_tokens.dart';
import '../../app/theme/app_sizes.dart';
import '../../app/theme/app_radius.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import '../ui/material_export.dart';

/// Empty state in two sizes: a framed block for Home and a centred block for
/// History.
class AppEmptyState extends StatelessWidget {
  /// Creates an empty state.
  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.compact = false,
  });

  /// Glyph shown in the circle or block.
  final IconData icon;

  /// Heading.
  final String title;

  /// Body text.
  final String message;

  /// Uses the compact framed block instead of the full centred state.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    if (compact) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.gutterMd,
          vertical: AppSpacing.gutterLg,
        ),
        decoration: BoxDecoration(
          color: tokens.surfaceSecondary,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: tokens.outline),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: AppTypography.labelMd.copyWith(color: tokens.onSurface),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.gutterXs),
            Text(
              message,
              style: AppTypography.labelSm.copyWith(
                color: tokens.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.pageMargin,
        vertical: AppSpacing.gutterXl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: AppSizes.control48,
            height: AppSizes.control48,
            decoration: BoxDecoration(
              color: tokens.surfaceSecondary,
              shape: BoxShape.circle,
              border: Border.all(color: tokens.outline),
            ),
            child: Icon(
              icon,
              size: AppSizes.icon24,
              color: tokens.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.gutterSm),
          Text(
            title,
            style: AppTypography.titleMd.copyWith(color: tokens.onSurface),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.gutterSm),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSizes.contentMax),
            child: Text(
              message,
              style: AppTypography.bodyMd.copyWith(color: tokens.textSecondary),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
