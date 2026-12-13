import 'dart:ui' show ImageFilter;

import '../../../../app/theme/app_radius.dart';
import '../../../../core/ui/material_export.dart';
import '../../../../core/widgets/app_image_fallback.dart';
import '../../application/editor_preview_filters.dart';
import '../../domain/editor_edits.dart';
import '../../domain/editor_session.dart';

/// The edited photo with the live preview layers.
///
/// The clip follows the visible photo edges, so the rounded corners sit on the
/// image and not on a surrounding box. There is no zoom here; the canvas wraps
/// this widget in its own [InteractiveViewer].
class EditedImageView extends StatelessWidget {
  /// Creates the view.
  const EditedImageView({
    super.key,
    required this.session,
    required this.edits,
    this.fit = BoxFit.contain,
    this.radius = AppRadius.base,
  });

  /// Source image.
  final EditorSession session;

  /// Edits to show.
  final EditorEdits edits;

  /// How the photo fits its box.
  final BoxFit fit;

  /// Corner radius of the photo.
  final double radius;

  @override
  Widget build(BuildContext context) {
    Widget image = Image.asset(
      session.assetPath,
      fit: fit,
      errorBuilder: (context, error, stackTrace) =>
          AppImageFallback(name: session.fileName),
    );

    final matrix = EditorPreviewFilters.colorMatrix(
      brightness: edits.valueOf('adjust.brightness'),
      contrast: edits.valueOf('adjust.contrast'),
      saturation: edits.valueOf('adjust.saturation'),
    );
    if (matrix != null) {
      image = ColorFiltered(
        colorFilter: ColorFilter.matrix(matrix),
        child: image,
      );
    }

    final sigma = EditorPreviewFilters.blurSigma(edits.valueOf('blur.normal'));
    if (sigma > 0) {
      image = ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
        child: image,
      );
    }

    if (edits.quarterTurns != 0) {
      image = RotatedBox(quarterTurns: edits.quarterTurns, child: image);
    }

    if (edits.flipHorizontal) {
      image = Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()..scaleByDouble(-1.0, 1.0, 1.0, 1.0),
        child: image,
      );
    }

    final isOdd = edits.quarterTurns.isOdd;
    final ratio = isOdd
        ? session.originalHeight / session.originalWidth
        : session.originalWidth / session.originalHeight;

    return Center(
      child: AspectRatio(
        aspectRatio: ratio,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: image,
        ),
      ),
    );
  }
}
