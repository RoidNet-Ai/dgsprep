import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('EN/AR string tables cover the same keys and are non-empty', () {
    final src = File('lib/l10n/strings.dart').readAsStringSync();
    final entryRe = RegExp(r"'(\w+)':\s*\{'en':");
    final keys = entryRe.allMatches(src).map((m) => m.group(1)!).toSet();
    expect(keys.length, greaterThan(30));
    for (final key in keys) {
      final enRe = RegExp("'$key': \\{'en': '((?:[^'\\\\]|\\\\.)*)'");
      final arRe = RegExp("'$key': \\{'en': '(?:[^'\\\\]|\\\\.)*', 'ar': '((?:[^'\\\\]|\\\\.)*)'");
      expect(enRe.hasMatch(src), isTrue, reason: '$key missing en');
      final ar = arRe.firstMatch(src);
      expect(ar, isNotNull, reason: '$key missing ar');
      expect(ar!.group(1)!.trim().isNotEmpty, isTrue, reason: '$key ar empty');
      expect(enRe.firstMatch(src)!.group(1)!.trim().isNotEmpty, isTrue,
          reason: '$key en empty');
    }
  });

  test('no deprecated material import', () {
    final libFiles = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'));
    for (final f in libFiles) {
      expect(f.readAsStringSync().contains("package:flutter/material.dart"),
          isFalse,
          reason: f.path);
    }
  });

  test('no ad-free or superlative claims in UI strings', () {
    final src = File('lib/l10n/strings.dart').readAsStringSync().toLowerCase();
    for (final bad in [
      'ad-free', 'ad free', 'remove ads', 'no ads',
      'بدون إعلانات', 'إزالة الإعلانات', 'best app', 'أفضل تطبيق',
    ]) {
      expect(src.contains(bad), isFalse, reason: 'forbidden: $bad');
    }
  });
}
