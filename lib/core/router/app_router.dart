import 'package:anilist/core/theme/app_theme.dart';
import 'package:anilist/features/detail/view/detail_screen.dart';
import 'package:anilist/features/explore/view/explore_screen.dart';
import 'package:anilist/features/genre/view/genre_screen.dart';
import 'package:anilist/features/home/view/home_screen.dart';
import 'package:anilist/features/schedule/view/schedule_screen.dart';
import 'package:anilist/features/search/view/search_screen.dart';
import 'package:anilist/features/settings/view/settings_screen.dart';
import 'package:anilist/shared/widgets/app_bottom_nav.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

class AppRoutes {
  AppRoutes._();
  static const home = '/home';
  static const explore = '/explore';
  static const schedule = '/schedule';
  static const settings = '/settings';
  static const search = '/search';
  static String anime(int id) => '/anime/$id';
  static String genre(int id, String name) =>
      '/genre/$id?name=${Uri.encodeComponent(name)}';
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
      body: navigationShell,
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
