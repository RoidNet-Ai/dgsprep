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
                style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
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
          const SizedBox(height: 10),
          _Fold(
              icon: Icons.info_outline_rounded,
              title: S.t('tabExam'),
              children: [
                Text(S.t('examInfo')),
                const SizedBox(height: 8),
                Text(S.t('questionsEnglishNote'),
                    style: Theme.of(context).textTheme.bodySmall),
              ]),
          const SizedBox(height: 10),
          _Fold(
              icon: Icons.help_outline_rounded,
              title: S.t('about'),
              children: [
                Text(S.t('aboutBody')),
                const SizedBox(height: 8),
                Text(S.t('disclaimer'),
                    style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 4),
                Text(S.t('privacy'),
                    style: Theme.of(context).textTheme.bodySmall),
              ]),
          const SizedBox(height: 10),
          _Fold(
              icon: Icons.menu_book_outlined,
              title: S.t('sources'),
              children: [
                Text(S.t('sourcesBody'),
                    style: Theme.of(context).textTheme.bodySmall),
              ]),
        ],
      ),
    );
  }
}

class _Fold extends StatelessWidget {
  const _Fold(
      {required this.icon, required this.title, required this.children});

  final IconData icon;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        leading: Icon(icon, color: kOrange),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        shape: const Border(),
        collapsedShape: const Border(),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}
