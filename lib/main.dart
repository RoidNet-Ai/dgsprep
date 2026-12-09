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
  ErrorWidget.builder = (details) => _BuildErrorCard(details);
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

/// Replaces Flutter's grey box so a build failure shows its own cause and the
/// first frames of the stack instead of hiding the exception behind a blank
/// screen. Shipped on purpose: it turns the next grey screen into a report.
class _BuildErrorCard extends StatelessWidget {
  const _BuildErrorCard(this.details);
  final FlutterErrorDetails details;

  @override
  Widget build(BuildContext context) {
    final stack = details.stack?.toString().split('\n').take(6).join('\n') ?? '';
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        color: const Color(0xFFFDF3E7),
        alignment: Alignment.topLeft,
        padding: const EdgeInsets.fromLTRB(14, 40, 14, 14),
        child: SingleChildScrollView(
          child: Text(
            'Build error\n\n${details.exceptionAsString()}\n\n$stack',
            style: const TextStyle(
              fontSize: 12,
              height: 1.35,
              color: Color(0xFF7A1F1F),
            ),
          ),
        ),
      ),
    );
  }
}
