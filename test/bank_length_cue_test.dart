import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';

/// Guards the length cue per bank, against that bank's own chance level.
///
/// Chance is not a fixed number. It is (rows where one option is strictly the
/// longest / rows) / options, and not the mean of 1/options across rows. A row
/// whose maximum is tied gives the key a zero chance of being the unique
/// longest, so a bank where 87 percent of rows have a unique maximum has a
/// chance near 21.7 percent, not 25. A fixed ceiling is therefore strict in one
/// bank and asleep in another.
///
/// Red when the keyed option is the unique longest more often than
/// max(1.5 x chance, chance + 3 standard errors) - material and outside noise
/// at that bank's size - or, when ties are rare, less often than
/// min(0.5 x chance, chance - 3 standard errors), the inverted cue.
///
/// NO-CUE, TIE and PASS do not fail, and each says why in its own words.
void main() {
  final banks = [
    'turkce-anlam',
    'paragraf',
    'sozel-mantik',
    'mat-temel',
    'mat-problemler',
    'geometri',
  ];

  String judge(String bank, List<dynamic> qs) {
    final n = qs.length;
    final slots = ((qs.first as Map<String, dynamic>)['choices'] as List).length;
    var uniq = 0, longest = 0;
    for (final raw in qs) {
      final q = raw as Map<String, dynamic>;
      final lens = [for (final c in q['choices'] as List) (c as String).length];
      final mx = lens.reduce((a, b) => a > b ? a : b);
      if (lens.where((l) => l == mx).length != 1) continue;
      uniq++;
      if (lens[q['answer'] as int] == mx) longest++;
    }
    if (uniq == 0) {
      return 'NO-CUE $bank: every row ties for longest, so this bank has no '
          'length cue to measure and is not evidence either way';
    }
    final u = uniq / n;
    final chance = u / slots;
    final sd = math.sqrt(chance * (1 - chance) / n);
    final material = 1.5 * chance;
    final noise = chance + 3 * sd;
    final ceiling = material > noise ? material : noise;
    final floor =
        (0.5 * chance) < (chance - 3 * sd) ? 0.5 * chance : chance - 3 * sd;
    final obs = longest / n;
    final mult = obs / chance;
    final setBy = material > noise
        ? 'materiality (1.5x chance)'
        : 'noise (3 SE at n=$n)';
    final allowed = (ceiling * n).round();
    final floorRows = (floor * n).round();
    final rowsToChange = obs > ceiling
        ? longest - allowed
        : (u >= 0.5 && obs < floor ? floorRows - longest : 0);
    final base = '$bank n=$n slots=$slots '
        'chance=${(chance * 100).toStringAsFixed(1)}% '
        'ceiling=${(ceiling * 100).toStringAsFixed(1)}% set by $setBy '
        'observed=${(obs * 100).toStringAsFixed(1)}% = ${mult.toStringAsFixed(2)}x chance '
        'rows to change=$rowsToChange';
    if (obs > ceiling) {
      final over = (obs - ceiling) * n;
      if (over < 1) {
        return 'TIE $bank: $base, over by ${over.toStringAsFixed(2)} of a row - '
            'a coin flip, not a defect';
      }
      return 'RED $bank: $base';
    }
    if (u >= 0.5 && obs < floor) {
      final under = (floor - obs) * n;
      if (under < 1) {
        return 'TIE $bank: $base, under the floor of '
            '${(floor * 100).toStringAsFixed(1)}% by ${under.toStringAsFixed(2)} of a row';
      }
      return 'RED-FLOOR $bank: $base, floor=${(floor * 100).toStringAsFixed(1)}% - '
          'the key is never the longest option, so the cue is inverted';
    }
    return 'PASS $bank: $base';
  }

  test('no bank carries a length cue, in either direction', () {
    final reds = <String>[];
    for (final b in banks) {
      final qs = (jsonDecode(File('assets/questions/$b.json').readAsStringSync())
          as Map<String, dynamic>)['questions'] as List<dynamic>;
      final line = judge(b, qs);
      // ignore: avoid_print
      print(line);
      if (line.startsWith('RED')) reds.add(line);
    }
    expect(reds, isEmpty, reason: reds.join('\n'));
  });
}
