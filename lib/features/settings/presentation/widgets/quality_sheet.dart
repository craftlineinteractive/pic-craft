import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/ui/material_export.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../domain/settings_values.dart';

/// Opens the default image quality picker. ADDITION: no mockup exists.
Future<void> showQualitySheet(
  BuildContext context, {
  required int value,
  required ValueChanged<int> onChanged,
  required Future<void> Function() onClosed,
}) {
  var current = value;
  return AppBottomSheet.show<void>(
    context,
    title: AppStrings.defaultImageQuality,
    child: StatefulBuilder(
      builder: (context, setState) {
        final tokens = context.tokens;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$current${AppStrings.percent}',
              style: AppTypography.headlineMd.copyWith(
                color: tokens.onSurface,
                fontFeatures: AppTypography.tabularMd.fontFeatures,
              ),
            ),
            SliderTheme(
              data: SliderThemeData(
                activeTrackColor: tokens.accent,
                inactiveTrackColor: tokens.surfaceSelected,
                thumbColor: tokens.accent,
                overlayColor: tokens.accent.withValues(alpha: 0.12),
                trackHeight: 4,
              ),
              child: Slider(
                value: current.toDouble(),
                min: SettingsValues.minQuality.toDouble(),
                max: SettingsValues.maxQuality.toDouble(),
                divisions:
                    (SettingsValues.maxQuality - SettingsValues.minQuality) ~/
                    SettingsValues.qualityStep,
                label: '$current',
                onChanged: (next) {
                  final rounded = next.round();
                  setState(() => current = rounded);
                  onChanged(rounded);
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${SettingsValues.minQuality}',
                  style: AppTypography.tabularSm.copyWith(
                    color: tokens.textSecondary,
                  ),
                ),
                Text(
                  '${SettingsValues.maxQuality}',
                  style: AppTypography.tabularSm.copyWith(
                    color: tokens.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    ),
  ).whenComplete(onClosed);
}
