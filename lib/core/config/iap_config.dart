/// RevenueCat configuration.
///
/// This app's own RevenueCat public keys are built in (read from project
/// proj0e000530 on 2026-12-18). A public key is meant to ship inside the app:
/// it can only read this project's offerings, never the account. A build can
/// still override them with `--dart-define=RC_ANDROID_KEY=goog_xxx`, and an
/// empty define falls back to the built-in key instead of blanking it, so a
/// build from anywhere carries a working key.
class IAPConfig {
  IAPConfig._();

  static const String _androidDefine = String.fromEnvironment('RC_ANDROID_KEY');
  static const String _iosDefine = String.fromEnvironment('RC_IOS_KEY');
  static const String _androidBuiltIn = 'goog_dwoTUuWUQyfaPUFxWPrhkqgLHpV';
  static const String _iosBuiltIn = 'appl_FEgeIoqUfuceNDAUQxjkxxrRskG';

  static const String rcAndroidKey =
      _androidDefine == '' ? _androidBuiltIn : _androidDefine;
  static const String rcIosKey = _iosDefine == '' ? _iosBuiltIn : _iosDefine;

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
