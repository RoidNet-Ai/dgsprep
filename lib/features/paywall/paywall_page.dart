import 'package:material_ui/material_ui.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../../app.dart';
import '../../core/services/pro_service.dart';
import '../../l10n/strings.dart';

class PaywallPage extends StatefulWidget {
  const PaywallPage({super.key});

  @override
  State<PaywallPage> createState() => _PaywallPageState();
}

class _PaywallPageState extends State<PaywallPage> {
  bool _busy = false;
  List<Package> _packages = [];
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final o = await ProService.offering();
    if (!mounted) return;
    setState(() {
      _packages = o?.availablePackages ?? [];
      _loaded = true;
    });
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
      appBar: AppBar(title: Text(S.t('proTitle'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Icon(Icons.workspace_premium, size: 72, color: kOrange),
          const SizedBox(height: 12),
          Text(S.t('proTitle'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(S.t('proSupport'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 24),
          for (final k in const ['proFeature1', 'proFeature2', 'proRemoveAds'])
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(children: [
                const Icon(Icons.check_circle_rounded, color: Color(0xFF1E7B3A)),
                const SizedBox(width: 12),
                Expanded(
                    child: Text(S.t(k), style: const TextStyle(fontSize: 16))),
              ]),
            ),
          const SizedBox(height: 24),
          if (!_loaded)
            const Center(child: CircularProgressIndicator(strokeWidth: 2))
          else if (_packages.isEmpty)
            Text(S.t('plansUnavailable'), textAlign: TextAlign.center)
          else
            for (final p in _packages)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: FilledButton(
                  onPressed: _busy ? null : () => _buy(p),
                  child: Text(
                      '${p.storeProduct.title.split(' (').first} - ${p.storeProduct.priceString}'),
                ),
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
