import '../../app/theme/app_color_tokens.dart';
import '../../app/theme/app_radius.dart';
import '../ui/material_export.dart';

/// Square image thumbnail with a border and a deterministic gradient fallback
/// when the asset is missing.
class AppThumbnail extends StatelessWidget {
  /// Creates a thumbnail.
  const AppThumbnail({
    super.key,
    required this.assetPath,
    this.radius = AppRadius.md,
    this.size,
  });

  /// Asset path of the image.
  final String assetPath;

  /// Corner radius.
  final double radius;

  /// Fixed side length. Null fills the parent.
  final double? size;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tokens.surfaceSecondary,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: tokens.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        assetPath,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            _GradientFallback(name: assetPath),
      ),
    );
  }
}

class _GradientFallback extends StatelessWidget {
  const _GradientFallback({required this.name});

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
