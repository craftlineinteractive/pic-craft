import '../../../../app/theme/app_color_tokens.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/ui/material_export.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../../../core/widgets/app_top_bar.dart';

/// Temporary editor target so navigation has somewhere to land. Replaced by
/// the editor prompt.
class EditorPlaceholderScreen extends StatelessWidget {
  /// Creates the placeholder.
  const EditorPlaceholderScreen({super.key, this.fileName});

  /// Optional file name passed by the caller.
  final String? fileName;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Scaffold(
      backgroundColor: tokens.background,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: AppTopBar(
          title: AppStrings.editorTitle,
          horizontalPadding: 8,
          leading: AppIconButton(
            icon: AppIcons.arrowLeft,
            semanticLabel: AppStrings.back,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppStrings.editorPlaceholder,
                style: AppTypography.titleMd.copyWith(color: tokens.onSurface),
                textAlign: TextAlign.center,
              ),
              if (fileName != null) ...[
                const SizedBox(height: 8),
                Text(
                  fileName!,
                  style: AppTypography.tabularSm.copyWith(
                    color: tokens.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
