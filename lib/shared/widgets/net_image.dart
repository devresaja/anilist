import 'package:anilist/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Network image with a calm placeholder, an optional fallback URL and a
/// graceful failure state.
///
/// Catalogue art comes from the MAL CDN and YouTube thumbnails; both can 404
/// (for example `maxresdefault.jpg` only exists for HD trailers), so a card
/// must never render a broken image.
class NetImage extends StatelessWidget {
  const NetImage(
    this.url, {
    super.key,
    this.fit = BoxFit.cover,
    this.radius = 0,
    this.width,
    this.height,
    this.fallbackUrl,
  });

  final String url;
  final String? fallbackUrl;
  final BoxFit fit;
  final double radius;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final child = _buildImage(url, isFallback: false);
    if (radius <= 0) return child;
    return ClipRRect(borderRadius: BorderRadius.circular(radius), child: child);
  }

  Widget _buildImage(String source, {required bool isFallback}) {
    if (source.isEmpty) return const _ImageFallback();

    return Image.network(
      source,
      width: width,
      height: height,
      fit: fit,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) {
        final next = isFallback ? null : fallbackUrl;
        if (next != null && next.isNotEmpty) {
          return _buildImage(next, isFallback: true);
        }
        return const _ImageFallback();
      },
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return const _ImagePlaceholder();
      },
    );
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
        child: Icon(
          Icons.image_not_supported_outlined,
          color: AppColors.dim,
          size: 20,
        ),
      ),
    );
  }
}
