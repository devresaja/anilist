import 'package:anilist/core/env/env.dart';

/// AdMob identifiers for the app-open ad.
///
/// The 2-hour spacing is a frequency cap on the ad unit in the AdMob console
/// ("open_app", 1 impression per user per 2 hours). When the cap is reached
/// Play just serves no ad, so the app does not keep a local timer.
abstract final class AdsConfig {
  /// Google's demo app-open unit; dev builds never send production traffic.
  static const String _testAppOpenUnitId =
      'ca-app-pub-3940256099942544/9257395921';

  /// Production unit "open_app" under app
  /// ca-app-pub-9565586507543690~7361292992.
  static const String _prodAppOpenUnitId =
      'ca-app-pub-9565586507543690/4297184293';

  static String get appOpenUnitId =>
      Env.isProd ? _prodAppOpenUnitId : _testAppOpenUnitId;

  /// Google's demo 320x50 banner; dev builds never send production traffic.
  static const String _testBannerUnitId =
      'ca-app-pub-3940256099942544/6300978111';

  /// Existing production banner unit from the app's AdMob account.
  static const String _prodBannerUnitId =
      'ca-app-pub-9565586507543690/3440151201';

  static String get bannerUnitId =>
      Env.isProd ? _prodBannerUnitId : _testBannerUnitId;
}
