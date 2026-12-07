import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final banks = ['turkce-anlam', 'paragraf', 'sozel-mantik', 'mat-temel', 'mat-problemler', 'geometri'];
  late Map<String, List<dynamic>> data;

  setUpAll(() {
    data = {
      for (final b in banks)
        b: (jsonDecode(File('assets/questions/$b.json').readAsStringSync())
            as Map<String, dynamic>)['questions'] as List<dynamic>,
    };
  });

  test('six banks of at least 25 questions each', () {
    for (final b in banks) {
      expect(data[b]!.length, greaterThanOrEqualTo(25), reason: b);
    }
  });

  test('ids unique; 4 choices; answer in range; explanation non-empty', () {
    final ids = <String>{};
    for (final b in banks) {
      for (final q in data[b]!) {
        expect(ids.add(q['id'] as String), isTrue, reason: q['id']);
        expect((q['choices'] as List).length, 4, reason: q['id']);
        expect(q['answer'] as int, inInclusiveRange(0, 3), reason: q['id']);
        expect((q['explanation'] as String).trim().isNotEmpty, isTrue,
            reason: q['id']);
        expect((q['q'] as String).trim().isNotEmpty, isTrue, reason: q['id']);
      }
    }
    expect(ids.length, 1001);
  });

  test('longest-answer bias under 40% (unique-longest-correct)', () {
    var bias = 0, total = 0;
    for (final b in banks) {
      for (final q in data[b]!) {
        total++;
        final lens = [for (final c in q['choices'] as List) (c as String).length];
        final mx = lens.reduce((a, c) => a > c ? a : c);
        if (lens.where((l) => l == mx).length == 1 &&
            lens[q['answer'] as int] == mx) {
          bias++;
        }
      }
    }
    expect(bias / total, lessThanOrEqualTo(0.40),
        reason: '$bias/$total uniquely-longest-correct');
  });

  test('manifest lists all six banks', () {
    final m = jsonDecode(File('assets/questions/manifest.json').readAsStringSync())
        as Map<String, dynamic>;
    final ids = [for (final c in m['categories'] as List) c['id'] as String];
    expect(ids, containsAll(banks));
  });
}
