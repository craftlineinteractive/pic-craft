import '../../../core/ui/material_export.dart';
import '../../../app/theme/app_color_tokens.dart';

/// Deterministic gradient shown when an image asset cannot be decoded.
class AppImageFallback extends StatelessWidget {
  /// Creates the fallback for [name].
  const AppImageFallback({super.key, required this.name});

  /// File name used to pick the gradient.
  final String name;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final palette = [
      tokens.surfaceSelected,
      tokens.outlineStrong,
      tokens.textSecondary,
      tokens.accent,
      tokens.primaryContainer,
    ];
    final hash = name.hashCode.abs();
    final start = palette[hash % palette.length];
    final end = palette[(hash ~/ 7) % palette.length];
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [start, end],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const SizedBox.expand(),
    );
  }
}
