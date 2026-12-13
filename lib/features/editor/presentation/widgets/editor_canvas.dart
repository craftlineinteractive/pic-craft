import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/ui/material_export.dart';
import '../../application/editor_controller.dart';
import 'canvas_info_chip.dart';
import 'edited_image_view.dart';

/// Zoomable canvas with the live preview and the size chip.
class EditorCanvas extends ConsumerStatefulWidget {
  /// Creates the canvas for [fileName].
  const EditorCanvas({super.key, required this.fileName});

  /// File name of the session, or null for the default image.
  final String? fileName;

  @override
  ConsumerState<EditorCanvas> createState() => _EditorCanvasState();
}

class _EditorCanvasState extends ConsumerState<EditorCanvas> {
  final TransformationController _zoom = TransformationController();

  @override
  void dispose() {
    _zoom.dispose();
    super.dispose();
  }

  void _resetView() {
    _zoom.value = Matrix4.identity();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final provider = editorControllerProvider(widget.fileName);
    final session = ref.watch(provider.select((state) => state.session));
    final edits = ref.watch(provider.select((state) => state.edits));

    ref.listen(provider.select((state) => state.viewResetTick), (_, _) {
      _resetView();
    });

    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      color: isDark ? tokens.surface : tokens.surfaceSecondary,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.gutterMd,
        vertical: AppSpacing.gutterSm,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) => Stack(
          children: [
            Positioned.fill(
              child: Semantics(
                label: AppStrings.editorCanvasLabel(session.fileName),
                image: true,
                child: InteractiveViewer(
                  transformationController: _zoom,
                  minScale: 1,
                  maxScale: 5,
                  clipBehavior: Clip.hardEdge,
                  child: SizedBox.expand(
                    child: Center(
                      child: EditedImageView(session: session, edits: edits),
                    ),
                  ),
                ),
              ),
            ),
            // The chip would cover the whole photo when the keyboard pushes the
            // canvas down to a sliver.
            if (constraints.maxHeight >= 140)
              Positioned(
                left: 12,
                right: 12,
                bottom: 8,
                child: CanvasInfoChip(
                  width: edits.width,
                  height: edits.height,
                  formatLabel: session.formatLabel,
                  onFit: () => ref
                      .read(editorControllerProvider(widget.fileName).notifier)
                      .fit(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
