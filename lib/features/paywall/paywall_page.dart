import 'package:material_ui/material_ui.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import 'package:shared_preferences/shared_preferences.dart';

import '../../app.dart';
import '../../core/first_open_gate.dart';
import '../../core/config/free_tier.dart';
import '../../core/config/iap_config.dart';
import '../../core/services/pro_service.dart';
import '../../l10n/strings.dart';

/// Where the paywall was opened from. Only picks the headline.
enum PaywallSource { firstOpen, gate, mock, result, limit, settings, welcome }

class PaywallPage extends StatefulWidget {
  const PaywallPage({
    super.key,
    this.source = PaywallSource.settings,
    this.previewPackages,
  });

  final PaywallSource source;

  /// Test/review hook: render these store packages instead of loading from
  /// RevenueCat. Null in production.
  final List<Package>? previewPackages;

  /// Opens the paywall; resolves when it is closed.
  static Future<void> open(BuildContext context,
      {PaywallSource source = PaywallSource.settings}) {
    return openOn(Navigator.of(context), source: source);
  }

  /// Same as [open], for a caller that no longer has the context it started
  /// with: onboarding leaves the screen before the paywall opens.
  static Future<void> openOn(NavigatorState navigator,
      {PaywallSource source = PaywallSource.settings}) {
    return navigator.push<void>(MaterialPageRoute(
        fullscreenDialog: true, builder: (_) => PaywallPage(source: source)));
  }

  /// Shows the paywall once per [flag] at a good moment (first open, first
  /// result). Skips Pro users and waits until plans can load, so nobody sees
  /// an empty paywall.
  static Future<void> showOnce(
    BuildContext context,
    String flag,
    PaywallSource source, {
    Duration delay = Duration.zero,
  }) async {
    if (await ProService.isPro()) return;
    // The capture gate owns the flag. It answers no in a store-art capture build,
    // so the popup never covers the home screen the walk has to photograph, and
    // otherwise does exactly what this block used to do. checks/first_open_gate.py
    // refuses a first-open modal that reads its own flag instead of asking here.
    if (!await firstOpenAllowed(flag)) return;
    if (await ProService.offering() == null) return;
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (!context.mounted || await ProService.isPro()) return;
    if (!context.mounted) return;
    await open(context, source: source);
  }

  @override
  State<PaywallPage> createState() => _PaywallPageState();
}

class _PaywallPageState extends State<PaywallPage> {
  bool _busy = false;
  List<Package> _packages = [];
  List<Package> _regular = [];
  bool _loaded = false;

  @override
  void dispose() {
    // A store read this page started must not outlive it. Without this the five
    // second timeout keeps running after the paywall is gone, which is a timer
    // held by a page that no longer exists.
    ProService.cancelPendingOffering();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (widget.previewPackages != null) {
      setState(() {
        _regular = widget.previewPackages!;
        _packages = widget.previewPackages!;
        _loaded = true;
      });
      return;
    }
    final o = await ProService.offering();
    final w = await ProService.offering(IAPConfig.offeringWelcome);
    if (!mounted) return;
    setState(() {
      _regular = o?.availablePackages ?? [];
      _packages = widget.source == PaywallSource.welcome
          ? (w?.availablePackages ?? [])
          : (o?.availablePackages ?? []);
      _loaded = true;
    });
  }

  /// Full price of the matching regular package, only when the welcome price
  /// is really lower. Both numbers come from the store.
  String? _compareAt(Package p) {
    if (widget.source != PaywallSource.welcome) return null;
    for (final r in _regular) {
      if (r.packageType == p.packageType &&
          r.storeProduct.price > p.storeProduct.price) {
        return r.storeProduct.priceString;
      }
    }
    return null;
  }

