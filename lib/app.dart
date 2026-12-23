import 'package:anilist/core/config/app_info.dart';
import 'package:anilist/core/router/app_router.dart';
import 'package:anilist/core/theme/app_theme.dart';
import 'package:anilist/data/repositories/anime_repository.dart';
import 'package:anilist/features/ads/app_open_ad_manager.dart';
import 'package:anilist/features/update/viewmodel/app_update_controller.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class AnilistApp extends StatefulWidget {
  const AnilistApp({super.key});

  @override
  State<AnilistApp> createState() => _AnilistAppState();
}

class _AnilistAppState extends State<AnilistApp> with WidgetsBindingObserver {
  late final GoRouter _router = buildRouter();
  final AppUpdateController _update = AppUpdateController();
  final AppOpenAdManager _appOpenAds = AppOpenAdManager();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _update.check();
      _appOpenAds.start();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _update.check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _update.dispose();
    _appOpenAds.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AnimeRepository>(create: (_) => AnimeRepository()),
        ChangeNotifierProvider<AppUpdateController>.value(value: _update),
      ],
      child: MaterialApp.router(
        title: AppInfo.appName,
        debugShowCheckedModeBanner: kDebugMode,
        theme: AppTheme.dark,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.dark,
        routerConfig: _router,
        localizationsDelegates: [
          ...context.localizationDelegates,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: context.supportedLocales,
        locale: context.locale,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.noScaling),
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );
  }
}
