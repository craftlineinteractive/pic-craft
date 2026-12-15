import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/theme/app_color_tokens.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/services/haptics_service.dart';
import '../../../../core/ui/material_export.dart';
import '../../../../core/utils/file_size_label.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../settings/application/settings_controller.dart';
import '../../application/export_flow_controller.dart';
import '../../domain/export_file_name.dart';
import '../../domain/export_format.dart';
import '../../domain/export_size_estimator.dart';
import '../widgets/export_file_name_field.dart';
import '../widgets/export_format_tabs.dart';
import '../widgets/export_preview_section.dart';

/// Export Image screen: preview, format tabs, file name and the export action.
class ExportImageScreen extends ConsumerStatefulWidget {
  /// Creates the screen.
  const ExportImageScreen({super.key});

  @override
  ConsumerState<ExportImageScreen> createState() => _ExportImageScreenState();
}

class _ExportImageScreenState extends ConsumerState<ExportImageScreen> {
  final TextEditingController _controller = TextEditingController();
  String _name = '';

  @override
  void initState() {
    super.initState();
    _name = ref.read(exportFlowControllerProvider).fileName;
    _controller.text = _name;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _setFormat(ExportFormat format) {
    ref.read(hapticsServiceProvider).selection();
    ref.read(exportFlowControllerProvider.notifier).setFormat(format);
  }

  void _setName(String value) {
    setState(() => _name = value);
  }

  void _export() {
    final notifier = ref.read(exportFlowControllerProvider.notifier);
    notifier.setFileName(_name.trim());
    if (notifier.startJob() == null) {
      return;
    }
    ref.read(hapticsServiceProvider).medium();
    context.pushNamed(AppRoutes.exportProcessingName);
  }

  @override
  Widget build(BuildContext context) {
    final flow = ref.watch(exportFlowControllerProvider);
    final quality = ref.watch(settingsControllerProvider).quality;
    final draft = flow.draft;
    if (draft == null) {
      return const Scaffold(body: SizedBox.shrink());
    }
    final edits = draft.edits;
    final bytes = ExportSizeEstimator.estimateBytes(
      width: edits.width,
      height: edits.height,
      format: flow.format,
      quality: quality,
    );
    final infoLabel =
        '${flow.format.label} · ${edits.width} × ${edits.height} px'
        ' · ${FileSizeLabel.formatDecimal(bytes)}';
    final isValid = ExportFileName.isValid(_name);
    final tokens = context.tokens;

    return Scaffold(
      backgroundColor: tokens.background,
      body: Column(
        children: [
          AppTopBar(
            title: AppStrings.exportImageTitle,
            horizontalPadding: AppSpacing.gutterSm,
            leading: AppIconButton(
              icon: AppIcons.arrowLeft,
              semanticLabel: AppStrings.exportBackToEditor,
              onPressed: () => context.pop(),
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          children: [
                            ExportPreviewSection(
                              session: draft.session,
                              edits: edits,
                              infoLabel: infoLabel,
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                AppSpacing.gutterMd,
                                AppSpacing.gutterLg,
                                AppSpacing.gutterMd,
                                0,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppStrings.exportFileFormat,
                                    style: AppTypography.labelMd.copyWith(
                                      color: tokens.onBackground,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.gutterXs),
                                  ExportFormatTabs(
                                    selected: flow.format,
                                    onSelected: _setFormat,
                                  ),
                                  const SizedBox(height: AppSpacing.gutterLg),
                                  Text(
                                    AppStrings.exportFileName,
                                    style: AppTypography.labelMd.copyWith(
                                      color: tokens.onBackground,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.gutterXs),
                                  ExportFileNameField(
                                    controller: _controller,
                                    extension: flow.format.extension,
                                    onChanged: _setName,
                                    errorText: isValid
                                        ? null
                                        : ExportFileName.errorMessage,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.gutterMd,
                            AppSpacing.gutterLg,
                            AppSpacing.gutterMd,
                            AppSpacing.gutterXl,
                          ),
                          child: AppButton(
                            label: AppStrings.exportImageTitle,
                            icon: AppIcons.download,
                            onPressed: isValid ? _export : null,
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
    );
  }
}
