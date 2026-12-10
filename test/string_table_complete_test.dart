// The completeness guard, shared from roidnet_qa_guards. This app's table is
// keyed by key with a locale map inside, so it is transposed here before the
// guard sees it. Turkish is the source language.
import 'package:flutter_test/flutter_test.dart';
import 'package:roidnet_qa_guards/string_table.dart';

import 'package:dgsprep/l10n/strings.dart';

void main() {
  final byLocale = <String, Map<String, String>>{};
  for (final e in S.debugTables.entries) {
    for (final l in e.value.entries) {
      (byLocale[l.key] ??= {})[e.key] = l.value;
    }
  }

  test('the table is transposed from every locale it holds', () {
    expect(byLocale.keys.toSet(), {'tr', 'ar', 'en'});
  });

  test('every locale carries every Turkish key', () {
    final missing = missingKeysByLocale(byLocale, reference: 'tr');
    expect(missing, isEmpty, reason: describeGaps(missing));
  });

  test('no locale holds a blank value', () {
    final blank = blankValuesByLocale(byLocale);
    expect(blank, isEmpty, reason: describeGaps(blank));
  });
}
