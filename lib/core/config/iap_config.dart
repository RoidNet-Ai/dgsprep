/// RevenueCat configuration. Public SDK keys are injected at build time:
///   --dart-define=RC_ANDROID_KEY=KEY --dart-define=RC_IOS_KEY=KEY
/// Empty keys disable purchases; the app then behaves as the free version.
class IAPConfig {
  IAPConfig._();

  static const String rcAndroidKey =
      String.fromEnvironment('RC_ANDROID_KEY', defaultValue: '');
  static const String rcIosKey =
      String.fromEnvironment('RC_IOS_KEY', defaultValue: '');

  /// Entitlement that unlocks Pro across all products.
  static const String entitlement = 'pro';

  /// RevenueCat offering that holds the packages shown on the paywall.
  static const String offeringDefault = 'default';

  /// One-time welcome discount shown when the first-open paywall is closed.
  /// Empty until configured in the RevenueCat dashboard; the app hides the
  /// offer instead of showing a fake price.
  static const String offeringWelcome = 'welcome';

  /// Store product ids (prefix is the applicationId).
  static const String productPrefix = 'com.roidnet.dgsprep';
  static const String proWeekly = '$productPrefix.pro_weekly';
  static const String proMonthly = '$productPrefix.pro_monthly';
  static const String proYearly = '$productPrefix.pro_yearly';
  static const String proLifetime = '$productPrefix.pro_lifetime';

  static bool get isConfigured =>
      rcAndroidKey.isNotEmpty || rcIosKey.isNotEmpty;

  /// SharedPreferences flag caching the last known Pro state.
  static const String premiumStatusKey = 'is_premium';
}
