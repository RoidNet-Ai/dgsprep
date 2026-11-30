import 'package:flutter/foundation.dart';

/// AdMob configuration. Debug/profile builds use Google's official test unit
/// ids. Release builds read real unit ids from dart-define; when a release id
/// is empty, no ad is shown for that format.
///   --dart-define=ADMOB_BANNER_ANDROID=ca-app-pub-xxx/yyy
///   --dart-define=ADMOB_BANNER_IOS=ca-app-pub-xxx/yyy
class AdConfig {
  AdConfig._();

  static const String _bannerAndroidRelease =
      String.fromEnvironment('ADMOB_BANNER_ANDROID', defaultValue: '');
  static const String _bannerIosRelease =
      String.fromEnvironment('ADMOB_BANNER_IOS', defaultValue: '');

  static const String _bannerAndroidTest =
      'ca-app-pub-3940256099942544/6300978111';
  static const String _bannerIosTest = 'ca-app-pub-3940256099942544/2934735716';

  static bool get _isIos => defaultTargetPlatform == TargetPlatform.iOS;

  static String get bannerAdUnitId => kReleaseMode
      ? (_isIos ? _bannerIosRelease : _bannerAndroidRelease)
      : (_isIos ? _bannerIosTest : _bannerAndroidTest);

  static bool get hasBanner => bannerAdUnitId.isNotEmpty;

  static const bool tagForChildDirectedTreatment = false;
  static const String maxAdContentRating = 'PG';
}
