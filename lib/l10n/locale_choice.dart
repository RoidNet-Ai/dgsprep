import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'strings.dart';

/// The language the app opens in.
///
/// The saved choice wins, so the in-app toggle overrides everything from the
/// moment it is used. Before the user has ever picked one, the device language
/// decides when the app has a table for it: an Arabic phone opens in Arabic.
Locale resolveStartingLocale({String? saved, required List<Locale> device}) {
  if (saved == 'ar' || saved == 'en') return Locale(saved!);
  for (final l in device) {
    if (l.languageCode == 'ar') return const Locale('ar');
  }
  return const Locale('en');
}

/// Reads the saved language and resolves the opening locale.
Future<Locale> startingLocale() async {
  final prefs = await SharedPreferences.getInstance();
  return resolveStartingLocale(
    saved: prefs.getString(uiLangKey),
    device: WidgetsBinding.instance.platformDispatcher.locales,
  );
}
