import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/ads/fullscreen_ads.dart';
import '../../core/config/free_tier.dart';
import '../../core/data/question_repository.dart';
import '../../core/models/question.dart';
import '../../core/services/pro_service.dart';
import '../../l10n/strings.dart';
import '../../widgets/ad_banner.dart';
import '../mock/mock_exam_page.dart';
import '../paywall/paywall_page.dart';
import '../quiz/quiz_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

const _tints = [
  Color(0xFFBF360C),
  Color(0xFF00838F),
  Color(0xFF5E35B1),
  Color(0xFF2E7D32),
  Color(0xFFC2185B),
  Color(0xFF1565C0),
];

class _HomePageState extends State<HomePage> {
  bool _isPro = false;
  bool _mockUsedToday = false;
  final Map<String, int> _done = {};
  final Map<String, int> _unlocked = {};
  String? _lastBank;
  int _best = -1;
  List<Subject> _subs = const [];

  static String _today() => DateTime.now().toIso8601String().substring(0, 10);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final pro = await ProService.isPro();
    final subs = await QuestionRepository.subjects();
    if (!mounted) return;
    final unlocks = <String, int>{
      for (final s in subs) s.id: await BankUnlocks.of(s.id),
    };
    setState(() {
      _isPro = pro;
      _subs = subs;
      for (final s in subs) {
        _done[s.id] = prefs.getInt('done_${s.id}') ?? 0;
        _unlocked[s.id] = unlocks[s.id] ?? 0;
      }
      _lastBank = prefs.getString('last_bank');
      _best = prefs.getInt('best_mock') ?? -1;
      _mockUsedToday = prefs.getString('mock_free_day') == _today();
    });
  }

  /// Questions this user can open: everything for Pro, otherwise the free
  /// part of each bank.
  Future<List<Question>> _openPool() async {
    final out = <Question>[];
    for (final s in _subs) {
      final bank = await QuestionRepository.bank(s.id);
      final freeCount = freeCountFor(s.count) + (_unlocked[s.id] ?? 0);
      out.addAll(_isPro ? bank : bank.take(freeCount));
    }
    return out;
  }

  Future<void> _openPaywall(
      [PaywallSource source = PaywallSource.settings]) async {
    await PaywallPage.open(context, source: source);
    _load();
  }

  Future<void> _quick() async {
    final pool = await _openPool()
      ..shuffle(Random());
    if (!mounted) return;
    await Navigator.of(context).push<bool>(MaterialPageRoute(
        builder: (_) => QuizPage(
            questions: pool.take(10).toList(),
            title: S.t('quickTitle'),
            quizId: 'quick')));
    // Natural transition: back home from a section.
    FullScreenAds.maybeShowInterstitial();
    _load();
  }

  /// Visible, strictly opt-in rewarded entry point on the home screen.
  /// A completed video permanently unlocks 10 locked questions in the
  /// current bank (last played, else the first bank that still has locks).
  Future<void> _watchBonusAd() async {
    // The last-played bank comes first, but a bank whose three videos are used
    // or whose last paid question is all that is left is skipped: an ad there
    // would buy nothing, and answering "the daily bonus is used" while another
    // bank still has room is a wrong answer, not a conservative one.
    Subject? target;
    var anyLocked = false;
    final ordered = [
      if (_lastBank != null) ..._subs.where((s) => s.id == _lastBank),
      ..._subs.where((s) => s.id != _lastBank),
    ];
    for (final s in ordered) {
      final open = _unlocked[s.id] ?? 0;
      if (s.count <= freeCountFor(s.count) + open) continue;
      anyLocked = true;
      final cap = s.count - freeCountFor(s.count);
      if (await BankUnlocks.grantsLeft(s.id) <= 0) continue;
      if (BankUnlocks.roomFor(cap, open) <= 0) continue;
      target = s;
      break;
    }
    if (target == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(S.t(anyLocked ? 'dailyBonusUsed' : 'allBanksUnlocked'))));
      return;
    }
    final cap = target.count - freeCountFor(target.count);
    var earned = false;
    final shown = await FullScreenAds.showRewarded(onEarned: () {
      earned = true;
    });
    if (!mounted) return;
    if (earned) {
      final g = await BankUnlocks.grant(target.id, 10, cap);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(S.t('unlockDone',
              {'n': '$g', 'bank': S.t(target.titleKey)}))));
      _load();
    } else if (!shown) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(S.t('adNotReady'))));
    }
  }

  Future<void> _startMock() async {
    if (!_isPro && _mockUsedToday) return _openPaywall(PaywallSource.mock);
    final pool = await _openPool()
      ..shuffle(Random());
    if (!_isPro) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('mock_free_day', _today());
    }
    if (!mounted) return;
    await Navigator.of(context).push<bool>(MaterialPageRoute(
        builder: (_) => MockExamPage(
            questions: pool.take(50).toList(),
            title: S.t('mockShort'),
            quizId: 'mock',
            timeLimit: const Duration(minutes: 60))));
    // Natural transition: back home from a section.
    FullScreenAds.maybeShowInterstitial();
    _load();
  }

  Future<void> _startBank(Subject s) async {
    final qs = await QuestionRepository.bank(s.id);
    if (!mounted) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('last_bank', s.id);
    if (!mounted) return;
    final done = _done[s.id] ?? 0;
    // Natural transition: opening a bank. Caps (3-min gap, 4/day, 60s
    // no-stack) keep this from firing on every tap.
    FullScreenAds.maybeShowInterstitial();
    await Navigator.of(context).push<bool>(MaterialPageRoute(
        builder: (_) => QuizPage(
              questions: qs,
              title: S.t(s.titleKey),
              quizId: s.id,
              startIndex: done >= qs.length ? 0 : done,
              freeLimit:
                  _isPro ? null : freeCountFor(s.count) + (_unlocked[s.id] ?? 0),
            )));
    // Natural transition: back home from a section.
    FullScreenAds.maybeShowInterstitial();
    _load();
  }

  IconData _icon(String name) => switch (name) {
        'spellcheck' || 'text_fields' => Icons.text_fields_rounded,
        'menu_book' || 'article' => Icons.article_rounded,
        'psychology' => Icons.psychology_rounded,
        'calculate' => Icons.calculate_rounded,
        'school' => Icons.functions_rounded,
        'fact_check' => Icons.change_history_rounded,
        'architecture' => Icons.architecture,
        'functions' => Icons.functions,
        _ => Icons.category_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final total = _subs.fold<int>(0, (a, s) => a + s.count);
    final done = _subs.fold<int>(
        0, (a, s) => a + min(_done[s.id] ?? 0, s.count));
    return Scaffold(
      appBar: AppBar(title: Text(S.t('appTitle'))),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF8A2A0B), Color(0xFFD9541A)],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          SizedBox(
                            width: 84,
                            height: 84,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                SizedBox.expand(
                                  child: CircularProgressIndicator(
                                    value: total == 0 ? 0 : done / total,
                                    strokeWidth: 9,
                                    strokeCap: StrokeCap.round,
                                    color: const Color(0xFFFFC440),
                                    backgroundColor: Colors.white24,
                                  ),
                                ),
                                Text(
                                    '${done > 0 ? ((done / total) * 100).ceil().clamp(1, 100) : 0}%',
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w800)),
                              ],
                            ),
                          ),
                          const SizedBox(width: 18),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(S.t('yourProgress'),
                                    style: const TextStyle(
                                        color: Color(0xFFFFE2CF),
                                        fontSize: 14)),
                                const SizedBox(height: 4),
                                Text('$done / $total',
                                    textDirection: TextDirection.ltr,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 28,
                                        fontWeight: FontWeight.w800)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      FilledButton.icon(
                        onPressed: _subs.isEmpty ? null : _quick,
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF8A2A0B),
                        ),
                        icon: const Icon(Icons.bolt_rounded),
                        label: Text(S.t('quickStart')),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  child: ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    leading: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFF5E35B1).withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.timer_rounded,
                          color: Color(0xFF5E35B1)),
                    ),
                    title: Text(S.t('mockShort'),
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(!_isPro && _mockUsedToday
                        ? S.t('mockUsed')
                        : (_best >= 0
                            ? '${S.t('mockDesc')} · ${S.t('best')} $_best%'
                            : S.t('mockDesc'))),
                    trailing: Icon(
                        !_isPro && _mockUsedToday
                            ? Icons.lock_outline_rounded
                            : Icons.chevron_right_rounded,
                        color: cs.primary),
                    onTap: _subs.isEmpty ? null : _startMock,
                  ),
                ),
                if (!_isPro) ...[
                  const SizedBox(height: 14),
                  Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 6),
                      leading: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: const Color(0xFF2E7D32).withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.play_circle_outline_rounded,
                            color: Color(0xFF2E7D32)),
                      ),
                      title: Text(S.t('homeBonusTitle'),
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(S.t('homeBonusBody')),
                      trailing:
                          Icon(Icons.chevron_right_rounded, color: cs.primary),
                      onTap: _watchBonusAd,
                    ),
                  ),
                ],
                const SizedBox(height: 22),
                Text(S.t('banks'),
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                for (final (i, s) in _subs.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => _startBank(s),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: _tints[i % _tints.length]
                                      .withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(_icon(s.icon),
                                    color: _tints[i % _tints.length]),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(S.t(s.titleKey),
                                        style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700)),
                                    const SizedBox(height: 4),
                                    Text(
                                        '${min(_done[s.id] ?? 0, s.count)} / ${s.count}',
                                        textDirection: TextDirection.ltr,
                                        style: TextStyle(
                                            fontSize: 13,
                                            color: cs.onSurfaceVariant)),
                                    const SizedBox(height: 8),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(6),
                                      child: LinearProgressIndicator(
                                        value: s.count == 0
                                            ? 0
                                            : min(_done[s.id] ?? 0, s.count) /
                                                s.count,
                                        minHeight: 6,
                                        color: _tints[i % _tints.length],
                                        backgroundColor: _tints[i % _tints.length]
                                            .withValues(alpha: 0.15),
                                      ),
                                    ),
                                    if (!_isPro &&
                                        s.count >
                                            freeCountFor(s.count) +
                                                (_unlocked[s.id] ?? 0)) ...[
                                      const SizedBox(height: 6),
                                      Row(
                                        children: [
                                          Icon(Icons.lock_outline_rounded,
                                              size: 14,
                                              color: cs.onSurfaceVariant),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              () {
                                                final u = _unlocked[s.id] ?? 0;
                                                final free = freeCountFor(s.count);
                                                final locked = s.count -
                                                    free -
                                                    u;
                                                final base = S.t('bankFreeOf')
                                                    .replaceAll(
                                                        '{n}', '$free');
                                                final lock = locked > 0
                                                    ? S.t('lockedCount',
                                                        {'n': '$locked'})
                                                    : '';
                                                if (u <= 0) {
                                                  return lock.isEmpty
                                                      ? base
                                                      : '$base · $lock';
                                                }
                                                final unl = S.t(
                                                    'unlockedCount',
                                                    {'n': '$u'});
                                                return lock.isEmpty
                                                    ? '$base · $unl'
                                                    : '$base · $unl · $lock';
                                              }(),
                                              style: TextStyle(
                                                  fontSize: 12,
                                                  color: cs.onSurfaceVariant),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              Icon(Icons.chevron_right_rounded,
                                  color: cs.onSurfaceVariant),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                if (!_isPro)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                        S.t('freeNote'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 13, color: cs.onSurfaceVariant)),
                  ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(S.t('questionsEnglishNote'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 12, color: cs.onSurfaceVariant)),
                ),
              ],
            ),
          ),
          AdBanner(isPro: _isPro),
        ],
      ),
    );
  }
}
