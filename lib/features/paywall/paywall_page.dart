import 'package:material_ui/material_ui.dart';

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

  Future<void> _buy() async {
    setState(() => _busy = true);
    await ProService.purchasePro();
    if (!mounted) return;
    setState(() => _busy = false);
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
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(S.t('proFeature1')),
                  const SizedBox(height: 8),
                  Text(S.t('proFeature2')),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _busy ? null : _buy,
            child: _busy
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : Text(S.t('getPro')),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () async {
              await ProService.restore();
              if (!context.mounted) return;
              Navigator.of(context).pop();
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
