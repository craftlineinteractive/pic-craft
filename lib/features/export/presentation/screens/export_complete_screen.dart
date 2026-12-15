import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/routes.dart';
import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/haptics_service.dart';
import '../../../../core/ui/material_export.dart';
import '../../../../core/utils/coming_soon.dart';
import '../../../editor/presentation/widgets/edited_image_view.dart';
import '../../../history/application/history_controller.dart';
import '../../application/export_flow_controller.dart';
import '../../domain/export_history_mapper.dart';
import '../widgets/export_complete_actions.dart';
import '../widgets/export_result_info.dart';
import '../widgets/export_success_header.dart';
import '../../../../app/theme/app_sizes.dart';

/// Export Complete screen: success message, result and the three actions.
class ExportCompleteScreen extends ConsumerStatefulWidget {
  /// Creates the screen.
  const ExportCompleteScreen({super.key});

  @override
  ConsumerState<ExportCompleteScreen> createState() =>
      _ExportCompleteScreenState();
}

class _ExportCompleteScreenState extends ConsumerState<ExportCompleteScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _recordHistory());
  }

  void _recordHistory() {
    if (!mounted) {
      return;
    }
    final job = ref.read(exportFlowControllerProvider).job;
    if (job == null) {
      return;
    }
    final isFirst = ref
        .read(exportFlowControllerProvider.notifier)
        .markCompleted(job.id);
    if (!isFirst) {
      return;
    }
    ref.read(hapticsServiceProvider).medium();
    ref
        .read(historyControllerProvider.notifier)
        .addEntry(ExportHistoryMapper.toEntry(job));
  }

  void _share() => showComingSoon(context, 'Share');

  void _editAgain() {
    final router = GoRouter.of(context);
    final matches = router.routerDelegate.currentConfiguration.matches;
    final editorIndex = matches.lastIndexWhere(
      (match) => match.matchedLocation == AppRoutes.editor,
    );
    if (editorIndex == -1) {
      final name = ref
          .read(exportFlowControllerProvider)
          .job
          ?.draft
          .session
          .fileName;
      router.goNamed(AppRoutes.editorName, extra: name);
      return;
    }
    final pops = matches.length - 1 - editorIndex;
    for (var i = 0; i < pops; i++) {
      router.pop();
    }
  }

  void _done() {
    ref.read(exportFlowControllerProvider.notifier).reset();
    context.goNamed(AppRoutes.homeName);
  }

  @override
  Widget build(BuildContext context) {
    final flow = ref.watch(exportFlowControllerProvider);
    final job = flow.job;
    final draft = flow.draft;
    final tokens = context.tokens;
    if (job == null || draft == null) {
      return const Scaffold(body: SizedBox.shrink());
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _done();
        }
      },
      child: Scaffold(
        backgroundColor: tokens.background,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.gutterMd,
              AppSpacing.gutterXl,
              AppSpacing.gutterMd,
              AppSpacing.gutterLg,
            ),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        const ExportSuccessHeader(),
                        const SizedBox(height: AppSpacing.gutterLg),
                        SizedBox(
                          height: AppSizes.previewLg,
                          width: double.infinity,
                          child: EditedImageView(
                            session: draft.session,
                            edits: draft.edits,
                            radius: AppRadius.md,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.gutterMd),
                        ExportResultInfo(
                          fileName: job.fullFileName,
                          infoLabel: job.infoLabel,
                          savePath: AppConstants.saveFolder,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.gutterMd),
                ExportCompleteActions(
                  onShare: _share,
                  onEditAgain: _editAgain,
                  onDone: _done,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
