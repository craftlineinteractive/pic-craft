import '../../app/theme/app_color_tokens.dart';
import '../../app/theme/app_sizes.dart';
import '../ui/material_export.dart';

/// The PicCraft logo glyph, drawn from the 24-unit vector of the mockup.
class AppLogoMark extends StatelessWidget {
  /// Creates the logo mark.
  const AppLogoMark({super.key, this.size = AppSizes.icon16, this.color});

  /// Side length in logical pixels.
  final double size;

  /// Stroke color. Defaults to the theme text color.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _LogoPainter(color ?? context.tokens.onBackground),
      ),
    );
  }
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    canvas.save();
    canvas.scale(scale);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(3, 3, 18, 18),
        const Radius.circular(3),
      ),
      paint,
    );
    canvas.drawCircle(const Offset(9, 9), 1.5, paint);
    final path = Path()
      ..moveTo(21, 15)
      ..lineTo(16.5, 10.5)
      ..lineTo(7, 20);
    canvas.drawPath(path, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LogoPainter oldDelegate) => oldDelegate.color != color;
}
