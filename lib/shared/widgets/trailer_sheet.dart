import 'package:anilist/core/theme/app_theme.dart';
import 'package:anilist/data/models/anime.dart';
import 'package:anilist/shared/utils/links.dart';
import 'package:anilist/shared/widgets/net_image.dart';
import 'package:material_ui/material_ui.dart';

/// The only playback this app offers is the official trailer, which opens on
/// YouTube. The sheet states that plainly so nothing looks like an episode
/// player.
class TrailerSheet extends StatelessWidget {
  const TrailerSheet({super.key, required this.anime});

  final Anime anime;

  static Future<void> show(BuildContext context, Anime anime) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => TrailerSheet(anime: anime),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trailerUrl = anime.trailer?.url;

    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.sheet),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.surfaceHigh,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 96,
                  height: 56,
                  child: NetImage(anime.backdrop, radius: 10),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        anime.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.25,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 3),
                      const Text(
                        'Trailer resmi · YouTube',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 48,
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: trailerUrl == null || trailerUrl.isEmpty
                    ? null
                    : () => openExternal(trailerUrl),
                icon: const Icon(Icons.ondemand_video_rounded, size: 18),
                label: const Text('Buka di YouTube'),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Anilist tidak memutar episode. Semua tautan dibuka di aplikasi resmi.',
              style: TextStyle(
                fontSize: 9.5,
                height: 1.4,
                fontWeight: FontWeight.w600,
                color: AppColors.dim,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
