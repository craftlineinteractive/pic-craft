import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_motion.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/ui/material_export.dart';
import '../../domain/export_format.dart';
import '../../../../app/theme/app_sizes.dart';

/// Title, stage text, percentage and the progress bar.
class ProcessingProgressBlock extends StatelessWidget {
  /// Creates the block.
  const ProcessingProgressBlock({
    super.key,
    required this.fraction,
    required this.stage,
    required this.format,
  });

  /// Progress between 0 and 1.
  final double fraction;

  /// Stage text for the current fraction.
  final String stage;

  /// Output format.
  final ExportFormat format;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final percent = (fraction.clamp(0, 1) * 100).round();
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: AppSizes.contentMax),
      child: Column(
        children: [
          Text(
            AppStrings.processingTitle,
            textAlign: TextAlign.center,
            style: AppTypography.titleLg.copyWith(color: tokens.onBackground),
          ),
          const SizedBox(height: AppSpacing.gutterSm),
          Text(
            AppStrings.processingSubtitle,
            textAlign: TextAlign.center,
            style: AppTypography.bodyMd.copyWith(color: tokens.textSecondary),
          ),
          const SizedBox(height: AppSpacing.gutterMd),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  stage,
                  style: AppTypography.labelSm.copyWith(
                    color: tokens.textSecondary,
                  ),
                ),
              ),
              Text(
                '$percent%',
                style: AppTypography.headlineMd.copyWith(
                  color: tokens.onBackground,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.gutterSm),
          Semantics(
            label: AppStrings.progressLabel,
            value: '$percent%',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.full),
              child: SizedBox(
                height: AppSizes.progressTrack,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ColoredBox(color: tokens.surfaceSelected),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TweenAnimationBuilder<double>(
                        tween: Tween<double>(
                          begin: 0,
                          end: fraction.clamp(0, 1),
                        ),
                        duration: AppMotion.toolbarSwitch,
                        curve: AppMotion.toolbarSwitchCurve,
                        builder: (context, value, _) => FractionallySizedBox(
                          widthFactor: value,
                          heightFactor: 1,
                          child: ColoredBox(color: tokens.primary),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.gutterMd),
          Text(
            '${AppStrings.processingExporting} · ${format.label}',
            textAlign: TextAlign.center,
            style: AppTypography.labelSm.copyWith(color: tokens.textSecondary),
          ),
        ],
      ),
    );
  }
}
