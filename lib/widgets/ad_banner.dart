import 'package:material_ui/material_ui.dart';
import 'dart:io' show Platform;

import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../core/config/ad_config.dart';

/// Bottom banner. Renders nothing when no ad unit id is configured
/// (release build without keys) or when the user has Pro.
class AdBanner extends StatefulWidget {
  const AdBanner({super.key, required this.isPro});

  final bool isPro;

  @override
  State<AdBanner> createState() => _AdBannerState();
}

class _AdBannerState extends State<AdBanner> {
  BannerAd? _ad;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    // Skip ads in widget tests: the platform channel is not available.
    if (Platform.environment.containsKey('FLUTTER_TEST')) return;
    if (!widget.isPro && AdConfig.hasBanner) {
      _loadWhenReady();
    }
  }

  Future<void> _loadWhenReady() async {
    await AdConfig.adsInitDone;
    if (!mounted || _ad != null) return;
    if (!AdConfig.adsReady.value || widget.isPro) return;
    _ad = BannerAd(
      adUnitId: AdConfig.bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(nonPersonalizedAds: true),
      listener: BannerAdListener(
        onAdLoaded: (_) => setState(() => _loaded = true),
        onAdFailedToLoad: (ad, _) => ad.dispose(),
      ),
    );
    _ad!.load().onError((_, _) {});
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    if (widget.isPro || ad == null || !_loaded) {
      return const SizedBox.shrink();
    }
    return SizedBox(
      width: ad.size.width.toDouble(),
      height: ad.size.height.toDouble(),
      child: AdWidget(ad: ad),
    );
  }
}
