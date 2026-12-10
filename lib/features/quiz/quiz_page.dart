import '../../core/ads/native_ad_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/ads/fullscreen_ads.dart';
import '../../core/services/pro_service.dart';

import '../../core/models/question.dart';
import '../../core/quiz_layout.dart';
import '../../core/config/free_tier.dart';
import '../../l10n/strings.dart';
import '../../widgets/choice_tile.dart';
import '../paywall/paywall_page.dart';

/// One practice session. Answer positions stay as authored in the banks
/// (rotated by [laidOut]); progress is saved per bank as `done_<quizId>`.
/// When [freeLimit] is set, the session stops at that question with a clear
/// unlock screen instead of hiding the bank behind a lock up front.
class QuizPage extends StatefulWidget {
  const QuizPage({
    super.key,
    required this.questions,
    required this.title,
    required this.quizId,
    this.startIndex = 0,
    this.freeLimit,
  });

  final List<Question> questions;
  final String title;
  final String quizId;
  final int startIndex;
  final int? freeLimit;

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  late int _index = widget.startIndex.clamp(0, widget.questions.length - 1);
  int _score = 0;
  int _answered = 0;
  int? _picked;
  bool _done = false;
  bool _interShown = false;
  int _dailyBonus = 0;
  late int? _freeLimit = widget.freeLimit;

  @override
  void initState() {
    super.initState();
    FullScreenAds.preloadInterstitial();
    PracticeCounter.bonus().then((b) {
      if (mounted) setState(() => _dailyBonus = b);
    });
  }

  bool get _atGate => _freeLimit != null && _index >= _freeLimit!;

