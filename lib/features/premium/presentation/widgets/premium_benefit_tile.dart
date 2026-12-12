import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/ui/material_export.dart';

/// One icon, title and subtitle cell of the benefits grid.
class PremiumBenefitTile extends StatelessWidget {
  /// Creates a benefit tile.
  const PremiumBenefitTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  /// Leading icon.
  final IconData icon;

  /// Benefit name.
  final String title;

  /// Benefit detail.
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 16, color: tokens.onSurface),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.labelSm.copyWith(color: tokens.onSurface),
              ),
              Text(
                subtitle,
                style: AppTypography.labelSm.copyWith(
                  color: tokens.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
