import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../l10n/strings.dart';
import '../paywall/paywall_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.onToggleLanguage});

  final VoidCallback onToggleLanguage;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(S.t('settings'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.translate, color: kOrange),
              title: Text(S.t('language')),
              subtitle: Text(S.t('currentLanguage')),
              trailing: FilledButton.tonal(
                onPressed: onToggleLanguage,
                child: Text(S.t('switchLanguage')),
              ),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.workspace_premium, color: kOrange),
              title: Text(S.t('getPro')),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const PaywallPage())),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(S.t('examInfo'),
                      style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 8),
                  Text(S.t('questionsEnglishNote'),
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(S.t('about'),
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(S.t('aboutBody')),
                  const SizedBox(height: 8),
                  Text(S.t('disclaimer'),
                      style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 4),
                  Text(S.t('privacy'),
                      style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 8),
                  Text(S.t('sources'),
                      style: Theme.of(context).textTheme.bodySmall),
                  Text(S.t('sourcesBody'),
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