  Future<void> _save(int doneCount) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'done_${widget.quizId}';
    if ((prefs.getInt(key) ?? 0) < doneCount) await prefs.setInt(key, doneCount);
  }

  Future<void> _next() async {
    if (_index + 1 < widget.questions.length) {
      setState(() {
        _index++;
        _picked = null;
      });
    } else {
      final pct = _answered == 0 ? 0 : (100 * _score / _answered).round();
      final prefs = await SharedPreferences.getInstance();
      final key = 'best_${widget.quizId}';
      if ((prefs.getInt(key) ?? -1) < pct) await prefs.setInt(key, pct);
      setState(() => _done = true);
    }
  }

  int _practiceToday = 0;

  void _pick(int i) {
    if (_picked != null) return;
    // Free tier: a daily practice cap. Mock exams have their own daily limit.
    if (widget.freeLimit != null &&
        _practiceToday >= kFreePracticePerDay + _dailyBonus) {
      _offerLimitChoices();
      return;
    }
    _practiceToday++;
    PracticeCounter.bump();
    final q = widget.questions[_index];
    final ans = laidOutAnswer(q.answer, q.choices.length, _index);
    setState(() {
      _picked = i;
      _answered++;
      if (i == ans) _score++;
    });
    _save(_index + 1);
  }

  Future<void> _offerLimitChoices() async {
    if (ProService.proNotifier.value) {
      PaywallPage.open(context, source: PaywallSource.limit);
      return;
    }
    final canAd = await PracticeCounter.videosLeft() > 0;
    if (!mounted) return;
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(S.t('limitTitle')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(S.t('limitBody')),
            // The ad button used to vanish here, which reads as a broken
            // screen. Say the day's bonus is used up instead.
            if (!canAd)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(S.t('dailyBonusUsed')),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop('later'),
            child: Text(S.t('notNow')),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop('pro'),
            child: Text(S.t('unlockRest')),
          ),
          if (canAd)
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop('ad'),
              child: Text(S.t('watchAdBonus')),
            ),
        ],
      ),
    );
    if (!mounted || choice == null || choice == 'later') return;
    if (choice == 'pro') {
      PaywallPage.open(context, source: PaywallSource.limit);
      return;
    }
    // Strictly opt-in rewarded ad: grant only on the SDK reward callback.
    final shown = await FullScreenAds.showRewarded(onEarned: () {
      PracticeCounter.grantBonus(10);
    });
    if (!mounted) return;
    if (!shown) {
      PaywallPage.open(context, source: PaywallSource.limit);
      return;
    }
    final b = await PracticeCounter.bonus();
    if (mounted) setState(() => _dailyBonus = b);
  }

  Future<void> _openPaywall() async {
    await PaywallPage.open(context, source: PaywallSource.gate);
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    if (_done) return _buildResults();
    if (_atGate) return _buildGate();
    final q = widget.questions[_index];
    final shown = laidOut(q.choices, _index);
    final ans = laidOutAnswer(q.answer, q.choices.length, _index);
    final cs = Theme.of(context).colorScheme;
    final total = widget.questions.length;
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, _) {
        // Natural break: leaving a bank quiz early after real engagement.
        if (didPop && _answered >= 10 && !_done) {
          FullScreenAds.maybeShowInterstitial();
        }
      },
      child: Scaffold(
      appBar: AppBar(
        title: Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 16),
            child: Center(
              child: Text('${_index + 1} / $total',
                  textDirection: TextDirection.ltr,
                  style: TextStyle(
                      fontWeight: FontWeight.w700, color: cs.primary)),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(
            value: (_index + 1) / total,
            minHeight: 4,
            backgroundColor: cs.primaryContainer,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
              children: [
                Text(q.q,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(
                        fontSize: 18, height: 1.5, fontWeight: FontWeight.w600)),
                const SizedBox(height: 20),
                for (var i = 0; i < shown.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ChoiceTile(
                      letter: String.fromCharCode(65 + i),
                      text: shown[i],
                      onTap: _picked == null ? () => _pick(i) : null,
                      state: _picked == null
                          ? 0
                          : (i == ans ? 1 : (i == _picked ? 2 : 3)),
                    ),
                  ),
                const NativeAdCard(),
                if (_picked != null) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF1E0),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Icon(Icons.lightbulb_outline_rounded,
                              size: 20, color: cs.primary),
                          const SizedBox(width: 8),
                          Text(S.t('explanation'),
                              style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: cs.primary)),
                        ]),
                        const SizedBox(height: 8),
                        Text(q.explanation,
                            textDirection: TextDirection.ltr,
                            style: const TextStyle(fontSize: 15, height: 1.5)),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (_picked != null)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: FilledButton(
                  onPressed: _next,
                  child: Text(_index + 1 < total ? S.t('next') : S.t('finish')),
                ),
              ),
            ),
        ],
      ),
      ),
    );
  }

  /// Gate offer: a completed rewarded video permanently unlocks the next
  /// 10 questions in this bank (advances the gate).
  Future<void> _watchUnlockAd() async {
    final limit = _freeLimit;
    if (limit == null) return;
    final remaining = widget.questions.length - limit;
    if (remaining <= 0) return;
    // Three videos a bank a day, and never the last paid question.
    if (await BankUnlocks.grantsLeft(widget.quizId) <= 0 ||
        BankUnlocks.roomFor(remaining, 0) <= 0) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(S.t('dailyBonusUsed'))));
      return;
    }
    var earned = false;
    final shown = await FullScreenAds.showRewarded(onEarned: () {
      earned = true;
    });
    if (!mounted) return;
    if (earned) {
      final g = await BankUnlocks.grant(widget.quizId, 10, remaining);
      if (g > 0 && mounted) setState(() => _freeLimit = limit + g);
    } else if (!shown) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(S.t('adNotReady'))));
    }
  }

  Widget _buildGate() {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.emoji_events_rounded, size: 72, color: cs.primary),
            const SizedBox(height: 16),
            Text(S.t('gateTitle'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(
                '${S.t('gateBody')} $_freeLimit',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: cs.onSurfaceVariant)),
            const SizedBox(height: 28),
            FilledButton(onPressed: _openPaywall, child: Text(S.t('unlockRest'))),
            if (_freeLimit != null &&
                widget.questions.length > _freeLimit!) ...[
              const SizedBox(height: 10),
              FilledButton.tonalIcon(
                style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(54),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16))),
                onPressed: _watchUnlockAd,
                icon: const Icon(Icons.play_circle_outline_rounded),
                label: Text(S.t('unlockTen')),
              ),
            ],
            const SizedBox(height: 10),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16))),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(S.t('backHome')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResults() {
    if (!_interShown) {
      _interShown = true;
      // Natural break: the quiz is finished and results are on screen.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        FullScreenAds.maybeShowInterstitial();
      });
    }
    final total = _answered;
    final pct = total == 0 ? 0 : (100 * _score / total).round();
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(S.t('results'))),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const ResultPaywallTrigger(),
            SizedBox(
              width: 150,
              height: 150,
              child: Stack(alignment: Alignment.center, children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: pct / 100,
                    strokeWidth: 12,
                    backgroundColor: cs.primaryContainer,
                  ),
                ),
                Text('$pct%',
                    style: const TextStyle(
                        fontSize: 36, fontWeight: FontWeight.w800)),
              ]),
            ),
            const SizedBox(height: 20),
            Text('${S.t('correct')}: $_score / $total',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 28),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(S.t('backHome')),
            ),
          ],
        ),
      ),
    );
  }
}
