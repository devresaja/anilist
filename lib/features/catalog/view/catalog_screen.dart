import 'package:anilist/core/router/app_router.dart';
import 'package:anilist/core/theme/app_theme.dart';
import 'package:anilist/data/repositories/anime_repository.dart';
import 'package:anilist/features/catalog/viewmodel/catalog_viewmodel.dart';
import 'package:anilist/shared/widgets/app_chip.dart';
import 'package:anilist/shared/widgets/poster_card.dart';
import 'package:anilist/shared/widgets/state_views.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

/// Generic "Lihat semua" destination: a paged poster grid for a ranking or any
/// catalogue query, so every section header has somewhere real to go.
class CatalogScreen extends StatelessWidget {
  const CatalogScreen({
    super.key,
    required this.title,
    this.subtitle,
    this.ranking = false,
    this.orderBy = 'members',
    this.genres,
    this.query,
  });

  final String title;
  final String? subtitle;
  final bool ranking;
  final String orderBy;
  final List<int>? genres;
  final String? query;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => CatalogViewModel(
        ctx.read<AnimeRepository>(),
        title: title,
        subtitle: subtitle,
        ranking: ranking,
        initialOrder: orderBy,
        genres: genres,
        query: query,
      )..load(),
      child: const _CatalogView(),
    );
  }
}

/// Sort options exposed as chips; each value is a valid API `orderBy`.
const _sorts = <({String orderBy, String labelKey, String captionKey})>[
  (
    orderBy: 'members',
    labelKey: 'sort_popularity',
    captionKey: 'sort_caption_popularity',
  ),
  (orderBy: 'score', labelKey: 'sort_score', captionKey: 'sort_caption_score'),
  (
    orderBy: 'start_date',
    labelKey: 'sort_newest',
    captionKey: 'sort_caption_newest',
  ),
];

/// Tile ratio: PosterCard needs its 1.42 art block plus a title line.
const _tileAspect = 171 / 266;
const _gridSpacing = 11.0;
const _hPad = 20.0;

class _CatalogView extends StatefulWidget {
  const _CatalogView();

  @override
  State<_CatalogView> createState() => _CatalogViewState();
}

class _CatalogViewState extends State<_CatalogView> {
  final _controller = ScrollController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
  }

  @override
  void dispose() {
    _controller.removeListener(_onScroll);
    _controller.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_controller.hasClients) return;
    if (_controller.position.extentAfter < 300) {
      context.read<CatalogViewModel>().loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CatalogViewModel>();
    final sortCaption = _sorts
        .firstWhere(
          (sort) => sort.orderBy == vm.order,
          orElse: () => _sorts.first,
        )
        .captionKey
        .tr();

    final caption = vm.ranking
        ? context.tr('catalog_ranking_caption')
        : (vm.subtitle ??
              context.tr(
                'catalog_sort_caption',
                namedArgs: {'sort': sortCaption},
              ));

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Row(
                children: [
                  _CircleBackButton(onTap: () => context.pop()),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          vm.title.isEmpty
                              ? context.tr('catalog_title')
                              : vm.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 20,
                            height: 1.2,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.4,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          context.tr(
                            'genre_count',
                            namedArgs: {
                              'count': _formatCount(vm.total),
                              'sort': caption,
                            },
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (!vm.ranking)
              SizedBox(
                height: 32,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: _hPad),
                  itemCount: _sorts.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final sort = _sorts[index];
                    return AppChip(
                      sort.labelKey.tr(),
                      active: vm.order == sort.orderBy,
                      onTap: () => context.read<CatalogViewModel>().setOrder(
                        sort.orderBy,
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 12),
            Expanded(
              child: _Results(vm: vm, controller: _controller),
            ),
          ],
        ),
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({required this.vm, required this.controller});

  final CatalogViewModel vm;
  final ScrollController controller;

  @override
  Widget build(BuildContext context) {
    if (vm.loading && vm.items.isEmpty) {
      return const _SkeletonGrid();
    }

    if (vm.error != null && vm.items.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          child: StateViews.error(
            vm.error!,
            onRetry: () => context.read<CatalogViewModel>().load(),
          ),
        ),
      );
    }

    if (vm.items.isEmpty) {
      return Center(
        child: StateViews.empty(
          context.tr('catalog_empty'),
          icon: Icons.movie_filter_outlined,
        ),
      );
    }

    final width =
        (MediaQuery.sizeOf(context).width - _hPad * 2 - _gridSpacing) / 2;

    return CustomScrollView(
      controller: controller,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: _hPad),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: _gridSpacing,
              mainAxisSpacing: 14,
              childAspectRatio: _tileAspect,
            ),
            delegate: SliverChildBuilderDelegate((context, index) {
              final anime = vm.items[index];
              return PosterCard(
                anime,
                width: width,
                showMeta: false,
                rank: vm.ranking ? index + 1 : null,
                onTap: () => context.push(AppRoutes.anime(anime.id)),
              );
            }, childCount: vm.items.length),
          ),
        ),
        if (vm.loadingMore)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 110)),
      ],
    );
  }
}

class _CircleBackButton extends StatelessWidget {
  const _CircleBackButton({required this.onTap});

  final VoidCallback onTap;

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
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
        ),
        child: const Icon(
          Icons.arrow_back_rounded,
          size: 18,
          color: AppColors.ink,
        ),
      ),
    );
  }
}

class _SkeletonGrid extends StatelessWidget {
  const _SkeletonGrid();

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(_hPad, 0, _hPad, 24),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 6,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: _gridSpacing,
        mainAxisSpacing: 14,
        childAspectRatio: _tileAspect,
      ),
      itemBuilder: (_, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: StateViews.imageSkeleton()),
          const SizedBox(height: 8),
          const _SkeletonBar(width: 92),
          const SizedBox(height: 5),
          const _SkeletonBar(width: 56),
        ],
      ),
    );
  }
}

class _SkeletonBar extends StatelessWidget {
  const _SkeletonBar({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 8,
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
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
