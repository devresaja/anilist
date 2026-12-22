import 'package:anilist/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// The AniList mark from `assets/svgs/ic_logo.svg` without the wordmark.
///
/// Drawn as a path instead of an SVG asset so the mark stays crisp at every
/// size and the app keeps its zero-extra-dependency footprint. Both halves of
/// the "A" share one path, and [color] tints the whole mark.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 28, this.color = AppColors.primary});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _BrandLogoPainter(color),
        isComplex: false,
        willChange: false,
      ),
    );
  }
}

class _BrandLogoPainter extends CustomPainter {
  const _BrandLogoPainter(this.color);

  final Color color;

  /// Built once; the geometry never changes, only the paint colour does.
  static final Path _path = _buildMark();

  static Path _buildMark() {
    return Path()
      ..moveTo(322.574219, 269.085938)
      ..lineTo(244.839844, 112.738281)
      ..cubicTo(221.953125, 133.210938, 201.8125, 169.125, 202.9375, 198.554688)
      ..lineTo(226.457031, 244.933594)
      ..cubicTo(
        227.300781,
        246.601562,
        228.742188,
        247.882812,
        230.492188,
        248.535156,
      )
      ..lineTo(313.335938, 279.351562)
      ..cubicTo(
        319.644531,
        281.699219,
        325.570312,
        275.113281,
        322.574219,
        269.085938,
      )
      ..close()
      ..moveTo(183.078125, 183.644531)
      ..cubicTo(182.878906, 183.9375, 182.695312, 184.25, 182.53125, 184.585938)
      ..lineTo(153.019531, 244.394531)
      ..cubicTo(
        152.179688,
        246.09375,
        150.726562,
        247.410156,
        148.949219,
        248.070312,
      )
      ..lineTo(64.578125, 279.457031)
      ..cubicTo(
        58.304688,
        281.792969,
        52.390625,
        275.285156,
        55.304688,
        269.261719,
      )
      ..lineTo(180.539062, 10.3125)
      ..cubicTo(
        183.226562,
        4.753906,
        191.128906,
        4.710938,
        193.878906,
        10.238281,
      )
      ..lineTo(242.183594, 107.398438)
      ..cubicTo(
        215.695312,
        126.332031,
        194.957031,
        152.789062,
        183.078125,
        183.644531,
      )
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = _path.getBounds();
    if (bounds.isEmpty) return;

    final scale = (size.width / bounds.width) < (size.height / bounds.height)
        ? size.width / bounds.width
        : size.height / bounds.height;
    final dx = (size.width - bounds.width * scale) / 2 - bounds.left * scale;
    final dy = (size.height - bounds.height * scale) / 2 - bounds.top * scale;

    canvas.save();
    canvas.translate(dx, dy);
    canvas.scale(scale);
    canvas.drawPath(
      _path,
      Paint()
        ..color = color
        ..isAntiAlias = true,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BrandLogoPainter oldDelegate) =>
      oldDelegate.color != color;
}
