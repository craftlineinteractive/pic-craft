import '../../app/theme/app_color_tokens.dart';
import '../../app/theme/app_radius.dart';
import '../ui/material_export.dart';
import 'app_image_fallback.dart';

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
            AppImageFallback(name: assetPath),
      ),
    );
  }
}
