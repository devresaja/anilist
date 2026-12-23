import 'package:anilist/core/theme/app_theme.dart';
import 'package:anilist/features/catalog/view/catalog_screen.dart';
import 'package:anilist/features/detail/view/detail_screen.dart';
import 'package:anilist/features/episode/view/episode_detail_screen.dart';
import 'package:anilist/features/explore/view/explore_screen.dart';
import 'package:anilist/features/genre/view/genre_screen.dart';
import 'package:anilist/features/home/view/home_screen.dart';
import 'package:anilist/features/manga/view/manga_detail_screen.dart';
import 'package:anilist/features/schedule/view/schedule_screen.dart';
import 'package:anilist/features/search/view/search_screen.dart';
import 'package:anilist/features/settings/view/settings_screen.dart';
import 'package:anilist/features/update/view/update_banner.dart';
import 'package:anilist/shared/widgets/app_bottom_nav.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

class AppRoutes {
  AppRoutes._();
  static const home = '/home';
  static const explore = '/explore';
  static const schedule = '/schedule';
  static const settings = '/settings';
  static const search = '/search';
  static const catalog = '/list';
  static String anime(int id) => '/anime/$id';
  static String manga(int id) => '/manga/$id';
  static String genre(int id, String name) =>
      '/genre/$id?name=${Uri.encodeComponent(name)}';

  /// Paged grid for every "Lihat semua" / ranking shortcut. The query string
  /// keeps the route stateless, so a deep link rebuilds the same list.
  static String catalogList({
    required String title,
    String? subtitle,
    bool ranking = false,
    String orderBy = 'members',
    List<int>? genres,
    String? query,
  }) {
    final params = <String, String>{'title': title};
    if (subtitle != null && subtitle.isNotEmpty) params['subtitle'] = subtitle;
    if (ranking) params['rank'] = '1';
    if (!ranking && orderBy != 'members') params['order'] = orderBy;
    if (genres != null && genres.isNotEmpty) {
      params['genres'] = genres.join(',');
    }
    if (query != null && query.isNotEmpty) params['q'] = query;
    return Uri(path: catalog, queryParameters: params).toString();
  }

  /// Anime title and cover travel in the query string so the episode screen can
  /// paint its header instantly (and still work as a deep link).
  static String episode(
    int animeId,
    int number, {
    String? animeTitle,
    String? cover,
  }) {
    final params = <String, String>{
      if (animeTitle != null && animeTitle.isNotEmpty) 'title': animeTitle,
      if (cover != null && cover.isNotEmpty) 'cover': cover,
    };
    return Uri(
      path: '/anime/$animeId/episode/$number',
      queryParameters: params.isEmpty ? null : params,
    ).toString();
  }
}

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
final _homeNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'home');
final _exploreNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'explore');
final _scheduleNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'schedule');
final _settingsNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'settings');

GoRouter buildRouter() {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.home,
    debugLogDiagnostics: false,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            _AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            navigatorKey: _homeNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _exploreNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.explore,
                builder: (context, state) => const ExploreScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _scheduleNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.schedule,
                builder: (context, state) => const ScheduleScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _settingsNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/anime/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => DetailScreen(
          animeId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
      GoRoute(
        path: '/anime/:id/episode/:episode',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => EpisodeDetailScreen(
          animeId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
          episode: int.tryParse(state.pathParameters['episode'] ?? '') ?? 0,
          animeTitle: state.uri.queryParameters['title'],
          cover: state.uri.queryParameters['cover'],
        ),
      ),
      GoRoute(
        path: '/manga/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => MangaDetailScreen(
          mangaId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
      GoRoute(
        path: AppRoutes.catalog,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final params = state.uri.queryParameters;
          final genres = (params['genres'] ?? '')
              .split(',')
              .map(int.tryParse)
              .whereType<int>()
              .toList(growable: false);
          return CatalogScreen(
            title: params['title'] ?? context.tr('catalog_title'),
            subtitle: params['subtitle'],
            ranking: params['rank'] == '1',
            orderBy: params['order'] ?? 'members',
            genres: genres.isEmpty ? null : genres,
            query: params['q'],
          );
        },
      ),
      GoRoute(
        path: '/search',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            SearchScreen(initialQuery: state.uri.queryParameters['q'] ?? ''),
      ),
      GoRoute(
        path: '/genre/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => GenreScreen(
          genreId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
          genreName: state.uri.queryParameters['name'] ?? 'Genre',
        ),
      ),
    ],
  );
}

class _AppShell extends StatelessWidget {
  const _AppShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      extendBody: true,
      body: Stack(
        children: [
          navigationShell,
          Positioned(
            left: 16,
            right: 16,
            bottom: AppLayout.bottomNavInset(context) + 10,
            child: const AppUpdateBanner(),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        index: navigationShell.currentIndex,
        onSelect: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
      ),
    );
  }
}
