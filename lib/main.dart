import 'dart:async';

import 'package:anilist/app.dart';
import 'package:anilist/core/config/app_info.dart';
import 'package:anilist/features/ads/app_open_ad_manager.dart';
import 'package:anilist/firebase_options.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Warm up Mobile Ads in parallel with the rest of startup; never block it.
  unawaited(AppOpenAdManager.warmUp());

  // Firebase stays only for crash reports; auth and Firestore are gone.
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await AppInfo.init();

  FirebaseCrashlytics.instance.setCustomKey('app_version', AppInfo.version);
  FlutterError.onError = (details) {
    FirebaseCrashlytics.instance.recordFlutterFatalError(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

  await EasyLocalization.ensureInitialized();

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('id')],
      path: 'assets/i18n',
      fallbackLocale: const Locale('en'),
      saveLocale: true,
      useOnlyLangCode: true,
      child: const AnilistApp(),
    ),
  );
}
