// Contact-by-market guard (Muhammad, 2026-12-18; skills
// flutter/reference/roidnet-standards.md). Fails CI if the contact path is
// removed, if the phone number is ever rendered as text, or if the
// WhatsApp messages drift from the approved wording: Arabic UI = one
// WhatsApp button with the app-development message; English/Turkish UI =
// support-email button first, WhatsApp secondary with an app-support
// message that never sells development services.
import 'dart:io';

import 'package:dgsprep/core/config/app_config.dart';
import 'package:dgsprep/features/settings/settings_page.dart';
import 'package:dgsprep/l10n/strings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final libFiles = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .toList();
  String read(File f) => f.readAsStringSync();

  test('contact path exists in Settings for every market', () {
    final settings = read(
        libFiles.firstWhere((f) => f.path.endsWith('settings_page.dart')));
    expect(settings.contains("Key('contact-whatsapp')"), isTrue,
        reason: 'WhatsApp contact button removed from Settings');
    expect(settings.contains("Key('contact-email')"), isTrue,
        reason: 'support-email contact button removed from Settings');
    expect(settings.contains('getWhatsappUrl'), isTrue);
    expect(settings.contains('getSupportEmailUrl'), isTrue);
    // Email first outside Arabic UI: the email tile is built before the
    // WhatsApp tile is placed in the card.
    expect(settings.indexOf("Key('contact-email')"),
        lessThan(settings.indexOf('whatsapp,')),
        reason: 'English/Turkish UI must show email before WhatsApp');
    expect(settings.contains("S.lang == 'ar'"), isTrue,
        reason: 'Arabic UI branch missing');
  });

  test('phone number is never rendered as text', () {
    final rendered = RegExp(r'Text\([^)]*(whatsappNumber|contactPhone)');
    for (final f in libFiles) {
      final src = read(f);
      expect(rendered.hasMatch(src), isFalse,
          reason: '${f.path} renders a phone number as text');
      if (!f.path.endsWith('app_config.dart')) {
        expect(src.contains('+963') || src.contains('963933'), isFalse,
            reason: '${f.path} hardcodes the number outside AppConfig');
      }
      expect(RegExp(r'\+90[\s\-]?5|9055\d|0090').hasMatch(src), isFalse,
          reason: '${f.path} contains a Turkish number');
    }
    expect(AppConfig.whatsappNumber.startsWith('+963'), isTrue);
  });

  test('WhatsApp messages match the approved market wording', () {
    final ar = Uri.decodeComponent(AppConfig.getWhatsappUrl('ar'));
    expect(ar, contains('wa.me/'));
    expect(
        ar,
        contains(
            'السلام عليكم، أنا قادم من تطبيق (${AppConfig.appNameAr}) وأرغب في الاستفسار عن خدمات تطوير التطبيقات المخصصة.'));
    for (final code in ['en', 'tr']) {
      final url = Uri.decodeComponent(AppConfig.getWhatsappUrl(code));
      expect(url, contains('Hello, I need help with the'),
          reason: '$code WhatsApp must be app support');
      expect(url.contains('development services'), isFalse,
          reason: '$code WhatsApp must never sell development services');
    }
    final all = libFiles.map(read).join('\n');
    expect(all.contains('ملاحظات تطبيق'), isFalse,
        reason: 'app-notes WhatsApp text is forbidden');
    expect(AppConfig.supportEmail, 'info@roidnet.com');
    expect(AppConfig.getSupportEmailUrl(),
        startsWith('mailto:info@roidnet.com?subject='));
  });

  test('RoidNet branding stays in Settings/About only', () {
    final banned = RegExp(r'(home|onboarding|paywall)', caseSensitive: false);
    for (final f in libFiles) {
      if (banned.hasMatch(f.uri.pathSegments.last)) {
        expect(read(f).contains('RoidNet'), isFalse,
            reason: '${f.path} shows RoidNet; app identity first');
      }
    }
  });

  Future<List<Uri>> pumpSettings(WidgetTester t, String lang) async {
    S.lang = lang;
    final launched = <Uri>[];
    await t.pumpWidget(MaterialApp(
      home: SettingsPage(
        onToggleLanguage: () {},
        onLaunch: (uri) async {
          launched.add(uri);
          return true;
        },
      ),
    ));
    await t.pumpAndSettle();
    return launched;
  }

  testWidgets('Arabic UI: WhatsApp only, no email, no number as text',
      (t) async {
    final launched = await pumpSettings(t, 'ar');
    expect(find.byKey(const Key('contact-whatsapp')), findsOneWidget);
    expect(find.byKey(const Key('contact-email')), findsNothing);
    expect(find.textContaining('963'), findsNothing);
    await t.tap(find.byKey(const Key('contact-whatsapp')));
    await t.pumpAndSettle();
    expect(launched.single.host, 'wa.me');
    expect(Uri.decodeComponent(launched.single.toString()),
        contains('أرغب في الاستفسار عن خدمات تطوير التطبيقات'));
    S.lang = 'en';
  });

  testWidgets('English UI: email first, WhatsApp secondary app-support',
      (t) async {
    final launched = await pumpSettings(t, 'en');
    final email = find.byKey(const Key('contact-email'));
    final whatsapp = find.byKey(const Key('contact-whatsapp'));
    expect(email, findsOneWidget);
    expect(whatsapp, findsOneWidget);
    expect(t.getTopLeft(email).dy, lessThan(t.getTopLeft(whatsapp).dy),
        reason: 'email button must come before WhatsApp');
    expect(find.text('info@roidnet.com'), findsOneWidget);
    expect(find.textContaining('963'), findsNothing);
    await t.tap(email);
    await t.pumpAndSettle();
    expect(launched.last.scheme, 'mailto');
    expect(launched.last.path, 'info@roidnet.com');
    await t.tap(whatsapp);
    await t.pumpAndSettle();
    expect(launched.last.host, 'wa.me');
    expect(Uri.decodeComponent(launched.last.toString()),
        contains('I need help with the'));
    S.lang = 'en';
  });

  testWidgets('Turkish UI: email first like English', (t) async {
    await pumpSettings(t, 'tr');
    expect(find.byKey(const Key('contact-email')), findsOneWidget);
    expect(find.byKey(const Key('contact-whatsapp')), findsOneWidget);
    expect(find.textContaining('963'), findsNothing);
    S.lang = 'en';
  });
}
