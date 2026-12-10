import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:dgsprep/l10n/strings.dart';

/// Turkish is a real UI language now, not a fallback, and the practice
/// questions stay Turkish by design, which is why the table itself is exempt.
void main() {
  test('Turkish covers every key with the same placeholders', () {
    final src = File('lib/l10n/strings.dart').readAsStringSync();
    final keys = RegExp(r"^    '([^']+)': \{'en':", multiLine: true)
        .allMatches(src)
        .map((m) => m.group(1)!)
        .toList();
    expect(keys.length, greaterThan(100));
    final ph = RegExp(r'\{[a-z]+\}');
    S.lang = 'en';
    final en = {for (final k in keys) k: S.t(k)};
    S.lang = 'tr';
    for (final k in keys) {
      final tr = S.t(k);
      expect(tr.trim(), isNotEmpty, reason: k);
      expect(tr, isNot('$k'), reason: 'key echoes itself: $k');
      expect(ph.allMatches(tr).map((m) => m.group(0)).toSet(),
          ph.allMatches(en[k]!).map((m) => m.group(0)).toSet(),
          reason: 'placeholders differ: $k');
    }
    S.lang = 'en';
  });

  test('the Turkish table is not the English one copied over', () {
    final src = File('lib/l10n/strings.dart').readAsStringSync();
    // Names that are the same word in both languages.
    // The product name, the brand tag, and the bank names: the banks are
    // Turkish exam topics, so their names are Turkish in every language.
    const sameInBoth = {
      'proTag', 'pwColPro', 'pwDFree', 'question', 'appTitle',
      'subTurkceAnlam', 'subParagraf', 'subSozelMantik', 'subMatTemel',
      'subMatProblemler', 'subGeometri',
    };
    final keys = RegExp(r"^    '([^']+)': \{'en':", multiLine: true)
        .allMatches(src)
        .map((m) => m.group(1)!)
        .toList();
    S.lang = 'en';
    final en = {for (final k in keys) k: S.t(k)};
    S.lang = 'tr';
    final same = [
      for (final k in keys)
        if (!sameInBoth.contains(k) && S.t(k) == en[k]) k
    ];
    S.lang = 'en';
    expect(same, isEmpty, reason: 'still English: $same');
  });
}
