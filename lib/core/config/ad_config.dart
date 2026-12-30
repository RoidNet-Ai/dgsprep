import 'package:flutter/foundation.dart';

import 'dart:async';

/// AdMob configuration. Real unit ids come from dart-define at build time:
///   --dart-define=ADMOB_BANNER_ANDROID=ca-app-pub-xxx/yyy
///   --dart-define=ADMOB_BANNER_IOS=ca-app-pub-xxx/yyy
/// (same pattern for INTERSTITIAL, APPOPEN, REWARDED and NATIVE).
///
/// Empty-unit guard (Omar Work audit): an empty dart-define disables that
/// format fail-closed (no test-id fallback, no crash), but never silently:
/// the first access logs the missing define name, a debug assert logs it
/// too, and [missingDefineNames] lists every missing define for this
/// platform so CI/QA can see exactly what a release build lacked.
class AdConfig {
  AdConfig._();

  /// QA-only switch passed by the test-ads CI build
  /// (--dart-define=TEST_ADS=true). It only relaxes caps/demo UI in
  /// fullscreen_ads; it never selects test unit ids (getters below read
  /// only the real dart-define ids). Never set in production builds.
  static const bool testAds =
      bool.fromEnvironment('TEST_ADS', defaultValue: false);

  static const String _bannerAndroidRelease =
      String.fromEnvironment('ADMOB_BANNER_ANDROID', defaultValue: '');
  static const String _bannerIosRelease =
      String.fromEnvironment('ADMOB_BANNER_IOS', defaultValue: '');

  static bool get _isIos => defaultTargetPlatform == TargetPlatform.iOS;

  static final Set<String> _loggedMissing = <String>{};

  /// Fail-closed empty-unit check: returns [unitId] unchanged; when empty,
  /// logs the missing [defineName] once (plus a debug assert log) and the
  /// caller disables the format. Release never crashes and never falls
  /// back to a test id.
  static String _checked(String format, String unitId, String defineName) {
    if (unitId.isNotEmpty) return unitId;
    final message =
        'AdConfig: $format ad unit is empty (missing --dart-define='
        '$defineName); format disabled fail-closed, no test fallback.';
    if (_loggedMissing.add(format)) {
      debugPrint(message);
      assert(() {
        debugPrint('$message (debug assert: fix the build defines)');
        return true;
      }());
    }
    return unitId;
  }

  /// Dart-define names missing (empty) for this platform, in format order.
  static List<String> get missingDefineNames => <String>[
        if (bannerAdUnitId.isEmpty)
          _isIos ? 'ADMOB_BANNER_IOS' : 'ADMOB_BANNER_ANDROID',
        if (interstitialAdUnitId.isEmpty)
          _isIos ? 'ADMOB_INTERSTITIAL_IOS' : 'ADMOB_INTERSTITIAL_ANDROID',
        if (appOpenAdUnitId.isEmpty)
          _isIos ? 'ADMOB_APPOPEN_IOS' : 'ADMOB_APPOPEN_ANDROID',
        if (rewardedAdUnitId.isEmpty)
          _isIos ? 'ADMOB_REWARDED_IOS' : 'ADMOB_REWARDED_ANDROID',
        if (nativeAdUnitId.isEmpty)
          _isIos ? 'ADMOB_NATIVE_IOS' : 'ADMOB_NATIVE_ANDROID',
      ];

  /// Logs every missing define once; safe in release (no crash).
  static void logMissingUnits() {
    final missing = missingDefineNames;
    if (missing.isNotEmpty) {
      debugPrint(
        'AdConfig: missing ad unit define(s): ${missing.join(', ')}; '
        'those formats are disabled fail-closed.',
      );
    }
  }

  static String get bannerAdUnitId => _checked(
        'banner',
        _isIos ? _bannerIosRelease : _bannerAndroidRelease,
        _isIos ? 'ADMOB_BANNER_IOS' : 'ADMOB_BANNER_ANDROID',
      );

  static bool get hasBanner => bannerAdUnitId.isNotEmpty;

  // Interstitial, app open and rewarded: real ids from CI secrets via
  // dart-define; an empty release id disables the format (logged above).
  static const String _interAndroidRelease =
      String.fromEnvironment('ADMOB_INTERSTITIAL_ANDROID', defaultValue: '');
  static const String _interIosRelease =
      String.fromEnvironment('ADMOB_INTERSTITIAL_IOS', defaultValue: '');
  static const String _appopenAndroidRelease =
      String.fromEnvironment('ADMOB_APPOPEN_ANDROID', defaultValue: '');
  static const String _appopenIosRelease =
      String.fromEnvironment('ADMOB_APPOPEN_IOS', defaultValue: '');
  static const String _rewardedAndroidRelease =
      String.fromEnvironment('ADMOB_REWARDED_ANDROID', defaultValue: '');
  static const String _rewardedIosRelease =
      String.fromEnvironment('ADMOB_REWARDED_IOS', defaultValue: '');

  static String get interstitialAdUnitId => _checked(
        'interstitial',
        _isIos ? _interIosRelease : _interAndroidRelease,
        _isIos ? 'ADMOB_INTERSTITIAL_IOS' : 'ADMOB_INTERSTITIAL_ANDROID',
      );
  static String get appOpenAdUnitId => _checked(
        'appOpen',
        _isIos ? _appopenIosRelease : _appopenAndroidRelease,
        _isIos ? 'ADMOB_APPOPEN_IOS' : 'ADMOB_APPOPEN_ANDROID',
      );
  static String get rewardedAdUnitId => _checked(
        'rewarded',
        _isIos ? _rewardedIosRelease : _rewardedAndroidRelease,
        _isIos ? 'ADMOB_REWARDED_IOS' : 'ADMOB_REWARDED_ANDROID',
      );

  static bool get hasInterstitial => interstitialAdUnitId.isNotEmpty;
  static bool get hasAppOpen => appOpenAdUnitId.isNotEmpty;
  static bool get hasRewarded => rewardedAdUnitId.isNotEmpty;

  /// Set once MobileAds.initialize() completes (with consent). Every ad
  /// widget must wait for this before loading.
  static final ValueNotifier<bool> adsReady = ValueNotifier(false);

  /// Completes when the init attempt finished (ready or not).
  static Future<void> adsInitDone = Future.value();

  static const bool tagForChildDirectedTreatment = false;
  static const String maxAdContentRating = 'PG';

  // Native (quiz page, below the options): real ids from CI secrets via
  // dart-define; empty = format off (logged, never silent).
  static const String _prodNativeAndroid =
      String.fromEnvironment('ADMOB_NATIVE_ANDROID');
  static const String _prodNativeIos =
      String.fromEnvironment('ADMOB_NATIVE_IOS');

  static String get nativeAdUnitId => _checked(
        'native',
        _isIos ? _prodNativeIos : _prodNativeAndroid,
        _isIos ? 'ADMOB_NATIVE_IOS' : 'ADMOB_NATIVE_ANDROID',
      );

  static bool get hasNative => nativeAdUnitId.isNotEmpty;

  /// True only when a real unit id is configured for this build.
  /// No test id is ever used as a fallback: without a real unit the app
  /// shows no ads at all.
  static bool get isConfigured =>
      _bannerAndroidRelease.isNotEmpty || _bannerIosRelease.isNotEmpty;
}
