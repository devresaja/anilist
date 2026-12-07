import 'package:anilist/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Network image with a calm placeholder and a graceful failure state.
///
/// Catalogue art comes from the MAL CDN, which occasionally rate-limits or
/// returns a 404 for older entries, so failures must never break a layout.
class NetImage extends StatelessWidget {
  const NetImage(
    this.url, {
    super.key,
    this.fit = BoxFit.cover,
    this.radius = 0,
    this.width,
    this.height,
  });

  final String url;
  final BoxFit fit;
  final double radius;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final child = url.isEmpty
        ? const _ImageFallback()
        : Image.network(
            url,
            width: width,
            height: height,
            fit: fit,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => const _ImageFallback(),
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return const _ImagePlaceholder();
            },
          );

    if (radius <= 0) return child;
    return ClipRRect(borderRadius: BorderRadius.circular(radius), child: child);
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AppColors.surfaceAlt,
      child: Center(
        child: SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(
            strokeWidth: 1.6,
            color: AppColors.dim,
          ),
        ),
      ),
    );
  }
}

class _ImageFallback extends StatelessWidget {
  const _ImageFallback();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AppColors.surfaceAlt,
      child: Center(
        child: Icon(Icons.image_not_supported_outlined,
            color: AppColors.dim, size: 20),
      ),
    );
  }
}
