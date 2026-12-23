import 'dart:async';

import 'package:anilist/core/router/app_router.dart';
import 'package:anilist/core/theme/app_theme.dart';
import 'package:anilist/data/models/anime.dart';
import 'package:anilist/data/repositories/anime_repository.dart';
import 'package:anilist/features/ads/view/search_banner_ad.dart';
import 'package:anilist/features/search/model/search_filters.dart';
import 'package:anilist/features/search/view/widgets/filter_sheet.dart';
import 'package:anilist/features/search/viewmodel/search_viewmodel.dart';
import 'package:anilist/shared/widgets/app_chip.dart';
import 'package:anilist/shared/widgets/net_image.dart';
import 'package:anilist/shared/widgets/score_pill.dart';
import 'package:anilist/shared/widgets/section_header.dart';
import 'package:anilist/shared/widgets/state_views.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key, this.initialQuery = ''});

  final String initialQuery;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => SearchViewModel(ctx.read<AnimeRepository>()),
      child: _SearchView(initialQuery: initialQuery),
    );
  }
}

class _SearchView extends StatefulWidget {
  const _SearchView({required this.initialQuery});

  final String initialQuery;

  @override
  State<_SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<_SearchView> {
  static const Duration _debounceDelay = Duration(milliseconds: 350);

  late final TextEditingController _controller;
  final ScrollController _scrollController = ScrollController();
  Timer? _debounce;
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery);
    _hasText = widget.initialQuery.trim().isNotEmpty;
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final vm = context.read<SearchViewModel>();
      vm.bootstrap();
      final seed = widget.initialQuery.trim();
      if (seed.isNotEmpty) vm.searchNow(seed);
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 320) {
      // loadMore guards against duplicate requests and a missing next page.
      context.read<SearchViewModel>().loadMore();
    }
  }

  void _onQueryChanged(String value) {
    setState(() => _hasText = value.trim().isNotEmpty);
    _debounce?.cancel();
    final vm = context.read<SearchViewModel>();
    final next = value.trim();
    if (next.isEmpty) {
      vm.clear();
      return;
    }
    _debounce = Timer(_debounceDelay, () {
      if (mounted) vm.searchNow(next);
    });
  }

  void _submit(String value) {
    _debounce?.cancel();
    final next = value.trim();
    if (next.isEmpty) {
      context.read<SearchViewModel>().clear();
      return;
    }
    context.read<SearchViewModel>().searchNow(next);
  }

  void _useQuery(String value) {
    _debounce?.cancel();
    _controller.text = value;
    _controller.selection = TextSelection.collapsed(offset: value.length);
    setState(() => _hasText = true);
    context.read<SearchViewModel>().searchNow(value);
  }

  void _clearQuery() {
    _debounce?.cancel();
    _controller.clear();
    setState(() => _hasText = false);
    context.read<SearchViewModel>().clear();
  }

  Future<void> _openFilters() async {
    final vm = context.read<SearchViewModel>();
    FocusScope.of(context).unfocus();
    final picked = await FilterSheet.show(
      context,
      initial: vm.filters,
      total: vm.total,
      genres: vm.genres,
    );
    if (picked == null || !mounted) return;
    await vm.applyFilters(picked);
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SearchViewModel>();
    // Banner shows only once a search has succeeded with results, and stays
    // out of the way while the keyboard is open.
    final showBanner =
        !vm.isDiscovery &&
        !vm.loading &&
        vm.error == null &&
        vm.results.isNotEmpty &&
        MediaQuery.viewInsetsOf(context).bottom == 0;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
              child: Row(
                children: [
                  _CircleButton(icon: Icons.arrow_back_rounded, onTap: _goBack),
                  const SizedBox(width: 9),
                  Expanded(child: _searchField()),
                  const SizedBox(width: 9),
                  _FilterButton(
                    count: vm.filters.activeCount,
                    onTap: _openFilters,
                  ),
                ],
              ),
            ),
            Expanded(child: _body(vm)),
            SearchBannerAd(visible: showBanner),
          ],
        ),
      ),
    );
  }

  Widget _searchField() {
    return TextField(
      controller: _controller,
      autofocus: widget.initialQuery.trim().isEmpty,
      onChanged: _onQueryChanged,
      onSubmitted: _submit,
      textInputAction: TextInputAction.search,
      style: const TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w700,
        color: AppColors.ink,
      ),
      cursorColor: AppColors.primary,
      cursorWidth: 1.4,
      decoration: InputDecoration(
        hintText: context.tr('search_hint'),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 14,
        ),
        prefixIcon: const Icon(
          Icons.search_rounded,
          size: 18,
          color: AppColors.dim,
        ),
        prefixIconConstraints: const BoxConstraints(
          minWidth: 36,
          minHeight: 36,
        ),
        suffixIcon: _hasText
            ? IconButton(
                onPressed: _clearQuery,
                tooltip: context.tr('search_clear'),
                padding: EdgeInsets.zero,
                splashRadius: 16,
                constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                icon: const Icon(
                  Icons.close_rounded,
                  size: 16,
                  color: AppColors.dim,
                ),
              )
            : null,
        suffixIconConstraints: const BoxConstraints(
          minWidth: 34,
          minHeight: 34,
        ),
      ),
    );
  }

  Widget _body(SearchViewModel vm) {
    if (vm.isDiscovery) return _discovery(vm);

    // The quick filter chips are their own surface: keep them mounted while the
    // result list is loading, empty or failed, so the active filter can always
    // be removed.
    return Column(
      children: [
        _quickChips(vm),
        Expanded(child: _resultArea(vm)),
      ],
    );
  }

  Widget _resultArea(SearchViewModel vm) {
    if (vm.loading && vm.results.isEmpty) {
      return StateViews.loading(label: context.tr('state_searching'));
    }

    if (vm.error != null && vm.results.isEmpty) {
      return Center(child: StateViews.error(vm.error!, onRetry: vm.retry));
    }

    if (vm.results.isEmpty) {
      return Center(
        child: StateViews.empty(
          _emptyMessage(vm),
          icon: Icons.search_off_rounded,
        ),
      );
    }

    return _results(vm);
  }

  String _emptyMessage(SearchViewModel vm) {
    if (vm.query.isNotEmpty) {
      return context.tr('search_empty_query', namedArgs: {'query': vm.query});
    }
    return context.tr('search_empty_filters');
  }

  // Discovery ---------------------------------------------------------------

  Widget _discovery(SearchViewModel vm) {
    return CustomScrollView(
      controller: _scrollController,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        if (vm.recentQueries.isNotEmpty)
          SliverToBoxAdapter(child: _recentBlock(vm)),
        SliverToBoxAdapter(child: _trendingBlock(vm)),
        if (vm.genres.isNotEmpty) SliverToBoxAdapter(child: _genreBlock(vm)),
        const SliverToBoxAdapter(child: SizedBox(height: 110)),
      ],
    );
  }

  Widget _recentBlock(SearchViewModel vm) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(context.tr('search_recent')),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: vm.recentQueries
                .map(
                  (term) => AppChip(
                    term,
                    comfortable: true,
                    icon: Icons.history_rounded,
                    onTap: () => _useQuery(term),
                  ),
                )
                .toList(growable: false),
          ),
        ],
      ),
    );
  }

  Widget _trendingBlock(SearchViewModel vm) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(context.tr('search_trending')),
          const SizedBox(height: 6),
          if (vm.trendingLoading)
            StateViews.loading(label: context.tr('state_loading_popular'))
          else if (vm.trending.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: vm.discoveryError == null
                  ? Text(
                      context.tr('search_no_trending'),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.muted,
                      ),
                    )
                  : Row(
                      children: [
                        Expanded(
                          child: Text(
                            vm.discoveryError!,
                            style: const TextStyle(
                              fontSize: 11,
                              height: 1.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.muted,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: vm.retryDiscovery,
                          child: Text(
                            context.tr('action_retry'),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
            )
          else
            ...vm.trending.asMap().entries.map(
              (entry) => _TrendingRow(rank: entry.key + 1, anime: entry.value),
            ),
        ],
      ),
    );
  }

  Widget _genreBlock(SearchViewModel vm) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(context.tr('search_browse_genres')),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: vm.genres
                .map(
                  (genre) => AppChip(
                    genre.name,
                    comfortable: true,
                    onTap: () =>
                        context.push(AppRoutes.genre(genre.id, genre.name)),
                  ),
                )
                .toList(growable: false),
          ),
        ],
      ),
    );
  }

  // Results -----------------------------------------------------------------

  Widget _results(SearchViewModel vm) {
    final count = vm.total > 0 ? vm.total : vm.results.length;
    return CustomScrollView(
      controller: _scrollController,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 2),
            child: Text(
              context.tr(
                'search_results_count',
                namedArgs: {'count': '$count'},
              ),
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: AppColors.muted,
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
          sliver: SliverList.separated(
            itemCount: vm.results.length,
            separatorBuilder: (_, _) => const SizedBox(height: 6),
            itemBuilder: (context, index) =>
                _ResultRow(anime: vm.results[index]),
          ),
        ),
        SliverToBoxAdapter(child: _footer(vm)),
      ],
    );
  }

  Widget _quickChips(SearchViewModel vm) {
    final filters = vm.filters;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: Row(
        children: [
          AppChip(
            context.tr('search_all'),
            comfortable: true,
            active: !filters.isActive,
            onTap: () => vm.applyFilters(SearchFilters.none),
          ),
          const SizedBox(width: 7),
          AppChip(
            context.tr('search_tv'),
            comfortable: true,
            active: filters.type == 'tv',
            onTap: () => vm.applyFilters(
              filters.copyWith(type: filters.type == 'tv' ? null : 'tv'),
            ),
          ),
          const SizedBox(width: 7),
          AppChip(
            context.tr('search_movie'),
            comfortable: true,
            active: filters.type == 'movie',
            onTap: () => vm.applyFilters(
              filters.copyWith(type: filters.type == 'movie' ? null : 'movie'),
            ),
          ),
          const SizedBox(width: 7),
          AppChip(
            context.tr('search_airing'),
            comfortable: true,
            active: filters.status == 'airing',
            onTap: () => vm.applyFilters(
              filters.copyWith(
                status: filters.status == 'airing' ? null : 'airing',
              ),
            ),
          ),
          const SizedBox(width: 7),
          AppChip(
            '2026',
            comfortable: true,
            active: filters.year == 2026,
            onTap: () => vm.applyFilters(
              filters.copyWith(year: filters.year == 2026 ? null : 2026),
            ),
          ),
          const SizedBox(width: 7),
          AppChip(
            context.tr('search_sort_score'),
            comfortable: true,
            active: true,
            icon: Icons.swap_vert_rounded,
          ),
        ],
      ),
    );
  }

  Widget _footer(SearchViewModel vm) {
    if (vm.loadingMore) {
      return const Padding(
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
      );
    }
    if (vm.error != null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
        child: Center(
          child: TextButton.icon(
            onPressed: vm.retry,
            icon: const Icon(
              Icons.refresh_rounded,
              size: 15,
              color: AppColors.primary,
            ),
            label: Text(
              context.tr('state_failed_retry'),
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
          ),
        ),
      );
    }
    return const SizedBox(height: 110);
  }
}

