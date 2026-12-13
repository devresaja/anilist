import 'package:anilist/core/router/app_router.dart';
import 'package:anilist/core/theme/app_theme.dart';
import 'package:anilist/data/models/anime.dart';
import 'package:anilist/data/repositories/anime_repository.dart';
import 'package:anilist/features/home/viewmodel/home_viewmodel.dart';
import 'package:anilist/shared/utils/weekday.dart';
import 'package:anilist/shared/widgets/anime_rail.dart';
import 'package:anilist/shared/widgets/brand_logo.dart';
import 'package:anilist/shared/widgets/episode_card.dart';
import 'package:anilist/shared/widgets/net_image.dart';
import 'package:anilist/shared/widgets/section_header.dart';
import 'package:anilist/shared/widgets/state_views.dart';
import 'package:anilist/shared/widgets/trailer_sheet.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => HomeViewModel(ctx.read<AnimeRepository>())..load(),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeViewModel>();

    if (vm.loading && vm.airing.isEmpty) {
      return SafeArea(child: StateViews.loading());
    }

    if (vm.error != null && vm.airing.isEmpty) {
      return SafeArea(
        child: Center(
          child: StateViews.error(
            vm.error!,
            onRetry: () => context.read<HomeViewModel>().load(),
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      backgroundColor: AppColors.surface,
      onRefresh: () => context.read<HomeViewModel>().refresh(),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(child: _HeroCarousel(items: vm.heroes)),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 18),
              child: AnimeRail(
                title: context.tr('home_top_hits'),
                items: vm.top.take(12).toList(),
                showRank: true,
                actionLabel: context.tr('home_ranking'),
                onAction: () => context.push(
                  AppRoutes.catalogList(
                    title: context.tr('home_ranking_title'),
                    ranking: true,
                  ),
                ),
                onTapItem: _openDetail(context),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 20),
              child: _WeekSchedule(items: vm.week.take(12).toList()),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 20),
              child: AnimeRail(
                title: context.tr('home_because_action'),
                items: vm.becauseYouWatch,
                cardWidth: 106,
                actionLabel: context.tr('action_see_all'),
                onAction: () {
                  final actionGenres = _genreIds(vm.becauseYouWatch, 'Action');
                  context.push(
                    AppRoutes.catalogList(
                      title: context.tr('home_because_action'),
                      subtitle: actionGenres == null
                          ? context.tr('home_action_subtitle_generic')
                          : context.tr('home_action_subtitle'),
                      genres: actionGenres,
                    ),
                  );
                },
                onTapItem: _openDetail(context),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 110)),
        ],
      ),
    );
  }
}

void Function(Anime anime) _openDetail(BuildContext context) {
  return (anime) => context.push(AppRoutes.anime(anime.id));
}

/// Ids of [name] as seen in [items]; the rails carry no genre ids of their own,
/// so the first match in the loaded catalogue is used as the filter.
List<int>? _genreIds(List<Anime> items, String name) {
  for (final anime in items) {
    for (final genre in anime.genres) {
      if (genre.name.toLowerCase() == name.toLowerCase()) return [genre.id];
    }
  }
  return null;
}

class _HeroCarousel extends StatefulWidget {
  const _HeroCarousel({required this.items});

  final List<Anime> items;

  @override
  State<_HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends State<_HeroCarousel> {
  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) return const SizedBox(height: 100);

    return SizedBox(
      height: 420,
      child: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: widget.items.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (context, i) => _HeroSlide(anime: widget.items[i]),
          ),
          Positioned(
            left: 20,
            right: 20,
            top: MediaQuery.paddingOf(context).top + 10,
            child: Row(
              children: [
                const _BrandMark(),
                const Spacer(),
                _RoundAction(
                  icon: Icons.search_rounded,
                  onTap: () => context.push(AppRoutes.search),
                ),
                const SizedBox(width: 8),
                _RoundAction(
                  icon: Icons.calendar_month_rounded,
                  onTap: () => context.go(AppRoutes.schedule),
                ),
              ],
            ),
          ),
          Positioned(
            left: 20,
            bottom: 14,
            child: Row(
              children: [
                for (var i = 0; i < widget.items.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 5),
                    width: i == _index ? 20 : 6,
                    height: 3,
                    decoration: BoxDecoration(
                      color: i == _index ? AppColors.primary : AppColors.dim,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    return const BrandLogo(size: 30);
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({required this.icon, this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: const Color(0xFF0B0C0D),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(icon, size: 18, color: AppColors.ink),
      ),
    );
  }
}

class _HeroSlide extends StatelessWidget {
  const _HeroSlide({required this.anime});

  final Anime anime;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(AppRoutes.anime(anime.id)),
      child: Stack(
        fit: StackFit.expand,
        children: [
          NetImage(
            anime.backdrop,
            fallbackUrl: anime.backdropFallback,
            fit: BoxFit.cover,
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xB3121314),
                  Color(0x1A121314),
                  Color(0xE0121314),
                  AppColors.bg,
                ],
                stops: [0, 0.3, 0.72, 1],
              ),
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 34,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 5,
                            height: 5,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            context.tr('home_now_airing'),
                            style: const TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1,
                              color: AppColors.primary,
                              height: 1.1,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      anime.genres.take(2).map((g) => g.name).join(' · '),
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  anime.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 27,
                    height: 1.12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _HeroButton(
                      label: context.tr('home_play_trailer'),
                      icon: Icons.play_arrow_rounded,
                      filled: true,
                      onTap: () => _openTrailer(context, anime),
                    ),
                    const SizedBox(width: 8),
                    _HeroButton(
                      label: context.tr('home_detail'),
                      icon: Icons.info_outline_rounded,
                      onTap: () => context.push(AppRoutes.anime(anime.id)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openTrailer(BuildContext context, Anime anime) {
    if ((anime.trailer?.url ?? '').isEmpty) {
      context.push(AppRoutes.anime(anime.id));
      return;
    }
    TrailerSheet.show(
      context,
      anime,
      // Keep the sheet above the floating tab bar; the root-navigator barrier
      // still blocks taps on the nav while it is open.
      bottomOffset: AppLayout.bottomNavHeight + AppSpacing.sm,
    );
  }
}

class _HeroButton extends StatelessWidget {
  const _HeroButton({
    required this.label,
    required this.icon,
    this.filled = false,
    this.onTap,
  });

  final String label;
  final IconData icon;
  final bool filled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: filled ? AppColors.primary : AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 17,
              color: filled ? const Color(0xFF08100F) : AppColors.ink,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: filled ? const Color(0xFF08100F) : AppColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekSchedule extends StatelessWidget {
  const _WeekSchedule({required this.items});

  final List<ScheduleEntry> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SectionHeader(
            context.tr('home_schedule'),
            action: context.tr('action_see_all'),
            onAction: () => context.go(AppRoutes.schedule),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 172,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(left: 20, right: 8),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final entry = items[index];
              return EpisodeCard(
                entry.anime,
                badge: scheduleBadge(entry.day, entry.time),
                subtitle:
                    '${entry.anime.type ?? 'TV'} · '
                    '${entry.anime.episodeLabel} · JST',
                onTap: () => context.push(AppRoutes.anime(entry.anime.id)),
              );
            },
          ),
        ),
      ],
    );
  }
}
