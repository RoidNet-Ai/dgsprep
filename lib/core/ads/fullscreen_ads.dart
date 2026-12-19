import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart'
    show GlobalKey, ScaffoldMessengerState, SnackBar, Text;
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/ad_config.dart';
import '../services/pro_service.dart';

/// Full-screen ads (interstitial, app open, rewarded) with a strict
/// Play/AdMob policy:
///
/// * Pro users never see any ad (checked live on every decision).
/// * Nothing shows on the first app open, and an interstitial never shows
///   while a quiz is running (it is only offered after results render).
/// * Interstitial: at most one per 3 minutes and 4 per day, and never in the
///   first 90 seconds of a session.
/// * App open: at most one per 4 hours and 3 per day, and never right
///   after another full-screen ad. Eligible from the first session (his
///   explicit instruction Dec 9 2026: the first-launch suppression was a
///   Google recommendation, not a policy requirement).
/// * Rewarded: shown only from an explicit user button (opt-in); the reward
///   is granted exclusively from the SDK's onUserEarnedReward callback.
/// * Everything is a no-op in tests and when no unit id is configured.
class FullScreenAds {
  FullScreenAds._();

  static DateTime _startedAt = DateTime.now();

  /// Called once the SDK is initialized: start the session clock here (not at
  /// class load), then preload the app-open ad in the foreground so a cold
  /// start has one ready instead of waiting for a pause.
  static void start() {
    _startedAt = DateTime.now();
    unawaited(preloadAppOpen());
  }

  /// Bumped when a full-screen ad closes, so banners can reload.
  static final ValueNotifier<int> fullScreenClosed = ValueNotifier<int>(0);

  static void _closed() {
    _lastFullScreen = DateTime.now();
    fullScreenClosed.value++;
  }
  // At most one app-open ad per cold start (process lifetime).
  static bool _aoShownThisSession = false;
  static DateTime _lastFullScreen = DateTime.fromMillisecondsSinceEpoch(0);

  static const _interLastKey = 'ad_inter_last';
  static const _interDayKey = 'ad_inter_day';
  static const _interCountKey = 'ad_inter_count';
  static const _aoLastKey = 'ad_ao_last';
  static const _aoDayKey = 'ad_ao_day';
  static const _aoCountKey = 'ad_ao_count';

  static bool get _isTest =>
      !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

  /// Wired to MaterialApp.scaffoldMessengerKey so TEST_ADS builds can show
  /// on-screen reasons for every fullscreen decision (he verifies formats on
  /// a fresh install; silent skips make testing impossible).
  static final GlobalKey<ScaffoldMessengerState> messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  static void _toast(String msg) {
    if (!AdConfig.testAds) return;
    messengerKey.currentState
        ?.showSnackBar(SnackBar(content: Text(msg)));
  }

  static bool get _adsOff => ProService.proNotifier.value || _isTest;

  static String _today() {
    final n = DateTime.now();
    return '${n.year}-${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}';
  }

