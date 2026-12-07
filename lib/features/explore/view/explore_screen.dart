import 'package:anilist/core/router/app_router.dart';
import 'package:anilist/core/theme/app_theme.dart';
import 'package:anilist/data/models/anime.dart';
import 'package:anilist/data/repositories/anime_repository.dart';
import 'package:anilist/features/explore/viewmodel/explore_viewmodel.dart';
import 'package:anilist/shared/widgets/app_chip.dart';
import 'package:anilist/shared/widgets/episode_card.dart';
import 'package:anilist/shared/widgets/net_image.dart';
import 'package:anilist/shared/widgets/section_header.dart';
import 'package:anilist/shared/widgets/state_views.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => ExploreViewModel(ctx.read<AnimeRepository>())..load(),
      child: const _ExploreView(),
    );
  }
}

/// Decorative moods. Each maps onto a real catalogue genre by name, so a tap
/// always lands on a genre that actually exists.
const _moods = <String, List<String>>{
  'Yang pendek': ['Slice of Life', 'Comedy'],
  'Bikin nangis': ['Drama', 'Tragedy'],
  'Comfort watch': ['Slice of Life', 'Comedy'],
  'Mind games': ['Psychological', 'Mystery', 'Suspense'],
  'Duel seru': ['Action', 'Adventure'],
  'Slow burn': ['Romance'],
};

/// Tiles shown before the "Semua" shortcut — keeps the landing page scannable.
const _genreTileLimit = 8;

class _ExploreView extends StatelessWidget {
  const _ExploreView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ExploreViewModel>();

    if (vm.loading && vm.genres.isEmpty && vm.airing.isEmpty) {
      return SafeArea(child: StateViews.loading(label: 'Memuat jelajah'));
    }

    if (vm.error != null && vm.genres.isEmpty && vm.airing.isEmpty) {
      return SafeArea(
        child: Center(
          child: StateViews.error(
            vm.error!,
            onRetry: () => context.read<ExploreViewModel>().load(),
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      backgroundColor: AppColors.surface,
      onRefresh: () => context.read<ExploreViewModel>().refresh(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              MediaQuery.paddingOf(context).top + 10,
              20,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Explore',
                  style: TextStyle(
                    fontSize: 26,
                    height: 1.15,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.6,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_formatCount(vm.catalogueTotal)} judul di katalog · ${vm.genres.length} genre',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const _SearchEntry(),
          const SizedBox(height: 22),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SectionHeader(
              'Genre',
              action: 'Semua',
              onAction: () => context.push(AppRoutes.search),
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _GenreGrid(
              genres: vm.genres.take(_genreTileLimit).toList(growable: false),
              airing: vm.airing,
            ),
          ),
          const SizedBox(height: 22),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: SectionHeader('Pilih suasana'),
          ),
          const SizedBox(height: 10),
          _MoodRow(genres: vm.genres),
          if (vm.episodes.isNotEmpty) ...[
            const SizedBox(height: 20),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: SectionHeader('Tayang hari ini'),
            ),
            const SizedBox(height: 10),
            _EpisodeRow(items: vm.episodes),
          ],
          const SizedBox(height: 110),
        ],
      ),
    );
  }
}

/// A read-only search affordance: looks like a field, but the real input lives
/// on the search screen.
class _SearchEntry extends StatelessWidget {
  const _SearchEntry();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GestureDetector(
        onTap: () => context.push(AppRoutes.search),
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: AppColors.border),
          ),
          child: const Row(
            children: [
              Icon(Icons.search_rounded, size: 18, color: AppColors.muted),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Cari anime, studio, genre…',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.dim,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GenreGrid extends StatelessWidget {
  const _GenreGrid({required this.genres, required this.airing});

  final List<Genre> genres;
  final List<Anime> airing;

  @override
  Widget build(BuildContext context) {
    if (genres.isEmpty) {
      return StateViews.empty(
        'Genre belum tersedia',
        icon: Icons.category_outlined,
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: genres.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 11,
        mainAxisSpacing: 11,
        childAspectRatio: 171 / 92,
      ),
      itemBuilder: (context, index) {
        final genre = genres[index];
        final art = airing.isEmpty ? null : airing[index % airing.length];
        return _GenreTile(genre: genre, art: art);
      },
    );
  }
}

class _GenreTile extends StatelessWidget {
  const _GenreTile({required this.genre, this.art});

  final Genre genre;
  final Anime? art;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(AppRoutes.genre(genre.id, genre.name)),
      behavior: HitTestBehavior.opaque,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Stack(
          fit: StackFit.expand,
          children: [
            NetImage(art?.cover ?? ''),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xB8121314), Color(0xF5121314)],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    genre.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      height: 1.15,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${_formatCount(genre.count)} judul',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: const Color(0x33F4F4F5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.arrow_upward_rounded,
                      size: 12,
                      color: AppColors.ink,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MoodRow extends StatelessWidget {
  const _MoodRow({required this.genres});

  final List<Genre> genres;

  @override
  Widget build(BuildContext context) {
    if (genres.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 32,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _moods.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final label = _moods.keys.elementAt(index);
          final genre = _matchGenre(genres, _moods[label]!);
          return AppChip(
            label,
            onTap: genre == null
                ? null
                : () => context.push(AppRoutes.genre(genre.id, genre.name)),
          );
        },
      ),
    );
  }
}

class _EpisodeRow extends StatelessWidget {
  const _EpisodeRow({required this.items});

  final List<Anime> items;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 172,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(left: 20, right: 8),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final anime = items[index];
          return EpisodeCard(
            anime,
            episode: index + 1,
            onTap: () => context.push(AppRoutes.anime(anime.id)),
          );
        },
      ),
    );
  }
}

/// Exact name match first, then a contains match, then the first genre so a
/// mood chip always has somewhere to go.
Genre? _matchGenre(List<Genre> genres, List<String> candidates) {
  for (final candidate in candidates) {
    for (final genre in genres) {
      if (genre.name.toLowerCase() == candidate.toLowerCase()) return genre;
    }
  }
  for (final candidate in candidates) {
    for (final genre in genres) {
      if (genre.name.toLowerCase().contains(candidate.toLowerCase())) {
        return genre;
      }
    }
  }
  return genres.isEmpty ? null : genres.first;
}

/// 1240 -> "1.240" so counts read like Indonesian copy.
String _formatCount(int value) {
  final digits = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}
