import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';

/// Guards the length cue per bank, against that bank's own chance level.
///
/// Chance is (rows where one option is strictly the longest / rows) / options,
/// and not the mean of 1/options across rows. A row whose maximum is tied gives
/// the key a zero chance of being the unique longest, so a bank where 87 percent
/// of rows have a unique maximum has a chance near 21.7 percent, not 25. A fixed
/// ceiling is therefore strict in one bank and asleep in another.
///
/// Red when the keyed option is the unique longest more often than
/// max(1.5 x chance, chance + 3 standard errors) - material and outside noise
/// at that bank's size - or, when ties are rare, less often than
/// min(0.5 x chance, chance - 3 standard errors), the inverted cue.
///
/// NO-CUE, SMALL, TIE, PASS and BOUND do not fail, and each says why in its own
/// words. SMALL is for a bank with fewer than thirty unique-maximum rows: at
/// that size the three-sigma band is wider than any bias worth acting on, so a
/// twenty-row bank can read twice chance and still pass. Printing a verdict
/// there would be pretending, so the guard prints the multiple and says the
/// bank is too short to judge instead.
///
/// BOUND is for a bank that cannot reach the band by editing: the only options
/// are words that cannot be lengthened without changing what they mean. It is
/// read from test/bank_length_cue_bounds.json, one entry per bank carrying the
/// observed rate, the chance, the row count and a sentence of reason, and the
/// verdict prints the recorded numbers beside the measured ones. An entry that
/// no longer matches the content prints STALE, so an exemption cannot quietly
/// outlive the bank it was written for. A bank with no entry is never exempt.
void main() {
  final banks = [
    'turkce-anlam',
    'paragraf',
    'sozel-mantik',
    'mat-temel',
    'mat-problemler',
    'geometri',
  ];

  Map<String, dynamic> bounds() {
    final f = File('test/bank_length_cue_bounds.json');
    if (!f.existsSync()) return {};
    final raw = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
    final out = <String, dynamic>{};
    for (final e in (raw['banks'] as List<dynamic>)) {
      final m = e as Map<String, dynamic>;
      out[m['bank'] as String] = m;
    }
    return out;
  }

  String judge(String bank, List<dynamic> qs, Map<String, dynamic> exempt) {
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

    if (uniq < 30) {
      return 'SMALL $bank: $base, only $uniq unique-maximum rows - too few to '
          'judge either way';
    }
    if (obs > ceiling) {
      final over = (obs - ceiling) * n;
      if (over < 1) {
        return 'TIE $bank: $base, over by ${over.toStringAsFixed(2)} of a row - '
            'a coin flip, not a defect';
      }
      final e = exempt[bank];
      if (e != null) {
        final recObs = (e['observed'] as num).toDouble();
        final recChance = (e['chance'] as num).toDouble();
        final drift = ((obs - recObs) * n).abs();
        final stale = drift >= 1 || ((chance - recChance).abs() * n).abs() >= 1;
        return 'BOUND $bank: $base, reviewed at '
            '${(recObs * 100).toStringAsFixed(1)}% against a chance of '
            '${(recChance * 100).toStringAsFixed(1)}% - ${e['reason']}'
            '${stale ? ' [STALE: the entry no longer matches the content, it drifts by ${drift.toStringAsFixed(1)} rows of observed rate]' : ''}';
      }
      return 'RED $bank: $base';
    }
    if (u >= 0.5 && obs < floor) {
      final under = (floor - obs) * n;
      if (under < 1) {
        return 'TIE $bank: $base, under the floor of '
            '${(floor * 100).toStringAsFixed(1)}% by ${under.toStringAsFixed(2)} of a row';
      }
      final e = exempt[bank];
      if (e != null) {
        return 'BOUND $bank: $base, floor=${(floor * 100).toStringAsFixed(1)}% - '
            '${e['reason']}';
      }
      return 'RED-FLOOR $bank: $base, floor=${(floor * 100).toStringAsFixed(1)}% - '
          'the key is never the longest option, so the cue is inverted';
    }
    return 'PASS $bank: $base';
  }

  test('no bank carries a length cue, in either direction', () {
    final exempt = bounds();
    final reds = <String>[];
    for (final b in banks) {
      final qs = (jsonDecode(File('assets/questions/$b.json').readAsStringSync())
          as Map<String, dynamic>)['questions'] as List<dynamic>;
      final line = judge(b, qs, exempt);
      // ignore: avoid_print
      print(line);
      if (line.startsWith('RED')) reds.add(line);
    }
    for (final b in exempt.keys) {
      if (!banks.contains(b)) {
        // ignore: avoid_print
        print('NOTE $b has a bounds entry but is not a bank this guard measures');
      }
    }
    expect(reds, isEmpty, reason: reds.join('\n'));
  });
}
