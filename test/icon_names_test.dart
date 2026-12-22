import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Regression guard: an icon name the data names but the switch has no arm for
/// falls through to the default, so the card draws a placeholder glyph instead
/// of the one the data asked for, and nothing fails.
void main() {
  test('every icon name in the data has an arm in the icon switch', () {
    final names = <String>{};
    void walk(Object? node) {
      if (node is Map) {
        for (final entry in node.entries) {
          if (entry.key == 'icon' && entry.value is String) {
            names.add(entry.value as String);
          } else {
            walk(entry.value);
          }
        }
      } else if (node is List) {
        for (final item in node) {
          walk(item);
        }
      }
    }

    for (final file in Directory('assets')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.json'))) {
      walk(jsonDecode(file.readAsStringSync()));
    }
    expect(names, isNotEmpty, reason: 'no icon names in assets/');

    final src = File('lib/features/home/home_page.dart').readAsStringSync();
    final start = src.indexOf('IconData _icon(String name)');
    expect(start, isNonNegative, reason: 'the icon switch moved; point this guard at it');
    final body = src.substring(start, src.indexOf('};', start));
    final arms = RegExp(r"'([^'\\]+)'\s*=>")
        .allMatches(body)
        .map((m) => m.group(1)!)
        .toSet();

    for (final name in names) {
      expect(arms, contains(name),
          reason: "icon '$name' has no arm in _icon(), so it draws the default");
    }
  });
}
