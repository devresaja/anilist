import 'package:anilist/core/router/app_router.dart';
import 'package:anilist/core/theme/app_theme.dart';
import 'package:anilist/data/models/anime.dart';
import 'package:anilist/data/repositories/anime_repository.dart';
import 'package:anilist/features/detail/viewmodel/detail_viewmodel.dart';
import 'package:anilist/features/detail/view/widgets/character_section.dart';
import 'package:anilist/features/detail/view/widgets/detail_sections.dart';
import 'package:anilist/features/detail/view/widgets/gallery_section.dart';
import 'package:anilist/shared/utils/links.dart';
import 'package:anilist/shared/widgets/anime_rail.dart';
import 'package:anilist/shared/widgets/expandable_text.dart';
import 'package:anilist/shared/widgets/net_image.dart';
import 'package:anilist/shared/widgets/score_pill.dart';
import 'package:anilist/shared/widgets/section_header.dart';
import 'package:anilist/shared/widgets/state_views.dart';
import 'package:anilist/shared/widgets/trailer_sheet.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

/// One vertical rhythm for the whole detail page. Every block (buttons, synopsis,
/// facts, episodes, characters, themes, relations, gallery, recommendations) is
/// separated by [_sectionGap]; a section header sits [_headerGap] above its
/// content, a small label [_labelGap] above its body, and list rows [_rowGap]
/// apart. The last row of a block carries no bottom padding so a section gap is
/// never inflated.
const double _sectionGap = 24;
const double _headerGap = 10;
const double _labelGap = 6;
const double _rowGap = 8;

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
                    StateViews.loading(
                      label: context.tr('state_loading_detail'),
                    ),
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
                  expandedHeight: bundle.anime.genres.isEmpty ? 420 : 452,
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
                        Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 46,
                                child: FilledButton.icon(
                                  onPressed: () =>
                                      TrailerSheet.show(context, bundle.anime),
                                  icon: const Icon(
                                    Icons.play_arrow_rounded,
                                    size: 20,
                                  ),
                                  label: Text(context.tr('home_play_trailer')),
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
                                label: Text(context.tr('detail_streams')),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: _sectionGap),
                        if ((bundle.anime.synopsis ?? '').isNotEmpty) ...[
                          Text(
                            context.tr('label_synopsis'),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: AppColors.ink,
                            ),
                          ),
                          const SizedBox(height: _labelGap),
                          ExpandableText(bundle.anime.synopsis!),
                        ],
                        const SizedBox(height: _sectionGap),
                        FactsGrid(facts: _facts(context, bundle.anime)),
                        const SizedBox(height: _sectionGap),
                        SectionHeader(
                          context.tr('label_episode'),
                          action: bundle.episodes.isEmpty
                              ? null
                              : context.tr('action_see_all'),
                          onAction: () => _showEpisodeList(context, bundle),
                        ),
                        const SizedBox(height: _headerGap),
                        if (bundle.episodes.isEmpty)
                          Text(
                            context.tr('detail_no_episodes'),
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w500,
                              color: AppColors.muted,
                            ),
                          )
                        else
                          for (final (index, ep)
                              in bundle.episodes.take(5).indexed)
                            Padding(
                              padding: EdgeInsets.only(
                                bottom:
                                    index == bundle.episodes.take(5).length - 1
                                    ? 0
                                    : _rowGap,
                              ),
                              child: _EpisodeRow(
                                anime: bundle.anime,
                                episode: ep,
                                onTap: () => _openEpisode(context, bundle, ep),
                              ),
                            ),
                        if (vm.characters.isNotEmpty ||
                            vm.charactersLoading) ...[
                          const SizedBox(height: _sectionGap),
                          CharacterSection(
                            characters: vm.characters,
                            loading: vm.charactersLoading,
                          ),
                        ],
                        if (vm.themes != null) ...[
                          const SizedBox(height: _sectionGap),
                          ThemesSection(themes: vm.themes),
                        ],
                        if (vm.relations.isNotEmpty) ...[
                          const SizedBox(height: _sectionGap),
                          RelationsSection(relations: vm.relations),
                        ],
                        if (vm.pictures.isNotEmpty) ...[
                          const SizedBox(height: _sectionGap),
                          GallerySection(pictures: vm.pictures),
                        ],
                        SizedBox(
                          height: bundle.recommendations.isEmpty
                              ? _sectionGap +
                                    MediaQuery.paddingOf(context).bottom
                              : _sectionGap,
                        ),
                      ],
                    ),
                  ),
                ),
                if (bundle.recommendations.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.only(
                        bottom: 24 + MediaQuery.paddingOf(context).bottom,
                      ),
                      child: AnimeRail(
                        title: context.tr('detail_similar'),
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

  /// Catalogue facts for the info grid; unknown fields are simply skipped.
  List<({String label, String value})> _facts(
    BuildContext context,
    Anime anime,
  ) {
    final studio = anime.studios.isEmpty ? '—' : anime.studios.first.name;
    final seasonYear = [
      if ((anime.season ?? '').isNotEmpty)
        '${anime.season![0].toUpperCase()}${anime.season!.substring(1)}',
      if (anime.year != null) '${anime.year}',
    ].join(' ');

    return [
      (label: context.tr('label_studio'), value: studio),
      (label: context.tr('label_members'), value: anime.membersLabel),
      if ((anime.source ?? '').isNotEmpty)
        (label: context.tr('label_source'), value: anime.source!),
      if ((anime.rating ?? '').isNotEmpty)
        (label: context.tr('label_rating'), value: anime.rating!),
      if (seasonYear.isNotEmpty)
        (label: context.tr('label_season'), value: seasonYear),
      if ((anime.airedRange ?? '').isNotEmpty)
        (label: context.tr('label_aired'), value: anime.airedRange!),
      if ((anime.broadcast ?? '').isNotEmpty)
        (label: context.tr('label_broadcast'), value: anime.broadcast!),
      if ((anime.duration ?? '').isNotEmpty)
        (label: context.tr('label_duration'), value: anime.duration!),
    ];
  }

  void _openEpisode(
    BuildContext context,
    AnimeDetailBundle bundle,
    AnimeEpisode episode,
  ) {
    context.push(
      AppRoutes.episode(
        bundle.anime.id,
        episode.number,
        animeTitle: bundle.anime.title,
        cover: bundle.anime.cover,
      ),
    );
  }

  /// Full episode list: the detail page only shows the first five, and the API
  /// returns up to a hundred per page, so a sheet is enough here.
  void _showEpisodeList(BuildContext context, AnimeDetailBundle bundle) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) => _EpisodeListSheet(
        bundle: bundle,
        onSelect: (episode) {
          Navigator.of(sheetContext).pop();
          _openEpisode(context, bundle, episode);
        },
      ),
    );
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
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
                      context.tr(
                        'label_rank',
                        namedArgs: {'rank': '${anime.rank}'},
                      ),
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
              if (anime.genres.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  anime.genres.take(4).map((genre) => genre.name).join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _EpisodeRow extends StatelessWidget {
  const _EpisodeRow({required this.anime, required this.episode, this.onTap});

  final Anime anime;
  final AnimeEpisode episode;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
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
              child: NetImage(
                anime.backdrop,
                fallbackUrl: anime.backdropFallback,
                radius: 9,
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr(
                      'episode_badge',
                      namedArgs: {
                        'number': episode.number.toString().padLeft(2, '0'),
                      },
                    ),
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
            const Icon(
              Icons.chevron_right_rounded,
              size: 16,
              color: AppColors.dim,
            ),
          ],
        ),
      ),
    );
  }
}

