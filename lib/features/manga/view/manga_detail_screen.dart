import 'package:anilist/core/theme/app_theme.dart';
import 'package:anilist/data/models/anime_content.dart';
import 'package:anilist/data/repositories/anime_repository.dart';
import 'package:anilist/shared/utils/links.dart';
import 'package:anilist/shared/widgets/expandable_text.dart';
import 'package:anilist/shared/widgets/net_image.dart';
import 'package:anilist/shared/widgets/score_pill.dart';
import 'package:anilist/shared/widgets/state_views.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

/// Manga / light-novel detail reached from an anime's relations. It lives in
/// the app now instead of being thrown out to myanimelist.net.
class MangaDetailScreen extends StatefulWidget {
  const MangaDetailScreen({super.key, required this.mangaId});

  final int mangaId;

  @override
  State<MangaDetailScreen> createState() => _MangaDetailScreenState();
}

class _MangaDetailScreenState extends State<MangaDetailScreen> {
  late final Future<Manga> _future;

  @override
  void initState() {
    super.initState();
    _future = context.read<AnimeRepository>().manga(widget.mangaId);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Manga>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            backgroundColor: AppColors.bg,
            body: SafeArea(
              child: StateViews.loading(
                label: context.tr('state_loading_detail'),
              ),
            ),
          );
        }
        final manga = snapshot.data;
        if (manga == null) {
          return Scaffold(
            backgroundColor: AppColors.bg,
            body: SafeArea(
              child: Stack(
                children: [
                  Center(
                    child: StateViews.error(
                      snapshot.error?.toString() ??
                          context.tr('manga_not_found'),
                    ),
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
            ),
          );
        }
        return _MangaView(manga: manga);
      },
    );
  }
}

class _MangaView extends StatelessWidget {
  const _MangaView({required this.manga});

  final Manga manga;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 340,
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
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.parallax,
              background: Stack(
                fit: StackFit.expand,
                children: [
                  NetImage(manga.imageUrl ?? '', fit: BoxFit.cover),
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
                                (manga.type ?? 'MANGA').toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.8,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                            if (manga.rank != null) ...[
                              const SizedBox(width: 8),
                              Text(
                                context.tr(
                                  'label_rank',
                                  namedArgs: {'rank': '${manga.rank}'},
                                ),
                                style: const TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.muted,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          manga.title,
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
                            ScorePill(manga.score),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                manga.metaLine,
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
                        if (manga.genres.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            manga.genres.take(4).join(' · '),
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
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if ((manga.synopsis ?? '').isNotEmpty) ...[
                    Text(
                      context.tr('label_synopsis'),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 5),
                    ExpandableText(manga.synopsis!),
                    const SizedBox(height: 16),
                  ],
                  _Facts(manga: manga),
                  if ((manga.url ?? '').isNotEmpty) ...[
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 46,
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => openExternal(manga.url),
                        icon: const Icon(Icons.open_in_new_rounded, size: 16),
                        label: Text(context.tr('action_open_mal')),
                      ),
                    ),
                  ],
                  SizedBox(height: 24 + MediaQuery.paddingOf(context).bottom),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Facts extends StatelessWidget {
  const _Facts({required this.manga});

  final Manga manga;

  @override
  Widget build(BuildContext context) {
    final facts = <({String label, String value})>[
      if (manga.chapters != null)
        (label: context.tr('label_chapters'), value: '${manga.chapters}'),
      if (manga.volumes != null)
        (label: context.tr('label_volumes'), value: '${manga.volumes}'),
      if ((manga.status ?? '').isNotEmpty)
        (label: context.tr('label_status'), value: manga.status!),
      if ((manga.published ?? '').isNotEmpty)
        (label: context.tr('label_published'), value: manga.published!),
      if (manga.authors.isNotEmpty)
        (label: context.tr('label_authors'), value: manga.authors.join(', ')),
      if (manga.serializations.isNotEmpty)
        (
          label: context.tr('label_serialization'),
          value: manga.serializations.first,
        ),
      if (manga.members != null)
        (
          label: context.tr('label_members'),
          value: _formatCount(manga.members!),
        ),
      if (manga.favorites != null)
        (
          label: context.tr('label_favorites'),
          value: _formatCount(manga.favorites!),
        ),
    ];
    if (facts.isEmpty) return const SizedBox.shrink();
    const gap = 9.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - gap) / 2;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final fact in facts)
              SizedBox(
                width: width,
                child: Container(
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
                        fact.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: AppColors.muted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        fact.value,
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
                ),
              ),
          ],
        );
      },
    );
  }
}

String _formatCount(int value) {
  if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
  if (value >= 1000) return '${(value / 1000).round()}k';
  return '$value';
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
