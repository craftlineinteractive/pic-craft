import '../../app/theme/app_color_tokens.dart';
import '../../app/theme/app_sizes.dart';
import '../../app/theme/app_radius.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import '../constants/app_icons.dart';
import '../ui/material_export.dart';

/// One tappable row inside a bottom sheet, with an icon and an optional check
/// mark that marks the active choice.
class AppSheetActionRow extends StatelessWidget {
  /// Creates a sheet action row.
  const AppSheetActionRow({
    super.key,
    this.icon,
    required this.label,
    required this.onTap,
    this.isSelected = false,
    this.destructive = false,
  });

  /// Leading icon. Null when the row shows a label only.
  final IconData? icon;

  /// Row label.
  final String label;

  /// Tap handler.
  final VoidCallback onTap;

  /// Shows a check mark after the label.
  final bool isSelected;

  /// Uses the error color for the label and icon.
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final color = destructive ? tokens.error : tokens.onSurface;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: SizedBox(
        height: AppSizes.control44,
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: AppSizes.icon16, color: color),
              const SizedBox(width: AppSpacing.gutterSm),
            ],
            Expanded(
              child: Text(
                label,
                style: AppTypography.labelMd.copyWith(color: color),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (isSelected)
              Icon(AppIcons.check, size: AppSizes.icon16, color: color),
          ],
        ),
      ),
    );
  }
}

/// A column of sheet rows with a divider between them.
class AppSheetActionList extends StatelessWidget {
  /// Creates the list.
  const AppSheetActionList({super.key, required this.children});

  /// Rows in the list.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var index = 0; index < children.length; index++) ...[
          if (index > 0) Divider(height: 1, color: tokens.outline),
          children[index],
        ],
      ],
    );
  }
}