  /// Closing a paywall opens the one-time welcome offer once, only when the
  /// store actually has a welcome offering with packages.
  Future<void> _close() async {
    try {
      if (widget.source != PaywallSource.welcome &&
          !await ProService.isPro()) {
        final prefs = await SharedPreferences.getInstance();
        final already = prefs.getBool('pw_welcome_shown') ?? false;
        if (!already) {
          final w = await ProService.offering(IAPConfig.offeringWelcome);
          if (!mounted) return;
          if (w != null && w.availablePackages.isNotEmpty) {
            await prefs.setBool('pw_welcome_shown', true);
            if (!mounted) return;
            await Navigator.of(context, rootNavigator: true)
                .pushReplacement<void, void>(MaterialPageRoute(
                    fullscreenDialog: true,
                    builder: (_) =>
                        const PaywallPage(source: PaywallSource.welcome)));
            return;
          }
        }
      }
    } catch (e) {
      debugPrint('paywall close: $e');
    }
    // The close button must always work, whatever the offer logic did.
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _buy(Package p) async {
    setState(() => _busy = true);
    final ok = await ProService.purchase(p);
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(S.t('purchaseSuccess'))));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(S.t('proTitle')),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: _close,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (widget.source == PaywallSource.welcome)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Chip(
                avatar: const Icon(Icons.local_offer_rounded, size: 18),
                label: Text(S.t('pwWelcomeChip')),
              ),
            ),
          _Hero(source: widget.source),
          const SizedBox(height: 16),
          const _CompareCard(),
          const SizedBox(height: 24),
          if (!_loaded)
            const Center(child: CircularProgressIndicator(strokeWidth: 2))
          else if (_packages.isEmpty)
            Column(
              children: [
                Text(S.t('plansUnavailable'), textAlign: TextAlign.center),
                const SizedBox(height: 4),
                TextButton.icon(
                  onPressed: () {
                    setState(() => _loaded = false);
                    _load();
                  },
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: Text(S.t('pwRetry')),
                ),
              ],
            )
          else
            for (final p in _packages)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Column(
                  children: [
                    FilledButton(
                      onPressed: _busy ? null : () => _buy(p),
                      child: Text(
                          '${p.storeProduct.title.split(' (').first} - ${p.storeProduct.priceString}'
                          '${_compareAt(p) != null ? '  (instead of ${_compareAt(p)})' : ''}'),
                    ),
                    if (p.packageType != PackageType.lifetime)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          S.t('pwRenewal'),
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                  ],
                ),
              ),
          TextButton(
            onPressed: _close,
            child: Text(S.t('pwNotNow')),
          ),
          TextButton(
            onPressed: () async {
              final ok = await ProService.restore();
              if (!context.mounted) return;
              if (ok) Navigator.of(context).pop();
            },
            child: Text(S.t('paywallRestore')),
          ),
          const SizedBox(height: 8),
          Text(S.t('iapNote'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}


class _Hero extends StatelessWidget {
  const _Hero({required this.source});
  final PaywallSource source;

  (String, String) get _copy {
    switch (source) {
      case PaywallSource.gate:
        return (S.t('pwHeroGate'), S.t('pwHeroGateSub'));
      case PaywallSource.mock:
        return (S.t('pwHeroMock'), S.t('pwHeroMockSub'));
      case PaywallSource.limit:
        return (S.t('pwHeroResult'), S.t('pwHeroResultSub'));
      case PaywallSource.welcome:
        return (S.t('pwHeroWelcome'), S.t('pwHeroWelcomeSub'));
      case PaywallSource.result:
        return (S.t('pwHeroResult'), S.t('pwHeroResultSub'));
      case PaywallSource.firstOpen:
        return (
          S.t('pwHeroFirst'),
          S.t('pwHeroFirstSub')
        );
      case PaywallSource.settings:
        return (S.t('proTitle'), S.t('proSupport'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final (title, sub) = _copy;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [kOrange, Color(0xFF7F1D00)],
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.workspace_premium_rounded,
                size: 36, color: Color(0xFFFFC857)),
          ),
          const SizedBox(height: 14),
          Text(title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          Text(sub,
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9), fontSize: 14)),
        ],
      ),
    );
  }
}

/// Free vs Pro, so the user sees exactly what the paid plan changes.
class _CompareCard extends StatelessWidget {
  const _CompareCard();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final rows = <(IconData, String, String, String)>[
      (
        Icons.quiz_rounded,
        S.t('pwRowQuestions'),
        S.t('pwQFree'),
        S.t('pwQPro')
      ),
      (
        Icons.timer_rounded,
        S.t('pwRowMocks'),
        S.t('pwMFree'),
        S.t('pwMPro')
      ),
      (
        Icons.today_rounded,
        S.t('pwRowDaily'),
        '$kFreePracticePerDay',
        S.t('pwDPro')
      ),
      (Icons.block_rounded, S.t('pwRowAds'), S.t('pwAFree'), S.t('pwAPro')),
    ];
    return Column(
      children: [
        for (final r in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Icon(Icons.check_circle_rounded, size: 22, color: scheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '${r.$2}: ${r.$4}',
                    style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Opens the paywall once, right after the user's first result.
class ResultPaywallTrigger extends StatefulWidget {
  const ResultPaywallTrigger({super.key});
  @override
  State<ResultPaywallTrigger> createState() => _ResultPaywallTriggerState();
}

class _ResultPaywallTriggerState extends State<ResultPaywallTrigger> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      PaywallPage.showOnce(context, 'pw_shown_result', PaywallSource.result,
          delay: const Duration(milliseconds: 1800));
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
