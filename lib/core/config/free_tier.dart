import 'package:shared_preferences/shared_preferences.dart';

/// Free versus Pro split.
///
/// The free allowance is 35% of every bank, rounded and capped at
/// [kFreeQuestionsPerBank], the share the owner set for every app: the first
/// [freeCountFor] questions of a bank are open to everyone, the rest is Pro. Practice is capped at [kFreePracticePerDay]
/// answers a day. Pro opens the rest of each bank, unlimited practice,
/// unlimited timed mocks and removes all ads. One timed mock per day is free.
const int kFreeQuestionsPerBank = 100;

/// Questions a free user may open in a bank of [n] questions: 35% of the bank,
/// rounded to the nearest question and capped at [kFreeQuestionsPerBank].
/// Integer arithmetic on purpose: (n * 0.35).round() turns 10 into 3, because
/// 0.35 is stored as 0.34999... and 3.5 then rounds down.
int freeCountFor(int n) {
  if (n <= 0) return 0;
  final c = (n * 35 + 50) ~/ 100;
  return c < kFreeQuestionsPerBank ? c : kFreeQuestionsPerBank;
}
const int kFreeMocksPerDay = 1;
const int kFreePracticePerDay = 25;

/// Counts practice answers per day (mock exams have their own daily limit).
class PracticeCounter {
  PracticeCounter._();

  static const _dayKey = 'practice_day';
  static const _countKey = 'practice_count';
  static const _bonusKey = 'practice_bonus';
  static const _videosKey = 'practice_bonus_videos';

  /// Rewarded videos one day may pay out. Without a ceiling the +10 could be
  /// repeated all day and the daily practice limit would never bind.
  static const int kAdBonusVideosPerDay = 3;

  static String _today() {
    final n = DateTime.now();
    return '${n.year}-${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}';
  }

  static Future<int> today() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString(_dayKey) != _today()) return 0;
    return prefs.getInt(_countKey) ?? 0;
  }

  /// Extra answers granted today by a rewarded ad. Opt-in only.
  static Future<int> bonus() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString(_dayKey) != _today()) return 0;
    return prefs.getInt(_bonusKey) ?? 0;
  }

  /// Videos still worth offering today. Zero means an ad buys nothing, so the
  /// screen offers none.
  static Future<int> videosLeft() async {
    final prefs = await SharedPreferences.getInstance();
    final used = prefs.getString(_dayKey) == _today()
        ? (prefs.getInt(_videosKey) ?? 0)
        : 0;
    final left = kAdBonusVideosPerDay - used;
    return left > 0 ? left : 0;
  }

  /// Grants [n] extra answers for today unless the day's video ceiling is
  /// reached, in which case nothing is granted and zero comes back.
  static Future<int> grantBonus(int n) async {
    final prefs = await SharedPreferences.getInstance();
    final fresh = prefs.getString(_dayKey) == _today();
    final b = fresh ? (prefs.getInt(_bonusKey) ?? 0) : 0;
    final v = fresh ? (prefs.getInt(_videosKey) ?? 0) : 0;
    if (v >= kAdBonusVideosPerDay) return 0;
    await prefs.setString(_dayKey, _today());
    await prefs.setInt(_bonusKey, b + n);
    await prefs.setInt(_videosKey, v + 1);
    return b + n;
  }

  static Future<int> bump() async {
    final prefs = await SharedPreferences.getInstance();
    final n = prefs.getString(_dayKey) == _today()
        ? (prefs.getInt(_countKey) ?? 0)
        : 0;
    await prefs.setString(_dayKey, _today());
    await prefs.setInt(_countKey, n + 1);
    return n + 1;
  }
}

/// The most questions a bank's rewarded videos may open in one day: 40% of
/// the bank's paid questions, and never the whole bank. Videos stop paying out
/// at whichever limit is lower.
int rewardedLimitFor(int cap) {
  if (cap <= 1) return 0;
  final pct = cap * 40 ~/ 100;
  final allButOne = cap - 1;
  return pct < allButOne ? pct : allButOne;
}

/// Per-bank question unlocks earned from rewarded ads. Each completed video
/// advances that bank's free gate by the granted amount FOR THAT DAY ONLY:
/// the unlocks reset every day and the gate returns to its base state.
class BankUnlocks {
  BankUnlocks._();

  static const _dayKey = 'unlock_day';

  static String _key(String bankId) => 'unlock_$bankId';

  static String _today() {
    final n = DateTime.now();
    return '${n.year}-${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}';
  }

  static Future<int> of(String bankId) async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString(_dayKey) != _today()) return 0;
    return prefs.getInt(_key(bankId)) ?? 0;
  }

  /// Grants up to [n] unlocks for today, capped at [cap]; returns the
  /// actual grant.
  /// Videos one bank may reward in one day. The page promises +10 questions
  /// per video per bank per day; without a ceiling a user could watch their way
  /// through a whole small bank and never need Pro.
  static const int kAdGrantsPerBankPerDay = 3;

  static String _videoKey(String bankId) => 'grants_$bankId';
  /// Videos still available today for [bankId]. The screen asks this before it
  /// offers an ad, so no ad ever plays for zero questions.
  static Future<int> grantsLeft(String bankId) async {
    final prefs = await SharedPreferences.getInstance();
    final videos = prefs.getString(_dayKey) == _today()
        ? (prefs.getInt(_videoKey(bankId)) ?? 0)
        : 0;
    final left = kAdGrantsPerBankPerDay - videos;
    return left > 0 ? left : 0;
  }

  /// Paid questions a video can still open in a bank with [cap] paid questions
  /// of which [unlocked] are already open today. Zero means an ad buys nothing.
  static int roomFor(int cap, int unlocked) {
    final limit = rewardedLimitFor(cap);
    final room = limit - unlocked;
    return room > 0 ? room : 0;
  }

  /// Grants up to [n] unlocks for today. [cap] is the number of paid questions
  /// in the bank; one of them always stays locked, so the bank is never fully
  /// open without Pro, and at most [kAdGrantsPerBankPerDay] videos count in one
  /// bank in one day.
  static Future<int> grant(String bankId, int n, int cap) async {
    final prefs = await SharedPreferences.getInstance();
    final fresh = prefs.getString(_dayKey) == _today();
    final cur = fresh ? (prefs.getInt(_key(bankId)) ?? 0) : 0;
    final videos = fresh ? (prefs.getInt(_videoKey(bankId)) ?? 0) : 0;
    if (videos >= kAdGrantsPerBankPerDay) return 0;
    final limit = rewardedLimitFor(cap);
    final room = limit - cur;
    final add = room <= 0 ? 0 : n.clamp(0, room);
    if (add > 0) {
      await prefs.setString(_dayKey, _today());
      await prefs.setInt(_key(bankId), cur + add);
      await prefs.setInt(_videoKey(bankId), videos + 1);
    }
    return add;
  }
}
