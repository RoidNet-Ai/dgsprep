import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:dgsprep/core/config/free_tier.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('the free tier is 35 percent of the bank, rounded, capped at 100', () {
    expect(freeCountFor(0), 0);
    expect(freeCountFor(10), 4);
    expect(freeCountFor(40), 14);
    expect(freeCountFor(400), 100);
    expect(freeCountFor(2000), 100);
  });

  test('rewarded videos stop at 40 percent of the paid questions', () async {
    // 40 questions, 14 free, 26 paid: 40% of 26 is 10, so the first video
    // grants 10 and later videos that day buy nothing even though three are
    // allowed.
    expect(rewardedLimitFor(26), 10);
    expect(await BankUnlocks.grant('bank', 10, 26), 10);
    expect(await BankUnlocks.grant('bank', 10, 26), 0);
    expect(await BankUnlocks.grant('bank', 10, 26), 0);
    expect(await BankUnlocks.of('bank'), 10);
  });

  test('a small bank cannot be opened by repeated videos', () async {
    // 10 paid questions: 40% is 4, so three videos open 4 and six stay locked.
    var total = 0;
    for (var i = 0; i < 3; i++) {
      total += await BankUnlocks.grant('small', 10, 10);
    }
    expect(total, 4);
    expect(await BankUnlocks.grant('small', 10, 10), 0);
    expect(await BankUnlocks.of('small'), 4);
    expect(BankUnlocks.roomFor(10, 4), 0, reason: 'the small bank stays shut');
  });

  test('a bank with one paid question gives nothing', () async {
    expect(await BankUnlocks.grant('tiny', 10, 1), 0);
  });

  test('the day rolls over', () async {
    await BankUnlocks.grant('bank', 10, 26);
    SharedPreferences.setMockInitialValues({
      'unlock_day': '2000-1-1',
      'unlock_bank': 10,
      'grants_bank': 3,
    });
    expect(await BankUnlocks.of('bank'), 0);
    expect(await BankUnlocks.grant('bank', 10, 26), 10);
  });
}
