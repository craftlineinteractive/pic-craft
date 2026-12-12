import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/ui/material_export.dart';
import 'premium_benefit_tile.dart';

/// Heading and the eight-benefit card.
class PremiumBenefitsSection extends StatelessWidget {
  /// Creates the benefits section.
  const PremiumBenefitsSection({super.key});

  static const List<({IconData icon, String title, String subtitle})> _items = [
    (
      icon: AppIcons.infinity,
      title: 'Unlimited Image Processing',
      subtitle: 'No feature restrictions.',
    ),
    (
      icon: AppIcons.minimize,
      title: 'Advanced Compression',
      subtitle: 'Quality & size controls.',
    ),
    (
      icon: AppIcons.layers,
      title: 'Bulk Processing',
      subtitle: 'Batch-edit efficiently.',
    ),
    (
      icon: AppIcons.slidersHorizontal,
      title: 'Advanced Editing Tools',
      subtitle: 'Full pro adjustments.',
    ),
    (
      icon: AppIcons.eraser,
      title: 'Background Tools',
      subtitle: 'Remove & refine edges.',
    ),
    (
      icon: AppIcons.sparkles,
      title: 'Premium Filters & Effects',
      subtitle: 'Unlock every preset.',
    ),
    (
      icon: AppIcons.ban,
      title: 'No Advertisements',
      subtitle: 'Uninterrupted workflow.',
    ),
    (
      icon: AppIcons.shareAlt,
      title: 'Advanced Export Controls',
      subtitle: 'Custom presets & EXIF.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AppStrings.everythingYouNeed,
          style: AppTypography.labelMd.copyWith(color: tokens.onBackground),
        ),
        const SizedBox(height: AppSpacing.gutterSm),
        Container(
          padding: const EdgeInsets.all(AppSpacing.gutterMd),
          decoration: BoxDecoration(
            color: isDark ? tokens.surface : tokens.surfaceSecondary,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: tokens.outline),
          ),
          child: Column(
            children: [
              for (var row = 0; row < _items.length; row += 2) ...[
                if (row > 0) const SizedBox(height: AppSpacing.gutterSm),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: PremiumBenefitTile(
                        icon: _items[row].icon,
                        title: _items[row].title,
                        subtitle: _items[row].subtitle,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.gutterSm),
                    Expanded(
                      child: PremiumBenefitTile(
                        icon: _items[row + 1].icon,
                        title: _items[row + 1].title,
                        subtitle: _items[row + 1].subtitle,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
