import 'package:flutter/foundation.dart';

import 'dart:async';

/// AdMob configuration. Debug/profile builds use Google's official test unit
/// ids. Release builds read real unit ids from dart-define; when a release id
/// is empty, no ad is shown for that format.
///   --dart-define=ADMOB_BANNER_ANDROID=ca-app-pub-xxx/yyy
///   --dart-define=ADMOB_BANNER_IOS=ca-app-pub-xxx/yyy
class AdConfig {
  AdConfig._();

  /// QA-only switch passed by the test-ads CI build
  /// (--dart-define=TEST_ADS=true). Every format then uses Google's official
  /// test units and caps are relaxed so each format can be verified on
  /// demand. Never set in production builds.
  static const bool testAds =
      bool.fromEnvironment('TEST_ADS', defaultValue: false);

  static const String _bannerAndroidRelease =
      String.fromEnvironment('ADMOB_BANNER_ANDROID', defaultValue: '');
  static const String _bannerIosRelease =
      String.fromEnvironment('ADMOB_BANNER_IOS', defaultValue: '');

  static const String _bannerAndroidTest =
      'ca-app-pub-3940256099942544/6300978111';
  static const String _bannerIosTest = 'ca-app-pub-3940256099942544/2934735716';

  static bool get _isIos => defaultTargetPlatform == TargetPlatform.iOS;

  static String get bannerAdUnitId => (kReleaseMode && !testAds)
      ? (_isIos ? _bannerIosRelease : _bannerAndroidRelease)
      : (_isIos ? _bannerIosTest : _bannerAndroidTest);

  static bool get hasBanner => bannerAdUnitId.isNotEmpty;


  // Interstitial, app open and rewarded. Same keyless pattern: real ids come
  // from CI secrets via dart-define; debug builds use Google's test units;
  // an empty release id disables the format entirely.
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

  static const String _interAndroidTest =
      'ca-app-pub-3940256099942544/1033173712';
  static const String _interIosTest = 'ca-app-pub-3940256099942544/4411468910';
  static const String _appopenAndroidTest =
      'ca-app-pub-3940256099942544/9257395921';
  static const String _appopenIosTest =
      'ca-app-pub-3940256099942544/5575463023';
  static const String _rewardedAndroidTest =
      'ca-app-pub-3940256099942544/5224354917';
  static const String _rewardedIosTest =
      'ca-app-pub-3940256099942544/1712485313';

  static String get interstitialAdUnitId => (kReleaseMode && !testAds)
      ? (_isIos ? _interIosRelease : _interAndroidRelease)
      : (_isIos ? _interIosTest : _interAndroidTest);
  static String get appOpenAdUnitId => (kReleaseMode && !testAds)
      ? (_isIos ? _appopenIosRelease : _appopenAndroidRelease)
      : (_isIos ? _appopenIosTest : _appopenAndroidTest);
  static String get rewardedAdUnitId => (kReleaseMode && !testAds)
      ? (_isIos ? _rewardedIosRelease : _rewardedAndroidRelease)
      : (_isIos ? _rewardedIosTest : _rewardedAndroidTest);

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
  // dart-define; debug builds use Google's test units; empty = format off.
  static const String _prodNativeAndroid =
      String.fromEnvironment('ADMOB_NATIVE_ANDROID');
  static const String _prodNativeIos =
      String.fromEnvironment('ADMOB_NATIVE_IOS');

  static const String _testNativeAndroid =
      'ca-app-pub-3940256099942544/2247696110';
  static const String _testNativeIos = 'ca-app-pub-3940256099942544/3986624511';

  static String get nativeAdUnitId {
    if (_isIos) {
      return _prodNativeIos.isNotEmpty ? _prodNativeIos : _testNativeIos;
    }
    return _prodNativeAndroid.isNotEmpty
        ? _prodNativeAndroid
        : _testNativeAndroid;
  }

  static bool get hasNative => nativeAdUnitId.isNotEmpty;
}
