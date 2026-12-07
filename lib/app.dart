import 'package:anilist/core/config/app_info.dart';
import 'package:anilist/core/router/app_router.dart';
import 'package:anilist/core/theme/app_theme.dart';
import 'package:anilist/data/repositories/anime_repository.dart';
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

class _AnilistAppState extends State<AnilistApp> {
  late final GoRouter _router = buildRouter();

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AnimeRepository>(create: (_) => AnimeRepository()),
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
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.noScaling),
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );
  }
}
