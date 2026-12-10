import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/ads/fullscreen_ads.dart';
import 'core/config/ad_config.dart';
import 'core/services/pro_service.dart';
import 'l10n/locale_choice.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ProService.init();
  if (!kIsWeb) unawaited(_startAds());
  ErrorWidget.builder = (details) => _BuildErrorCard(details);
  runApp(LetPrepApp(initialLocale: await startingLocale()));
}

/// UMP consent, then the ads SDK. Fail-open: any error leaves ads disabled
/// rather than crashing startup. Ad widgets must wait for AdConfig.adsReady
/// before loading - requesting an ad before SDK init can crash or ANR.
Future<void> _startAds() async {
  final consentDone = Completer<void>();
  void finishConsent() {
    if (!consentDone.isCompleted) consentDone.complete();
  }

  final allDone = Completer<void>();
  AdConfig.adsInitDone = allDone.future;

  ConsentInformation.instance.requestConsentInfoUpdate(
    ConsentRequestParameters(),
    () async {
      await ConsentForm.loadAndShowConsentFormIfRequired((_) {});
      finishConsent();
    },
    (_) {
      // Consent request failed: still try to serve (per app policy).
      finishConsent();
    },
  );
  await consentDone.future.timeout(
    const Duration(seconds: 25),
    onTimeout: finishConsent,
  );
  await _initAds(0);
  if (!allDone.isCompleted) allDone.complete();
}

/// Consent can come back false on the first check (the UMP state is not ready
/// yet on a cold start) and a failed SDK init is usually transient. Either one
/// used to end ad loading for the whole session, so re-check canRequestAds()
/// and retry initialize with backoff; only a successful initialize sets
/// adsReady, so a failed attempt never latches a "done" flag.
Future<void> _initAds(int attempt) async {
  if (AdConfig.adsReady.value) return;
  var allowed = false;
  try {
    allowed = await ConsentInformation.instance.canRequestAds();
  } catch (_) {
    // Treat an SDK error as "not yet": the retry below covers it.
  }
  if (!allowed) {
    if (attempt < 4) {
      await Future<void>.delayed(Duration(seconds: 3 * (attempt + 1)));
      return _initAds(attempt + 1);
    }
    debugPrint('Ads: consent not granted after ${attempt + 1} checks');
    return;
  }
  try {
    await MobileAds.instance.initialize();
    AdConfig.adsReady.value = true;
    FullScreenAds.start();
  } catch (e) {
    debugPrint('MobileAds init failed: $e');
    if (attempt < 4) {
      await Future<void>.delayed(Duration(seconds: 3 * (attempt + 1)));
      return _initAds(attempt + 1);
    }
  }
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
