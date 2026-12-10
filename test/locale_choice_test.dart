import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dgsprep/l10n/locale_choice.dart';

void main() {
  test('an Arabic device opens the app in Arabic before any choice', () {
    expect(
      resolveStartingLocale(saved: null, device: const [Locale('ar', 'SA')]),
      const Locale('ar'),
    );
  });

  test('any other device opens in English', () {
    expect(
      resolveStartingLocale(saved: null, device: const [Locale('tr', 'TR')]),
      const Locale('en'),
    );
    expect(
      resolveStartingLocale(saved: null, device: const [Locale('en', 'US')]),
      const Locale('en'),
    );
  });

  test('the saved choice overrides the device language', () {
    expect(
      resolveStartingLocale(saved: 'en', device: const [Locale('ar', 'SA')]),
      const Locale('en'),
    );
    expect(
      resolveStartingLocale(saved: 'ar', device: const [Locale('tr', 'TR')]),
      const Locale('ar'),
    );
  });
}
