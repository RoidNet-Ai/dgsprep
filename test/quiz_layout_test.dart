import 'package:flutter_test/flutter_test.dart';
import 'package:dgsprep/core/quiz_layout.dart';

void main() {
  test('laidOut rotates choices and tracks the answer', () {
    const choices = ['a', 'b', 'c', 'd'];
    for (var i = 0; i < 12; i++) {
      final shown = laidOut(choices, i);
      final ans = laidOutAnswer(0, 4, i);
      expect(shown[ans], 'a');
      expect(shown.toSet().length, 4);
    }
  });

  test('authored index-0 answers spread evenly across positions', () {
    final counts = [0, 0, 0, 0];
    for (var i = 0; i < 100; i++) {
      counts[laidOutAnswer(0, 4, i)]++;
    }
    expect(counts, [25, 25, 25, 25]);
  });
}