class _TrendingRow extends StatelessWidget {
  const _TrendingRow({required this.rank, required this.anime});

  final int rank;
  final Anime anime;

  @override
  Widget build(BuildContext context) {
    final highlighted = rank <= 3;
    final meta = '${anime.type ?? 'TV'} · ${anime.year ?? '—'}';
    return GestureDetector(
      onTap: () => context.push(AppRoutes.anime(anime.id)),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          children: [
            SizedBox(
              width: 22,
              child: Text(
                '$rank',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  height: 1,
                  color: highlighted ? AppColors.primary : AppColors.dim,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    anime.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    meta,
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
            const SizedBox(width: 10),
            Icon(
              Icons.trending_up_rounded,
              size: 16,
              color: highlighted ? AppColors.primary : AppColors.dim,
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({required this.anime});

  final Anime anime;

  @override
  Widget build(BuildContext context) {
    final episodes = anime.episodes == null
        ? context.tr('label_ongoing')
        : '${anime.episodes} ep';
    final meta = '${anime.type ?? 'TV'} · ${anime.year ?? '—'} · $episodes';
    final genres = anime.genres.take(3).map((genre) => genre.name).join(' · ');
    return GestureDetector(
      onTap: () => context.push(AppRoutes.anime(anime.id)),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 58,
              height: 80,
              child: NetImage(anime.cover, radius: 11),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 2),
                  Text(
                    anime.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      if ((anime.score ?? 0) > 0) ...[
                        ScorePill(anime.score, compact: true),
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        child: Text(
                          meta,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (genres.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Text(
                      genres,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppColors.dim,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 6),
            const Padding(
              padding: EdgeInsets.only(top: 28),
              child: Icon(
                Icons.chevron_right_rounded,
                size: 18,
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
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(icon, size: 18, color: AppColors.ink),
      ),
    );
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({required this.count, this.onTap});

  final int count;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: AppColors.border),
            ),
            child: Icon(
              Icons.tune_rounded,
              size: 18,
              color: count > 0 ? AppColors.primary : AppColors.ink,
            ),
          ),
          if (count > 0)
            Positioned(
              right: -3,
              top: -4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                constraints: const BoxConstraints(minWidth: 16),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColors.bg, width: 1.5),
                ),
                alignment: Alignment.center,
                child: Text(
                  '$count',
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    height: 1.1,
                    color: Color(0xFF08100F),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
