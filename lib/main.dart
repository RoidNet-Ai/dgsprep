import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/config/ad_config.dart';
import 'core/services/pro_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ProService.init();
  if (!kIsWeb) unawaited(_startAds());
  runApp(const LetPrepApp());
}

/// UMP consent, then the ads SDK. Fail-open: any error leaves ads disabled
/// rather than crashing startup. Ad widgets must wait for AdConfig.adsReady
/// before loading - requesting an ad before SDK init can crash or ANR.
Future<void> _startAds() async {
  final completer = Completer<void>();
  ConsentInformation.instance.requestConsentInfoUpdate(
    ConsentRequestParameters(),
    () async {
      await ConsentForm.loadAndShowConsentFormIfRequired((_) {});
      if (await ConsentInformation.instance.canRequestAds()) {
        await MobileAds.instance.initialize();
        AdConfig.adsReady.value = true;
      }
      completer.complete();
    },
    (_) async {
      // Consent request failed: still try to serve (per app policy).
      try {
        if (await ConsentInformation.instance.canRequestAds()) {
          await MobileAds.instance.initialize();
          AdConfig.adsReady.value = true;
        }
      } catch (_) {}
      completer.complete();
    },
  );
  AdConfig.adsInitDone = completer.future;
}
