import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_sizes.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/services/haptics_service.dart';
import '../../../../core/utils/coming_soon.dart';
import '../../../../core/ui/material_export.dart';
import '../../application/editor_controller.dart';
import '../../domain/editor_sub_tool.dart';

/// Panel with one slider, its value and a reset button.
class AdjustmentSliderPanel extends ConsumerWidget {
  /// Creates the panel for [fileName] and [subTool].
  const AdjustmentSliderPanel({
    super.key,
    required this.fileName,
    required this.subTool,
  });

  /// File name of the session, or null for the default image.
  final String? fileName;

  /// Sub-tool that owns the slider.
  final SubTool subTool;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final provider = editorControllerProvider(fileName);
    final isPercent = subTool.id == 'resize.percentage';
    final value = ref.watch(
      provider.select(
        (state) =>
            isPercent ? state.percentage : state.edits.valueOf(subTool.id),
      ),
    );
    final notifier = ref.read(provider.notifier);
    final rounded = value.round();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              subTool.label,
              style: AppTypography.labelSm.copyWith(color: tokens.onSurface),
            ),
            Row(
              children: [
                Text(
                  isPercent ? '$rounded${AppStrings.percent}' : '$rounded',
                  style: AppTypography.tabularSm.copyWith(color: tokens.accent),
                ),
                _ResetButton(onPressed: notifier.resetActiveSubTool),
              ],
            ),
          ],
        ),
        SliderTheme(
          data: SliderThemeData(
            trackHeight: 6,
            activeTrackColor: tokens.accent,
            inactiveTrackColor: tokens.surfaceSelected,
            thumbColor: tokens.accent,
            overlayColor: tokens.accent.withValues(alpha: 0.12),
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 9),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
            trackShape: const RoundedRectSliderTrackShape(),
          ),
          child: Slider(
            value: value.clamp(subTool.min, subTool.max),
            min: subTool.min,
            max: subTool.max,
            onChangeStart: (_) {
              final hint = notifier.beginSliderChange();
              if (hint != null) {
                showComingSoon(context, hint);
              }
            },
            onChanged: (next) => notifier.updateSlider(subTool.id, next),
            onChangeEnd: (_) {
              if (isPercent) {
                notifier.commitResizePercent();
              } else {
                notifier.commitSliderChange();
              }
              ref.read(hapticsServiceProvider).light();
            },
          ),
        ),
      ],
    );
  }
}

class _ResetButton extends StatelessWidget {
  const _ResetButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Semantics(
      button: true,
      label: AppStrings.resetAdjustment,
      child: Tooltip(
        message: AppStrings.resetAdjustment,
        child: InkResponse(
          onTap: onPressed,
          radius: 20,
          child: SizedBox(
            width: AppSizes.control48,
            height: AppSizes.control32,
            child: Icon(
              AppIcons.reset,
              size: AppSizes.icon14,
              color: tokens.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
