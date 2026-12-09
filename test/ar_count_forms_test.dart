import 'package:flutter_test/flutter_test.dart';
import 'package:dgsprep/l10n/strings.dart';

void main() {
  setUp(() => S.lang = 'ar');
  tearDown(() => S.lang = 'en');

  test('unlock counts use the Arabic question forms', () {
    expect(S.t('unlockedCount', {'n': '1'}), 'مفتوحة اليوم: سؤال واحد');
    // after a colon the count is appositive, so the nominative dual is right
    expect(S.t('unlockedCount', {'n': '2'}), 'مفتوحة اليوم: سؤالان');
    expect(S.t('unlockedCount', {'n': '4'}), 'مفتوحة اليوم: 4 أسئلة');
    expect(S.t('unlockedCount', {'n': '12'}), 'مفتوحة اليوم: 12 سؤالًا');
    expect(S.t('lockedCount', {'n': '3'}), 'مقفلة: 3 أسئلة');
    final done = S.t('unlockDone', {'n': '2', 'bank': 'المنطق اللفظي'});
    expect(done.contains('سؤالين'), isTrue, reason: done);
    expect(done.contains('سؤالان'), isFalse, reason: done);
  });
}
