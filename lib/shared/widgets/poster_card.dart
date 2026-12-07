import 'package:anilist/core/theme/app_theme.dart';
import 'package:anilist/data/models/anime.dart';
import 'package:anilist/shared/widgets/net_image.dart';
import 'package:anilist/shared/widgets/score_pill.dart';
import 'package:material_ui/material_ui.dart';

/// The core catalogue tile: 2:3 art, optional rank, score pill, title block.
class PosterCard extends StatelessWidget {
  const PosterCard(
    this.anime, {
    super.key,
    this.width = 112,
    this.rank,
    this.showScore = true,
    this.showMeta = true,
    this.onTap,
  });

  final Anime anime;
  final double width;
  final int? rank;
  final bool showScore;
  final bool showMeta;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final height = width * 1.42;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: width,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: height,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  NetImage(anime.cover, radius: AppRadius.card),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: height * 0.5,
                    child: ClipRRect(
                      borderRadius:
                          BorderRadius.circular(AppRadius.card),
                      child: const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0x00090A0B), Color(0xE6090A0B)],
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (rank != null)
                    Positioned(
                      left: 9,
                      bottom: 4,
                      child: Text(
                        '$rank',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          height: 1,
                          shadows: [
                            Shadow(blurRadius: 8, color: Colors.black54),
                          ],
                        ),
                      ),
                    ),
                  if (showScore)
                    Positioned(
                      left: 6,
                      top: 6,
                      child: ScorePill(anime.score, compact: true),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 7),
            Text(
              anime.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
                height: 1.25,
              ),
            ),
            if (showMeta) ...[
              const SizedBox(height: 2),
              Text(
                '${anime.type ?? 'TV'} · ${anime.year ?? '—'} · ${anime.episodeLabel}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  color: AppColors.muted,
                  height: 1.2,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
