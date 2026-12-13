import '../../../../app/theme/app_color_tokens.dart';
import '../../../../core/ui/material_export.dart';
import 'contextual_panel.dart';
import 'primary_toolbar.dart';
import 'secondary_toolbar.dart';

/// Bottom dock: contextual panel, sub-tool pills and the tool toolbar.
class EditorDock extends StatelessWidget {
  /// Creates the dock for [fileName].
  const EditorDock({super.key, required this.fileName});

  /// File name of the session, or null for the default image.
  final String? fileName;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      decoration: BoxDecoration(
        color: tokens.background,
        border: Border(top: BorderSide(color: tokens.outline)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ContextualPanel(fileName: fileName),
            SecondaryToolbar(fileName: fileName),
            PrimaryToolbar(fileName: fileName),
          ],
        ),
      ),
    );
  }
}
