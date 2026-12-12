import '../../app/theme/app_color_tokens.dart';
import '../ui/material_export.dart';

/// Bordered group of settings rows with dividers between them.
class AppSettingsGroup extends StatelessWidget {
  /// Creates a settings group.
  const AppSettingsGroup({super.key, required this.children});

  /// Rows in the group.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: tokens.outline),
          bottom: BorderSide(color: tokens.outline),
        ),
      ),
      child: Column(
        children: [
          for (var index = 0; index < children.length; index++) ...[
            if (index > 0) Divider(height: 1, color: tokens.outline),
            children[index],
          ],
        ],
      ),
    );
  }
}
