import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/routes.dart';
import '../../../../app/theme/app_color_tokens.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/services/haptics_service.dart';
import '../../../../core/ui/material_export.dart';
import '../../../../core/widgets/app_confirm_dialog.dart';
import '../../../export/application/export_flow_controller.dart';
import '../../../export/domain/export_draft.dart';
import '../../application/editor_controller.dart';
import '../widgets/editor_canvas.dart';
import '../widgets/editor_dock.dart';
import '../widgets/editor_top_bar.dart';

/// Universal editor: canvas, tools, panels and undo.
class EditorScreen extends ConsumerStatefulWidget {
  /// Creates the editor, optionally for [fileName].
  const EditorScreen({super.key, this.fileName});

  /// File name passed by the caller, or null for the default image.
  final String? fileName;

  @override
  ConsumerState<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends ConsumerState<EditorScreen> {
  bool _forcePop = false;

  void _leave() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  Future<void> _handleBack() async {
    final state = ref.read(editorControllerProvider(widget.fileName));
    if (!state.hasChanges) {
      _leave();
      return;
    }
    final discard = await AppConfirmDialog.show(
      context,
      title: AppStrings.discardChangesQuestion,
      message: AppStrings.discardChangesBody,
      confirmLabel: AppStrings.discard,
    );
    if (discard != true || !mounted) {
      return;
    }
    setState(() => _forcePop = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _leave();
      }
    });
  }

  void _openExport() {
    final state = ref.read(editorControllerProvider(widget.fileName));
    ref
        .read(exportFlowControllerProvider.notifier)
        .begin(
          ExportDraft(
            session: state.session,
            edits: state.edits,
            hasChanges: state.hasChanges,
          ),
        );
    context.pushNamed(AppRoutes.exportImageName);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final provider = editorControllerProvider(widget.fileName);
    final hasChanges = ref.watch(provider.select((state) => state.hasChanges));
    final canUndo = ref.watch(provider.select((state) => state.canUndo));
    final canRedo = ref.watch(provider.select((state) => state.canRedo));
    final notifier = ref.read(provider.notifier);

    return PopScope(
      canPop: !hasChanges || _forcePop,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _handleBack();
        }
      },
      child: Scaffold(
        backgroundColor: tokens.background,
        body: Column(
          children: [
            EditorTopBar(
              canUndo: canUndo,
              canRedo: canRedo,
              onBack: _handleBack,
              onUndo: () {
                ref.read(hapticsServiceProvider).light();
                notifier.undo();
              },
              onRedo: () {
                ref.read(hapticsServiceProvider).light();
                notifier.redo();
              },
              onExport: _openExport,
            ),
            Expanded(child: EditorCanvas(fileName: widget.fileName)),
            EditorDock(fileName: widget.fileName),
          ],
        ),
      ),
    );
  }
}
