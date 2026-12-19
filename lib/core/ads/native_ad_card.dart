import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/strings.dart';
import '../config/ad_config.dart';
import '../services/pro_service.dart';

/// Quiz-area native ad, placed below the answer options: clearly labeled
/// "Ad", in its own block so it can never be mistaken for an answer button,
/// with fixed height so it never shifts the options, and hidden for Pro.
class NativeAdCard extends StatefulWidget {
  const NativeAdCard({super.key});

  @override
  State<NativeAdCard> createState() => _NativeAdCardState();
}

class _NativeAdCardState extends State<NativeAdCard> {
  NativeAd? _ad;
  bool _loaded = false;

  static final bool _isTest =
      kIsWeb || Platform.environment.containsKey('FLUTTER_TEST');

  @override
  void initState() {
    super.initState();
    if (_isTest || ProService.proNotifier.value || !AdConfig.hasNative) {
      return;
    }
    _loadWhenReady();
  }

  /// Never request an ad before the SDK is initialized with consent.
  Future<void> _loadWhenReady() async {
    await AdConfig.adsInitDone;
    if (!mounted || _ad != null) return;
    if (!AdConfig.adsReady.value || ProService.proNotifier.value) return;
    _ad = NativeAd(
      adUnitId: AdConfig.nativeAdUnitId,
      listener: NativeAdListener(
        onAdLoaded: (ad) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          _ad = null;
        },
      ),
      request: const AdRequest(nonPersonalizedAds: true),
      nativeTemplateStyle: NativeTemplateStyle(
        templateType: TemplateType.small,
      ),
    )..load();
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (ProService.proNotifier.value) return const SizedBox.shrink();
    final ad = _ad;
    if (!_loaded || ad == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            S.t('adLabel'),
            style: TextStyle(
              fontSize: 11,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(height: 100, child: AdWidget(ad: ad)),
        ],
      ),
    );
  }
}