  static Future<bool> _underCap(
      String lastKey, String dayKey, String countKey, int minGapSeconds, int maxPerDay) async {
    // TEST_ADS builds enforce the same caps as production: the demo must
    // show real behavior (no stacking, app-open not on every resume).
    final prefs = await SharedPreferences.getInstance();
    final last = prefs.getInt(lastKey) ?? 0;
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now - last < minGapSeconds * 1000) return false;
    final count = prefs.getString(dayKey) == _today() ? (prefs.getInt(countKey) ?? 0) : 0;
    return count < maxPerDay;
  }

  static Future<void> _stamp(String lastKey, String dayKey, String countKey) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(lastKey, DateTime.now().millisecondsSinceEpoch);
    final count = prefs.getString(dayKey) == _today() ? (prefs.getInt(countKey) ?? 0) : 0;
    await prefs.setString(dayKey, _today());
    await prefs.setInt(countKey, count + 1);
    _lastFullScreen = DateTime.now();
  }

  // ---------------- interstitial ----------------

  static InterstitialAd? _interstitial;
  static bool _interLoading = false;

  /// Preload during a quiz so the ad is ready at the results screen. Never
  /// shows anything by itself.
  static Future<void> preloadInterstitial([int attempt = 0]) async {
    await AdConfig.adsInitDone;
    if (!AdConfig.adsReady.value) return;
    if (_adsOff || !AdConfig.hasInterstitial) return;
    if (_interstitial != null || _interLoading) return;
    if (!await _underCap(_interLastKey, _interDayKey, _interCountKey, 180, 4)) return;
    _interLoading = true;
    InterstitialAd.load(
      adUnitId: AdConfig.interstitialAdUnitId,
      request: const AdRequest(nonPersonalizedAds: true),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitial = ad;
          _interLoading = false;
        },
        onAdFailedToLoad: (_) {
          _interstitial = null;
          _interLoading = false;
          // Transient failures (network, init still settling) must not kill
          // the format for the whole session: bounded retry.
          if (attempt < 2) {
            Timer(const Duration(seconds: 5), () => preloadInterstitial(attempt + 1));
          }
        },
      ),
    );
  }

  /// TEST_ADS only: load an interstitial on demand so the format is
  /// demonstrably showable even when no preload completed in time.
  static Future<InterstitialAd?> _loadInterstitialOnDemand() async {
    for (var i = 0; i < 3; i++) {
      final completer = Completer<InterstitialAd?>();
      InterstitialAd.load(
        adUnitId: AdConfig.interstitialAdUnitId,
        request: const AdRequest(nonPersonalizedAds: true),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) => completer.complete(ad),
          onAdFailedToLoad: (_) => completer.complete(null),
        ),
      );
      final ad = await completer.future
          .timeout(const Duration(seconds: 10), onTimeout: () => null);
      if (ad != null) return ad;
      await Future<void>.delayed(const Duration(seconds: 2));
    }
    return null;
  }

  /// Show the preloaded interstitial at a natural break (results screen).
  static Future<void> maybeShowInterstitial() async {
    if (_adsOff) return;
    await AdConfig.adsInitDone;
    if (DateTime.now().difference(_startedAt).inSeconds < 90) {
      _toast('TEST: interstitial skipped (first 90s of session)');
      return;
    }
    if (!await _underCap(_interLastKey, _interDayKey, _interCountKey, 180, 4)) {
      _toast('TEST: interstitial skipped (cap: 3-min gap, 4/day)');
      return;
    }
    // Do not stack on top of another full-screen ad.
    if (DateTime.now().difference(_lastFullScreen).inSeconds < 60) {
      _toast('TEST: interstitial skipped (another ad just showed)');
      return;
    }
    var ad = _interstitial;
    _interstitial = null;
    if (ad == null && AdConfig.testAds) {
      _toast('TEST: no interstitial preloaded, loading now');
      ad = await _loadInterstitialOnDemand();
    }
    if (ad == null) {
      _toast('TEST: interstitial not shown (load failed)');
      return;
    }
    await _stamp(_interLastKey, _interDayKey, _interCountKey);
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        _closed();
        unawaited(preloadAppOpen());
      },
      onAdFailedToShowFullScreenContent: (a, _) {
        a.dispose();
        _closed();
        unawaited(preloadAppOpen());
      },
    );
    ad.show();
  }

  // ---------------- app open ----------------

  static AppOpenAd? _appOpen;
  static bool _aoLoading = false;
  static DateTime? _pausedAt;

  /// An app-open ad needs a real background trip: a quick switch (a
  /// notification peek, the app switcher) must not turn into a full-screen ad.
  static const Duration _minBackground = Duration(seconds: 30);
  static const Duration _suppressWindow = Duration(seconds: 60);

  /// The whole app-open decision, as a pure function so it can be tested.
  @visibleForTesting
  static bool appOpenAllowed({
    required DateTime now,
    DateTime? pausedAt,
    DateTime? lastAdClosedAt,
  }) {
    if (lastAdClosedAt != null &&
        now.difference(lastAdClosedAt) < _suppressWindow) {
      return false;
    }
    if (pausedAt == null) return false;
    return now.difference(pausedAt) >= _minBackground;
  }

  /// Loads the app-open ad. Called in the foreground right after the SDK is
  /// initialized, again on pause, and after every show. A failed load retries
  /// with backoff instead of leaving the next resume with nothing to show.
  static Future<void> preloadAppOpen({int attempt = 0}) async {
    await AdConfig.adsInitDone;
    if (!AdConfig.adsReady.value) return;
    if (_adsOff || !AdConfig.hasAppOpen) return;
    if (_appOpen != null || _aoLoading) return;
    if (!await _underCap(_aoLastKey, _aoDayKey, _aoCountKey, 4 * 3600, 3)) return;
    _aoLoading = true;
    AppOpenAd.load(
      adUnitId: AdConfig.appOpenAdUnitId,
      request: const AdRequest(nonPersonalizedAds: true),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          _appOpen = ad;
          _aoLoading = false;
        },
        onAdFailedToLoad: (_) {
          _appOpen = null;
          _aoLoading = false;
          if (attempt < 2) {
            Future<void>.delayed(
              Duration(seconds: 20 * (attempt + 1)),
              () => preloadAppOpen(attempt: attempt + 1),
            );
          }
        },
      ),
    );
  }

  static Future<void> onAppPaused() async {
    _pausedAt = DateTime.now();
    await preloadAppOpen();
  }

  static Future<void> onAppResumed() async {
    if (_adsOff) return;
    if (_aoShownThisSession) {
      _toast('TEST: app-open skipped (already shown this session)');
      return;
    }
    await AdConfig.adsInitDone;
    var ad = _appOpen;
    _appOpen = null;
    if (ad == null && AdConfig.testAds && AdConfig.adsReady.value) {
      _toast('TEST: no app-open ad ready, loading now');
      ad = await _loadAppOpenOnDemand();
    }
    if (!await _underCap(_aoLastKey, _aoDayKey, _aoCountKey, 4 * 3600, 3)) {
      _toast('TEST: app-open skipped (cap: 4h gap, 3/day)');
      ad?.dispose();
      return;
    }
    if (ad == null) {
      _toast('TEST: app-open not shown (nothing loaded)');
      return;
    }
    // Same rules ekpssprep uses: no app-open right after another full-screen ad,
    // and none after a background trip shorter than [_minBackground].
    final allowed = appOpenAllowed(
      now: DateTime.now(),
      pausedAt: _pausedAt,
      lastAdClosedAt: _lastFullScreen ==
              DateTime.fromMillisecondsSinceEpoch(0)
          ? null
          : _lastFullScreen,
    );
    if (!allowed) {
      _toast('TEST: app-open skipped (another ad just showed or a quick switch)');
      ad.dispose();
      return;
    }
    await _stamp(_aoLastKey, _aoDayKey, _aoCountKey);
    _aoShownThisSession = true;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        _closed();
        unawaited(preloadAppOpen());
      },
      onAdFailedToShowFullScreenContent: (a, _) {
        a.dispose();
        _closed();
        unawaited(preloadAppOpen());
      },
    );
    ad.show();
  }

  /// TEST_ADS only: load an app-open ad on demand so resume demonstrably
  /// shows the format on a fresh install.
  static Future<AppOpenAd?> _loadAppOpenOnDemand() async {
    for (var i = 0; i < 3; i++) {
      final completer = Completer<AppOpenAd?>();
      AppOpenAd.load(
        adUnitId: AdConfig.appOpenAdUnitId,
        request: const AdRequest(nonPersonalizedAds: true),
        adLoadCallback: AppOpenAdLoadCallback(
          onAdLoaded: (ad) => completer.complete(ad),
          onAdFailedToLoad: (_) => completer.complete(null),
        ),
      );
      final ad = await completer.future
          .timeout(const Duration(seconds: 10), onTimeout: () => null);
      if (ad != null) return ad;
      await Future<void>.delayed(const Duration(seconds: 2));
    }
    return null;
  }

  // ---------------- rewarded (strictly opt-in) ----------------

  /// Called only from an explicit button tap. Returns true when the ad was
  /// shown; [onEarned] fires only if the SDK confirms the reward.
  static Future<bool> showRewarded({required void Function() onEarned}) async {
    await AdConfig.adsInitDone;
    if (!AdConfig.adsReady.value) return false;
    if (_adsOff || !AdConfig.hasRewarded) return false;
    final attempts = AdConfig.testAds ? 3 : 1;
    for (var i = 0; i < attempts; i++) {
      final shown = await _showRewardedOnce(onEarned: onEarned);
      if (shown) return true;
      if (i + 1 < attempts) {
        await Future<void>.delayed(const Duration(seconds: 2));
      }
    }
    _toast('TEST: rewarded failed to load');
    return false;
  }

  static Future<bool> _showRewardedOnce(
      {required void Function() onEarned}) async {
    final completer = _RewardSession(onEarned);
    RewardedAd.load(
      adUnitId: AdConfig.rewardedAdUnitId,
      request: const AdRequest(nonPersonalizedAds: true),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (a) {
              a.dispose();
              completer.finish(true);
            },
            onAdFailedToShowFullScreenContent: (a, _) {
              a.dispose();
              completer.finish(false);
            },
          );
          ad.show(onUserEarnedReward: (ad, reward) => completer.earn());
        },
        onAdFailedToLoad: (_) => completer.finish(false),
      ),
    );
    return completer.future;
  }
}

class _RewardSession {
  _RewardSession(this.onEarned);

  final void Function() onEarned;
  final Completer<bool> _completer = Completer<bool>();
  bool _done = false;

  Future<bool> get future => _completer.future;

  void earn() {
    if (_done) return;
    onEarned();
  }

  void finish(bool shown) {
    if (_done) return;
    _done = true;
    if (!_completer.isCompleted) _completer.complete(shown);
  }
}
