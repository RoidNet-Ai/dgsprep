import 'dart:io' show Platform;
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/iap_config.dart';

/// Pro state from RevenueCat. Degrades to "not pro" when keys are absent,
/// on web and in tests.
/// A screenshot capture build opens the whole app, so the store images show the
/// real lessons, question banks and answered states instead of rows with a lock
/// on them. Only the capture workflow passes this define; a release build never
/// sets it, so shipped users are gated exactly as before.
const bool captureUnlocked = bool.fromEnvironment('SHOTS_UNLOCKED');

class ProService {
  ProService._();

  static bool _initialized = false;
  static final ValueNotifier<bool> proNotifier = ValueNotifier(false);

  static bool get _supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  static Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      proNotifier.value = captureUnlocked ||
          (prefs.getBool(IAPConfig.premiumStatusKey) ?? false);
    } catch (_) {}
    final isTest = !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');
    if (!_supported || isTest) return;
    final key = defaultTargetPlatform == TargetPlatform.iOS
        ? IAPConfig.rcIosKey
        : IAPConfig.rcAndroidKey;
    if (key.isEmpty) return;
    try {
      await Purchases.configure(PurchasesConfiguration(key));
      Purchases.addCustomerInfoUpdateListener((i) => unawaited(_update(i)));
      await _update(await Purchases.getCustomerInfo());
    } catch (_) {}
  }

  static Future<void> _update(CustomerInfo info) async {
    proNotifier.value =
        info.entitlements.all[IAPConfig.entitlement]?.isActive ?? false;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(IAPConfig.premiumStatusKey, proNotifier.value);
    } catch (_) {}
  }

  static Future<bool> isPro() async {
    if (proNotifier.value) return true;
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(IAPConfig.premiumStatusKey) ?? false;
  }

  /// Test hook: replaces the store call, including for the timeout test.
  @visibleForTesting
  static Future<Offering?> Function()? offeringOverride;

  /// Never waits on the store forever: a stalled RevenueCat call gives up
  /// after this, so onboarding and the paywall can carry on.
  static const Duration storeTimeout = Duration(seconds: 5);

  static Future<Offering?> offering(
      [String id = IAPConfig.offeringDefault]) async {
    final override = offeringOverride;
    if (override != null) {
      try {
        return await override().timeout(storeTimeout);
      } catch (_) {
        return null;
      }
    }
    if (!_supported || !IAPConfig.isConfigured) return null;
    try {
      final o = await Purchases.getOfferings().timeout(storeTimeout);
      if (id == IAPConfig.offeringDefault) {
        return o.all[IAPConfig.offeringDefault] ?? o.current;
      }
      return o.all[id];
    } catch (_) {
      return null;
    }
  }

  /// True when the purchase left the user with Pro.
  static Future<bool> purchase(Package package) async {
    try {
      final r = await Purchases.purchase(PurchaseParams.package(package));
      await _update(r.customerInfo);
    } catch (_) {}
    return proNotifier.value;
  }

  static Future<bool> restore() async {
    if (!_supported || !IAPConfig.isConfigured) return proNotifier.value;
    try {
      await _update(await Purchases.restorePurchases());
    } catch (_) {}
    return proNotifier.value;
  }
}
