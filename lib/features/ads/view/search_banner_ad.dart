import 'package:anilist/core/config/ads_config.dart';
import 'package:anilist/core/theme/app_theme.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

/// 320x50 AdMob banner pinned under the search results. It only requests an
/// ad once [visible] becomes true (a search has succeeded) and stays loaded
/// while the screen is open. Failures simply keep the slot hidden.
class SearchBannerAd extends StatefulWidget {
  const SearchBannerAd({super.key, required this.visible});

  final bool visible;

  @override
  State<SearchBannerAd> createState() => _SearchBannerAdState();
}

class _SearchBannerAdState extends State<SearchBannerAd> {
  BannerAd? _banner;
  bool _loaded = false;
  bool _requested = false;
  bool _disposed = false;

  @override
  void initState() {
    super.initState();
    if (widget.visible) _load();
  }

  @override
  void didUpdateWidget(covariant SearchBannerAd oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.visible && !_requested) _load();
  }

  void _load() {
    _requested = true;
    final banner = BannerAd(
      adUnitId: AdsConfig.bannerUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (_disposed || !mounted || ad is! BannerAd) {
            ad.dispose();
            return;
          }
          setState(() {
            _banner = ad;
            _loaded = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          if (identical(_banner, ad)) _banner = null;
          ad.dispose();
        },
      ),
    );
    _banner = banner;
    banner.load();
  }

  @override
  void dispose() {
    _disposed = true;
    _banner?.dispose();
    _banner = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _banner;
    if (!widget.visible || !_loaded || ad == null) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.bg,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 4),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Center(
            child: SizedBox(
              width: ad.size.width.toDouble(),
              height: ad.size.height.toDouble(),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AdWidget(ad: ad),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
