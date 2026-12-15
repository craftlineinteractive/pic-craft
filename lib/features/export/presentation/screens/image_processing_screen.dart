import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/routes.dart';
import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_sizes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/services/haptics_service.dart';
import '../../../../core/services/keep_awake_service.dart';
import '../../../../core/ui/material_export.dart';
import '../../../editor/presentation/widgets/edited_image_view.dart';
import '../../../settings/application/settings_controller.dart';
import '../../application/export_flow_controller.dart';
import '../../application/processing_keep_awake.dart';
import '../../application/export_progress_controller.dart';
import '../widgets/processing_header.dart';
import '../widgets/processing_progress_block.dart';

/// Image Processing screen: simulated progress, then Export Complete.
class ImageProcessingScreen extends ConsumerStatefulWidget {
  /// Creates the screen.
  const ImageProcessingScreen({super.key});

  @override
  ConsumerState<ImageProcessingScreen> createState() =>
      _ImageProcessingScreenState();
}

class _ImageProcessingScreenState extends ConsumerState<ImageProcessingScreen> {
  bool _leaving = false;
  ProcessingKeepAwake? _keepAwake;

  @override
  void initState() {
    super.initState();
    final keepAwake = ProcessingKeepAwake(
      service: ref.read(keepAwakeServiceProvider),
      enabled: ref.read(settingsControllerProvider).keepScreenAwake,
    );
    _keepAwake = keepAwake;
    unawaited(keepAwake.start());
  }

  @override
  void dispose() {
    final keepAwake = _keepAwake;
    if (keepAwake != null) {
      unawaited(keepAwake.dispose());
    }
    super.dispose();
  }

  void _releaseKeepAwake() {
    final keepAwake = _keepAwake;
    if (keepAwake != null) {
      unawaited(keepAwake.release());
    }
  }

  void _goComplete() {
    if (_leaving || !mounted) {
      return;
    }
    _leaving = true;
    context.pushReplacementNamed(AppRoutes.exportCompleteName);
  }

  void _cancel() {
    if (_leaving) {
      return;
    }
    ref.read(hapticsServiceProvider).light();
    _releaseKeepAwake();
    ref.read(exportProgressControllerProvider.notifier).cancel();
    setState(() => _leaving = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      if (context.canPop()) {
        context.pop();
      } else {
        context.goNamed(AppRoutes.exportImageName);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final flow = ref.watch(exportFlowControllerProvider);
    final progress = ref.watch(exportProgressControllerProvider);
    ref.listen(exportProgressControllerProvider, (previous, next) {
      if (next.status == ExportProgressStatus.completed) {
        _releaseKeepAwake();
        _goComplete();
      }
    });

    final draft = flow.draft;
    if (draft == null) {
      return const Scaffold(body: SizedBox.shrink());
    }
    final tokens = context.tokens;
    final job = flow.job;
    final format = job?.format ?? flow.format;
    final edits = draft.edits;
    final fileName =
        job?.fullFileName ?? '${flow.fileName}.${format.extension}';

    return PopScope(
      canPop: _leaving,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _cancel();
        }
      },
      child: Scaffold(
        backgroundColor: tokens.background,
        body: Column(
          children: [
            const ProcessingHeader(),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.gutterLg,
                              AppSpacing.gutterLg,
                              AppSpacing.gutterLg,
                              AppSpacing.gutterLg,
                            ),
                            child: Column(
                              children: [
                                SizedBox(
                                  height: AppSizes.previewMd,
                                  width: double.infinity,
                                  child: EditedImageView(
                                    session: draft.session,
                                    edits: edits,
                                    radius: AppRadius.md,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.gutterMd),
                                Text(
                                  fileName,
                                  textAlign: TextAlign.center,
                                  style: AppTypography.labelMd.copyWith(
                                    color: tokens.onBackground,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.gutterXs),
                                Text(
                                  '${format.label} · ${edits.width} × '
                                  '${edits.height} px',
                                  textAlign: TextAlign.center,
                                  style: AppTypography.tabularSm.copyWith(
                                    color: tokens.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.gutterLg,
                            ),
                            child: ProcessingProgressBlock(
                              fraction: progress.fraction,
                              stage: progress.stage,
                              format: format,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.gutterLg,
                              AppSpacing.gutterMd,
                              AppSpacing.gutterLg,
                              AppSpacing.gutterXl,
                            ),
                            child: Align(
                              child: _CancelButton(onPressed: _cancel),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CancelButton extends StatelessWidget {
  const _CancelButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return SizedBox(
      height: AppSizes.control44,
      child: Material(
        color: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(color: tokens.outlineStrong),
        ),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.gutterLg,
            ),
            child: Center(
              child: Text(
                AppStrings.processingCancel,
                style: AppTypography.labelMd.copyWith(
                  color: tokens.textSecondary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
