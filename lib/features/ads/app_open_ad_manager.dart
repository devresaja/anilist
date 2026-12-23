import 'dart:async';

import 'package:anilist/core/config/ads_config.dart';
import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Shows a Google AdMob app-open ad whenever the app comes to the foreground
/// and an ad is ready. Spacing (once per 2 hours per user) is handled by the
/// AdMob frequency cap on the ad unit; when the cap is hit Play returns no
/// ad and the app simply carries on. Every failure is swallowed so ads can
/// never block or crash the app.
class AppOpenAdManager with WidgetsBindingObserver {
  static const _maxAge = Duration(hours: 4);

  AppOpenAd? _ad;
  DateTime? _loadedAt;
  bool _loading = false;
  bool _showing = false;
  bool _foreground = true;
  bool _started = false;
  bool _disposed = false;

  /// Call once after the first frame.
  Future<void> start() async {
    if (_started || _disposed) return;
    _started = true;
    WidgetsBinding.instance.addObserver(this);
    try {
      await MobileAds.instance.initialize();
    } catch (_) {
      // No Play Services, tests, etc.: ads are optional.
    }
    if (_disposed) return;
    if (_foreground) unawaited(_load());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_disposed) return;
    if (state == AppLifecycleState.resumed) {
      _foreground = true;
      if (_ad != null) {
        _showIfReady();
      } else {
        unawaited(_load());
      }
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      _foreground = false;
    }
  }

  Future<void> _load() async {
    if (_disposed || _loading || _ad != null) return;
    _loading = true;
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
              onAdFailedToShowFullScreenContent: (ad, error) => _release(ad),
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
    if (ad == null || _showing || !_foreground || _disposed) return;
    final loadedAt = _loadedAt;
    if (loadedAt == null || DateTime.now().difference(loadedAt) > _maxAge) {
      // App open ads expire four hours after loading.
      _ad = null;
      _loadedAt = null;
      ad.dispose();
      unawaited(_load());
      return;
    }
    _showing = true;
    unawaited(
      ad.show().catchError((Object _) {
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
  }

  void dispose() {
    _disposed = true;
    if (_started) WidgetsBinding.instance.removeObserver(this);
    _ad?.dispose();
    _ad = null;
  }
}
