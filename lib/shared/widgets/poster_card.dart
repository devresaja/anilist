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
                      borderRadius: BorderRadius.circular(AppRadius.card),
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
                      left: 6,
                      bottom: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xD90B0C0D),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: rank! <= 3
                                ? const Color(0x66FFC857)
                                : const Color(0x1FFFFFFF),
                          ),
                        ),
                        child: Text(
                          '#$rank',
                          style: TextStyle(
                            fontSize: 10,
                            height: 1.1,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.2,
                            color: rank! <= 3 ? AppColors.gold : AppColors.ink,
                          ),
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
            if (showMeta && _metaLine.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                _metaLine,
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

  /// Only the fields the catalogue actually returned. Recommendation entries
  /// carry just a title and artwork, so those cards stay title-only instead of
  /// inventing "TV · — · Ongoing".
  String get _metaLine {
    final parts = <String>[
      if ((anime.type ?? '').trim().isNotEmpty) anime.type!.trim(),
      if (anime.year != null) '${anime.year}',
      if (anime.episodes != null) '${anime.episodes} ep',
    ];
    return parts.join(' · ');
  }
}
