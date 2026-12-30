/// Central app configuration (RoidNet standard).
class AppConfig {
  AppConfig._();

  static const String appNameEn = 'DGS Hazırlık';
  static const String appNameAr = 'مراجعة امتحان DGS';

  // Standard RoidNet settings/contact config (skills: roidnet-standards)
  static const String packageName = 'com.roidnet.dgsprep';
  static String get packageSuffix => packageName.replaceFirst('com.roidnet.', '');
  static const bool isReligiousApp = false;
  static const String feedbackCollection = 'feedback';
  static String get privacyPolicyUrl =>
      'https://roidnet.com/links/app-privacy.html?utm_source=$packageSuffix';
  static String get termsOfUseUrl =>
      'https://roidnet.com/links/app-terms.html?utm_source=$packageSuffix';
  static String get iqraUrl =>
      'https://roidnet.com/links/iqra.html?utm_source=$packageSuffix';
  static String get ourAppsUrl =>
      'https://roidnet.com/links/apps.html?utm_source=$packageSuffix';
  static String get whatsappChannelUrl =>
      'https://roidnet.com/l/wa-channel/?utm_source=$packageSuffix';
  static const String roidnetUrl = 'https://roidnet.com/';
  static const String supportEmail = 'info@roidnet.com';
  static const String developerName = 'RoidNet';
  static const String whatsappNumber = '+963933025098';
  // Contact by market (skills: roidnet-standards, 2026-12-18): Arabic UI
  // gets the WhatsApp button with the app-development message; English and
  // Turkish UI get the support-email button first and WhatsApp only as a
  // secondary app-support path. The number itself is never shown as text.
  static String getWhatsappUrl(String languageCode) {
    final isArabic = languageCode == 'ar';
    final message = isArabic
        ? 'السلام عليكم، أنا قادم من تطبيق ($appNameAr) وأرغب في الاستفسار عن خدمات تطوير التطبيقات المخصصة.'
        : 'Hello, I need help with the ($appNameEn) app.';
    return 'https://wa.me/${whatsappNumber.replaceAll('+', '').replaceAll(' ', '')}?text=${Uri.encodeComponent(message)}';
  }

  static String getSupportEmailUrl() {
    final subject = Uri.encodeComponent('$appNameEn support');
    return 'mailto:$supportEmail?subject=$subject';
  }
  static String get playStoreUrl =>
      'https://play.google.com/store/apps/details?id=$packageName';
}
