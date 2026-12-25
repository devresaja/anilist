import 'dart:async';

import 'package:anilist/core/config/ads_config.dart';
import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Shows a Google AdMob app-open ad when the app comes to the foreground and
/// an ad is ready within [_showWindow], so a slow load never pops up mid-use.
/// An ad that finishes loading later stays ready for the next resume.
/// Spacing (once per 2 hours per user) is handled by the AdMob frequency cap
/// on the ad unit; when the cap is hit Play returns no ad and the app simply
/// carries on. Every failure is swallowed so ads can never block or crash the
/// app.
class AppOpenAdManager with WidgetsBindingObserver {
  static const _maxAge = Duration(hours: 4);
  static const _showWindow = Duration(seconds: 4);

  static Future<void>? _mobileAdsReady;

  /// Starts the Mobile Ads SDK without delaying app startup. Call as early as
  /// possible (e.g. from `main`) so the first app-open ad can load sooner.
  static Future<void> warmUp() => _mobileAdsReady ??= _initializeMobileAds();

  static Future<void> _initializeMobileAds() async {
    try {
      await MobileAds.instance.initialize();
    } catch (_) {
      // No Play Services, tests, etc.: ads are optional.
    }
  }

  AppOpenAd? _ad;
  DateTime? _loadedAt;
  DateTime? _foregroundAt;
  bool _loading = false;
  bool _showing = false;
  bool _shownThisForeground = false;
  bool _returningFromAd = false;
  bool _foreground = true;
  bool _started = false;
  bool _disposed = false;

  /// Call once after the first frame.
  Future<void> start() async {
    if (_started || _disposed) return;
    _started = true;
    WidgetsBinding.instance.addObserver(this);
    if (_foreground) _foregroundAt ??= DateTime.now();
    await warmUp();
    if (_disposed) return;
    if (_foreground) unawaited(_load());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_disposed) return;
    if (state == AppLifecycleState.resumed) {
      _foreground = true;
      if (_returningFromAd) {
        // Returning from our own full-screen ad is the same foreground
        // session; do not open a fresh show window.
        _returningFromAd = false;
        return;
      }
      _foregroundAt = DateTime.now();
      _shownThisForeground = false;
      if (_ad != null) {
        _showIfReady();
      } else {
        unawaited(_load());
      }
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      _foreground = false;
      _foregroundAt = null;
    }
  }

  Future<void> _load() async {
    if (_disposed || _loading || _ad != null) return;
    _loading = true;
    await warmUp();
    if (_disposed) {
      _loading = false;
      return;
    }
    try {
      await AppOpenAd.load(
        adUnitId: AdsConfig.appOpenUnitId,
        request: const AdRequest(),
        adLoadCallback: AppOpenAdLoadCallback(
          onAdLoaded: (ad) {
            _loading = false;
            if (_disposed) {
              ad.dispose();
              return;
            }
            _ad = ad;
            _loadedAt = DateTime.now();
            ad.fullScreenContentCallback = FullScreenContentCallback<AppOpenAd>(
              onAdDismissedFullScreenContent: _release,
              onAdFailedToShowFullScreenContent: (ad, error) {
                _returningFromAd = false;
                _release(ad);
              },
            );
            _showIfReady();
          },
          onAdFailedToLoad: (error) {
            _loading = false;
          },
        ),
      );
    } catch (_) {
      _loading = false;
    }
  }

  void _showIfReady() {
    final ad = _ad;
    final foregroundAt = _foregroundAt;
    if (ad == null ||
        _showing ||
        _shownThisForeground ||
        !_foreground ||
        _disposed ||
        foregroundAt == null) {
      return;
    }
    if (DateTime.now().difference(foregroundAt) >= _showWindow) {
      // Too late in this foreground session: keep the ad for the next resume.
      return;
    }
    final loadedAt = _loadedAt;
    if (loadedAt == null || DateTime.now().difference(loadedAt) > _maxAge) {
      // App open ads expire four hours after loading.
      _ad = null;
      _loadedAt = null;
      ad.dispose();
      unawaited(_load());
      return;
    }
    _shownThisForeground = true;
    _showing = true;
    _returningFromAd = true;
    unawaited(
      ad.show().catchError((Object _) {
        _returningFromAd = false;
        _release(ad);
      }),
    );
  }

  void _release(AppOpenAd ad) {
    _showing = false;
    if (_ad != ad) return;
    _ad = null;
    _loadedAt = null;
    ad.dispose();
    // Preload the next ad so the next resume can show it immediately.
    if (!_disposed) unawaited(_load());
  }

  void dispose() {
    _disposed = true;
    if (_started) WidgetsBinding.instance.removeObserver(this);
    _ad?.dispose();
    _ad = null;
  }
}
