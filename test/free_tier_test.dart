import 'package:flutter_test/flutter_test.dart';
import 'package:dgsprep/core/config/free_tier.dart';

void main() {
  test('free allowance is 35% of a bank, rounded, capped at 100', () {
    expect(kFreeQuestionsPerBank, 100);
    expect(freeCountFor(24000), 100);
    expect(freeCountFor(339), 100);
    expect(freeCountFor(101), 35);
    expect(freeCountFor(100), 35);
    expect(freeCountFor(286), 100);
    expect(freeCountFor(60), 21);
    expect(freeCountFor(20), 7);
    expect(freeCountFor(0), 0);
  });
}
