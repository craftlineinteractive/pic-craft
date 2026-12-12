import '../../app/theme/app_color_tokens.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import '../ui/material_export.dart';

/// Small grey heading used above settings groups and history groups.
class AppSectionHeader extends StatelessWidget {
  /// Creates a section header.
  const AppSectionHeader({
    super.key,
    required this.label,
    this.horizontalPadding = AppSpacing.pageMargin,
  });

  /// Header label.
  final String label;

  /// Left and right padding.
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        AppSpacing.gutterMd,
        horizontalPadding,
        AppSpacing.gutterXs,
      ),
      child: Text(
        label,
        style: AppTypography.labelSm.copyWith(color: tokens.textSecondary),
      ),
    );
  }
}
