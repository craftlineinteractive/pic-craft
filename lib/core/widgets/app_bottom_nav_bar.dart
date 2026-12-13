import '../../app/theme/app_color_tokens.dart';
import '../../app/theme/app_sizes.dart';
import '../../app/theme/app_radius.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import '../ui/material_export.dart';

/// Three-item bottom navigation bar.
class AppBottomNavBar extends StatelessWidget {
  /// Creates the bottom navigation bar.
  const AppBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  /// Index of the active tab.
  final int currentIndex;

  /// Called with the tapped tab index.
  final ValueChanged<int> onTap;

  /// Icon and label of each tab.
  final List<({IconData icon, String label})> items;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    return Container(
      decoration: BoxDecoration(
        color: tokens.surface,
        border: Border(top: BorderSide(color: tokens.outline)),
      ),
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 16),
        child: Row(
          children: [
            for (var index = 0; index < items.length; index++) ...[
              if (index > 0) const SizedBox(width: AppSpacing.gutterXs),
              Expanded(
                child: _NavItem(
                  icon: items[index].icon,
                  label: items[index].label,
                  selected: index == currentIndex,
                  onTap: () => onTap(index),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final color = selected ? tokens.onSurface : tokens.textSecondary;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.base),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSpacing.touchTarget),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.gutterXs),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: AppSizes.control48,
                  height: AppSizes.control28,
                  decoration: BoxDecoration(
                    color: selected ? tokens.surfaceSelected : null,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Icon(icon, size: AppSizes.icon20, color: color),
                ),
                const SizedBox(height: AppSpacing.gutterXs),
                Text(
                  label,
                  style: AppTypography.labelSm.copyWith(color: color),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
