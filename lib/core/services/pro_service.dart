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
const bool captureUnlocked =
    bool.fromEnvironment('SHOTS_UNLOCKED') && !kReleaseMode;

class ProService {
  ProService._();

  static bool _initialized = false;
  static final ValueNotifier<bool> proNotifier = ValueNotifier(false);

  /// The pending store read and the timer that bounds it. Owned here, rather than
  /// left inside Future.timeout, so the page that asked can stop it when it goes
  /// away: a timer that outlives the widget tree kept a disposed paywall's future
  /// alive for five seconds and failed two widget tests on the binding invariant.
  static Timer? _offeringTimer;
  static Completer<Offering?>? _offeringWait;

  static bool get _supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  static Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      proNotifier.value =
          captureUnlocked ||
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

  static Future<Offering?> offering([
    String id = IAPConfig.offeringDefault,
  ]) async {
    final override = offeringOverride;
    if (override != null) {
      try {
        return await override().timeout(storeTimeout);
      } catch (_) {
        return null;
      }
    }
    if (!_supported || !IAPConfig.isConfigured) return null;
    return boundedRead(() async {
      final o = await Purchases.getOfferings();
      return id == IAPConfig.offeringDefault
          ? (o.all[IAPConfig.offeringDefault] ?? o.current)
          : o.all[id];
    });
  }

  /// Runs a store read under the timeout, and hands the caller a future that is
  /// answered whether or not the store ever answers.
  ///
  /// The read is fired off, never awaited here. Awaiting it inside this function is
  /// the bug this shape exists to prevent: a store with no route answers nothing, the
  /// function never reaches its return, the caller waits on a future it was never
  /// given, and the timeout completes a completer nobody is listening to. A capture
  /// run sat on the onboarding button for 25 minutes exactly that way.
  ///
  /// Public and taking the read as an argument so a test can pass a read that never
  /// answers and prove the caller is still answered: the store path itself cannot run
  /// on the test platform, so a test that used the real one would prove nothing.
  @visibleForTesting
  static Future<Offering?> boundedRead(Future<Offering?> Function() read) {
    final wait = Completer<Offering?>();
    _offeringWait = wait;
    _offeringTimer = Timer(storeTimeout, () {
      if (!wait.isCompleted) wait.complete(null);
    });
    void finish(Offering? o) {
      if (!wait.isCompleted) wait.complete(o);
      _offeringTimer?.cancel();
      _offeringTimer = null;
      if (identical(_offeringWait, wait)) _offeringWait = null;
    }

    read().then(finish).catchError((Object _) {
      finish(null);
    });
    return wait.future;
  }

  /// The page that asked for an offering has gone away. Stop waiting on the store,
  /// answer the caller with null, and leave no timer behind. Nothing about what is
  /// offered, priced or purchased changes: only how long a dead page waits.
  static void cancelPendingOffering() {
    final wait = _offeringWait;
    _offeringWait = null;
    _offeringTimer?.cancel();
    _offeringTimer = null;
    if (wait != null && !wait.isCompleted) wait.complete(null);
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
