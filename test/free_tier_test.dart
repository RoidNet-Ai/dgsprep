import 'package:flutter_test/flutter_test.dart';
import 'package:dgsprep/core/config/free_tier.dart';

void main() {
  test('free allowance is a fixed 100 questions per bank, not a share', () {
    expect(kFreeQuestionsPerBank, 100);
    expect(freeCountFor(24000), 100);
    expect(freeCountFor(339), 100);
    expect(freeCountFor(101), 100);
    expect(freeCountFor(100), 100);
    // A bank smaller than the allowance is fully free.
    expect(freeCountFor(60), 60);
  });
}