class _StreamSheet extends StatelessWidget {
  const _StreamSheet({required this.bundle});

  final AnimeDetailBundle bundle;

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.85;

    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.all(12),
        constraints: BoxConstraints(maxHeight: maxHeight),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.sheet),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: Column(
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
                    context.tr('detail_official_streams'),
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
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (bundle.streams.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          context.tr('detail_no_streams'),
                          style: const TextStyle(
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
                                    child: const Icon(
                                      Icons.tv_rounded,
                                      size: 17,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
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
                                        Text(
                                          context.tr('detail_stream_note'),
                                          style: const TextStyle(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.muted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    Icons.north_east_rounded,
                                    size: 15,
                                    color: AppColors.muted,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: 6),
                    Text(
                      context.tr('detail_stream_disclaimer'),
                      style: const TextStyle(
                        fontSize: 9,
                        height: 1.45,
                        fontWeight: FontWeight.w600,
                        color: AppColors.dim,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// All episodes of the title, scrollable: the API returns them in one page and
/// every row opens the episode detail.
class _EpisodeListSheet extends StatelessWidget {
  const _EpisodeListSheet({required this.bundle, required this.onSelect});

  final AnimeDetailBundle bundle;
  final void Function(AnimeEpisode episode) onSelect;

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.85;

    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.all(12),
        constraints: BoxConstraints(maxHeight: maxHeight),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.sheet),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: Column(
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
                    context.tr('detail_all_episodes'),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    context.tr(
                      'detail_episodes_count',
                      namedArgs: {
                        'count': '${bundle.episodes.length}',
                        'title': bundle.anime.title,
                      },
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                itemCount: bundle.episodes.length,
                separatorBuilder: (_, _) => const SizedBox(height: 7),
                itemBuilder: (context, index) {
                  final episode = bundle.episodes[index];
                  return _EpisodeRow(
                    anime: bundle.anime,
                    episode: episode,
                    onTap: () => onSelect(episode),
                  );
                },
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
