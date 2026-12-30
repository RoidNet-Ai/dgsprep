import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app.dart';
import '../../core/config/app_config.dart';
import '../../l10n/strings.dart';
import '../paywall/paywall_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.onToggleLanguage, this.onLaunch});

  final VoidCallback onToggleLanguage;

  /// Replaced in tests to capture the contact intent instead of leaving
  /// the app. Null in the shipped app: the real external launch runs.
  final Future<bool> Function(Uri uri)? onLaunch;

  Future<void> _open(BuildContext context, String url) async {
    final uri = Uri.parse(url);
    var opened = false;
    try {
      opened = await (onLaunch?.call(uri) ??
          launchUrl(uri, mode: LaunchMode.externalApplication));
    } catch (_) {
      opened = false;
    }
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppConfig.supportEmail)),
      );
    }
  }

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
          _contactCard(context),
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
  /// Contact by market (Muhammad, 2026-12-18; skills roidnet-standards):
  /// Arabic UI shows one WhatsApp button; English/Turkish UI shows the
  /// support-email button first with WhatsApp secondary. The phone number
  /// is never rendered as text. RoidNet appears here in Settings only.
  Widget _contactCard(BuildContext context) {
    final arabic = S.lang == 'ar';
    final whatsapp = ListTile(
      key: const Key('contact-whatsapp'),
      leading: const Icon(Icons.chat_outlined, color: kOrange),
      title: Text(S.t('contactWhatsapp')),
      subtitle: Text(S.t('contactWhatsappSub')),
      trailing: const Icon(Icons.open_in_new, size: 18),
      onTap: () => _open(context, AppConfig.getWhatsappUrl(S.lang)),
    );
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
            child: Text(S.t('contact'),
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w700)),
          ),
          if (!arabic)
            ListTile(
              key: const Key('contact-email'),
              leading: const Icon(Icons.mail_outline, color: kOrange),
              title: Text(S.t('contactEmail')),
              subtitle: const Text(AppConfig.supportEmail),
              trailing: const Icon(Icons.open_in_new, size: 18),
              onTap: () => _open(context, AppConfig.getSupportEmailUrl()),
            ),
          whatsapp,
          const Divider(height: 1),
          ListTile(
            key: const Key('developer-website'),
            leading: const Icon(Icons.language, color: kOrange),
            title: Text(S.t('developer')),
            subtitle: Text(S.t('developerWebsite')),
            trailing: const Icon(Icons.open_in_new, size: 18),
            onTap: () => _open(context, AppConfig.roidnetUrl),
          ),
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
