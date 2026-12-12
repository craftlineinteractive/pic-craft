import '../../app/theme/app_color_tokens.dart';
import '../../app/theme/app_radius.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import '../constants/app_icons.dart';
import '../ui/material_export.dart';

/// One row of a settings group: icon, title, optional subtitle, optional value
/// and an optional chevron.
class AppSettingsRow extends StatelessWidget {
  /// Creates a settings row.
  const AppSettingsRow({
    super.key,
    required this.title,
    this.icon,
    this.subtitle,
    this.value,
    this.showChevron = false,
    this.useTabularValue = false,
    this.onTap,
  });

  /// Row title.
  final String title;

  /// Leading icon.
  final IconData? icon;

  /// Optional description under the title.
  final String? subtitle;

  /// Optional trailing value.
  final String? value;

  /// Draws a chevron after the value.
  final bool showChevron;

  /// Uses the tabular style for the value.
  final bool useTabularValue;

  /// Tap handler. Null makes the row static.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final valueStyle = useTabularValue
        ? AppTypography.tabularSm
        : AppTypography.labelSm;

    final content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.pageMargin,
          vertical: AppSpacing.gutterXs,
        ),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20, color: tokens.onSurface),
              const SizedBox(width: AppSpacing.gutterSm),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: AppTypography.bodyMd.copyWith(
                      color: tokens.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: AppTypography.labelSm.copyWith(
                        color: tokens.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            if (value != null)
              Text(
                value!,
                style: valueStyle.copyWith(color: tokens.textSecondary),
                maxLines: 1,
              ),
            if (showChevron) ...[
              const SizedBox(width: 6),
              Icon(
                AppIcons.chevronRight,
                size: 16,
                color: tokens.textSecondary,
              ),
            ],
          ],
        ),
      ),
    );

    if (onTap == null) {
      return content;
    }
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: content,
      ),
    );
  }
}

/// Row with a checkbox-style switch.
class AppSwitchRow extends StatelessWidget {
  /// Creates a switch row.
  const AppSwitchRow({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.icon,
    this.subtitle,
  });

  /// Row title.
  final String title;

  /// Current value.
  final bool value;

  /// Called with the new value.
  final ValueChanged<bool> onChanged;

  /// Leading icon.
  final IconData? icon;

  /// Optional description.
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Semantics(
      checked: value,
      label: title,
      child: InkWell(
        onTap: () => onChanged(!value),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageMargin,
              vertical: AppSpacing.gutterXs,
            ),
            child: Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 20, color: tokens.onSurface),
                  const SizedBox(width: AppSpacing.gutterSm),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: AppTypography.bodyMd.copyWith(
                          color: tokens.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: AppTypography.labelSm.copyWith(
                            color: tokens.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.gutterSm),
                ExcludeSemantics(
                  child: _CheckBoxVisual(
                    value: value,
                    onTap: () => onChanged(!value),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckBoxVisual extends StatelessWidget {
  const _CheckBoxVisual({required this.value, required this.onTap});

  final bool value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          color: value ? tokens.accent : tokens.surface,
          borderRadius: BorderRadius.circular(AppRadius.xs),
          border: Border.all(
            color: value ? tokens.accent : tokens.outlineStrong,
          ),
        ),
        child: value
            ? Icon(AppIcons.check, size: 14, color: tokens.onAccent)
            : null,
      ),
    );
  }
}
