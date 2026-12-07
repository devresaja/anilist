import 'package:anilist/core/theme/app_theme.dart';
import 'package:anilist/data/models/anime.dart';
import 'package:anilist/data/repositories/anime_repository.dart';
import 'package:anilist/features/detail/viewmodel/detail_viewmodel.dart';
import 'package:anilist/shared/utils/links.dart';
import 'package:anilist/shared/widgets/anime_rail.dart';
import 'package:anilist/shared/widgets/net_image.dart';
import 'package:anilist/shared/widgets/score_pill.dart';
import 'package:anilist/shared/widgets/state_views.dart';
import 'package:anilist/shared/widgets/trailer_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.animeId});

  final int animeId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) =>
          DetailViewModel(ctx.read<AnimeRepository>(), animeId)..load(),
      child: const _DetailView(),
    );
  }
}

class _DetailView extends StatefulWidget {
  const _DetailView();

  @override
  State<_DetailView> createState() => _DetailViewState();
}

class _DetailViewState extends State<_DetailView> {
  bool _expandedSynopsis = false;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DetailViewModel>();
    final bundle = vm.bundle;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: bundle == null
          ? SafeArea(
              child: Stack(
                children: [
                  if (vm.error != null)
                    Center(
                      child: StateViews.error(
                        vm.error!,
                        onRetry: () => context.read<DetailViewModel>().load(),
                      ),
                    )
                  else
                    StateViews.loading(label: 'Memuat detail'),
                  Positioned(
                    top: 6,
                    left: 12,
                    child: _CircleButton(
                      icon: Icons.arrow_back_rounded,
                      onTap: () => context.pop(),
                    ),
                  ),
                ],
              ),
            )
          : CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 420,
                  pinned: true,
                  stretch: true,
                  backgroundColor: AppColors.bg,
                  leading: Padding(
                    padding: const EdgeInsets.only(left: 12),
                    child: Center(
                      child: _CircleButton(
                        icon: Icons.arrow_back_rounded,
                        onTap: () => context.pop(),
                      ),
                    ),
                  ),
                  actions: [
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: Center(
                        child: _CircleButton(
                          icon: Icons.ios_share_rounded,
                          onTap: () => _share(bundle.anime),
                        ),
                      ),
                    ),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    collapseMode: CollapseMode.parallax,
                    background: _Hero(anime: bundle.anime),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          bundle.anime.genres.map((g) => g.name).join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: AppColors.muted,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 46,
                                child: FilledButton.icon(
                                  onPressed: () =>
                                      TrailerSheet.show(context, bundle.anime),
                                  icon: const Icon(Icons.play_arrow_rounded,
                                      size: 20),
                                  label: const Text('Play trailer'),
                                ),
                              ),
                            ),
                            const SizedBox(width: 9),
                            SizedBox(
                              width: 140,
                              height: 46,
                              child: OutlinedButton.icon(
                                onPressed: () => _showStreams(context, bundle),
                                icon: const Icon(Icons.tv_rounded, size: 16),
                                label: const Text('Streams'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        if ((bundle.anime.synopsis ?? '').isNotEmpty) ...[
                          const Text(
                            'Sinopsis',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: AppColors.ink,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            bundle.anime.synopsis!,
                            maxLines: _expandedSynopsis ? null : 3,
                            overflow: _expandedSynopsis
                                ? TextOverflow.clip
                                : TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10.5,
                              height: 1.55,
                              fontWeight: FontWeight.w500,
                              color: AppColors.muted,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => setState(
                                () => _expandedSynopsis = !_expandedSynopsis),
                            behavior: HitTestBehavior.opaque,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                _expandedSynopsis ? 'Tutup' : 'Baca selengkapnya',
                                style: const TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: _Fact(
                                label: 'Studio',
                                value: bundle.anime.studios.isEmpty
                                    ? '—'
                                    : bundle.anime.studios.first.name,
                              ),
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: _Fact(
                                label: 'Member',
                                value: bundle.anime.members == null
                                    ? '—'
                                    : '${(bundle.anime.members! / 1000).round()}k',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),
                        const Text(
                          'Episode',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (bundle.episodes.isEmpty)
                          const Text(
                            'Belum ada daftar episode untuk judul ini.',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w500,
                              color: AppColors.muted,
                            ),
                          )
                        else
                          ...bundle.episodes.take(5).map(
                                (ep) => Padding(
                                  padding: const EdgeInsets.only(bottom: 7),
                                  child: _EpisodeRow(
                                    anime: bundle.anime,
                                    episode: ep,
                                  ),
                                ),
                              ),
                        if (bundle.episodes.length > 5)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              '+${bundle.episodes.length - 5} episode lainnya',
                              style: const TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.dim,
                              ),
                            ),
                          ),
                        const SizedBox(height: 120),
                      ],
                    ),
                  ),
                ),
                if (bundle.recommendations.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 120, top: 4),
                      child: AnimeRail(
                        title: 'Karya serupa',
                        items: bundle.recommendations,
                        onTapItem: (anime) =>
                            context.push('/anime/${anime.id}'),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  void _share(Anime anime) {
    openExternal('https://myanimelist.net/anime/${anime.id}');
  }

  void _showStreams(BuildContext context, AnimeDetailBundle bundle) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _StreamSheet(bundle: bundle),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.anime});

  final Anime anime;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        NetImage(anime.backdrop, fit: BoxFit.cover),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0x99121314),
                Color(0x10121314),
                Color(0xD9121314),
                AppColors.bg,
              ],
              stops: [0, 0.25, 0.62, 1],
            ),
          ),
        ),
        Positioned(
          left: 20,
          right: 20,
          bottom: 18,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      (anime.status ?? 'AIRING').toUpperCase(),
                      style: const TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.8,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (anime.rank != null)
                    Text(
                      'Rank #${anime.rank}',
                      style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.muted,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                anime.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 25,
                  height: 1.14,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.4,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  ScorePill(anime.score),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      [
                        anime.metaLine,
                        if ((anime.duration ?? '').isNotEmpty) anime.duration!,
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: AppColors.muted,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class _EpisodeRow extends StatelessWidget {
  const _EpisodeRow({required this.anime, required this.episode});

  final Anime anime;
  final AnimeEpisode episode;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 74,
            height: 46,
            child: NetImage(anime.backdrop, radius: 9),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'EPISODE ${episode.number.toString().padLeft(2, '0')}',
                  style: const TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.6,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  episode.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded,
              size: 16, color: AppColors.dim),
        ],
      ),
    );
  }
}

class _StreamSheet extends StatelessWidget {
  const _StreamSheet({required this.bundle});

  final AnimeDetailBundle bundle;

  @override
  Widget build(BuildContext context) {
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
            Text(
              'Official streams',
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w900,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              bundle.anime.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 14),
            if (bundle.streams.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'Belum ada tautan resmi untuk judul ini di katalog.',
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.muted,
                  ),
                ),
              )
            else
              ...bundle.streams.map(
                (stream) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    onTap: () => openExternal(stream.url),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceAlt,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: AppColors.bg,
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: const Icon(Icons.tv_rounded,
                                size: 17, color: AppColors.primary),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  stream.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.ink,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                const Text(
                                  'Tautan resmi · buka aplikasi',
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.north_east_rounded,
                              size: 15, color: AppColors.muted),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 6),
            const Text(
              'Anilist tidak menghosting video. Tautan berasal dari JustWatch dan bisa berupa redirect afiliasi.',
              style: TextStyle(
                fontSize: 9,
                height: 1.45,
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

class _CircleButton extends StatelessWidget {
  const _CircleButton({required this.icon, this.onTap});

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
