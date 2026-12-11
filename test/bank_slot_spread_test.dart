import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards where the authored key sits inside its own option list.
///
/// quiz_layout_test.dart proves the rotation function spreads positions at
/// runtime; this file proves the bank itself does not hand the rotation a
/// skewed input, which is a different claim. A bank regenerated with every key
/// at index 0 passes the rotation test and fails here.
void main() {
  final banks = [
    'turkce-anlam',
    'paragraf',
    'sozel-mantik',
    'mat-temel',
    'mat-problemler',
    'geometri',
  ];
  final data = <String, List<dynamic>>{
    for (final b in banks)
      b: (jsonDecode(File('assets/questions/$b.json').readAsStringSync())
          as Map<String, dynamic>)['questions'] as List<dynamic>,
  };

  void spread(List<dynamic> qs, String label) {
    final counts = List<int>.filled(4, 0);
    for (final q in qs) {
      final i = (q as Map<String, dynamic>)['answer'] as int;
      counts[i]++;
    }
    final expected = qs.length / 4;
    for (var s = 0; s < 4; s++) {
      expect(counts[s], greaterThanOrEqualTo(expected * 0.5),
          reason: '$label slot $s is starved: $counts');
      expect(counts[s], lessThanOrEqualTo(expected * 1.5),
          reason: '$label slot $s is overloaded: $counts');
    }
  }

  test('every bank spreads its authored keys across all four slots', () {
    for (final b in banks) {
      expect(data[b]!.length, greaterThanOrEqualTo(25), reason: b);
      spread(data[b]!, b);
    }
  });

  test('the six banks together spread their keys across all four slots', () {
    spread([for (final b in banks) ...data[b]!], 'all banks');
  });
}
