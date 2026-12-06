import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app.dart';
import '../../core/data/question_repository.dart';
import '../../core/models/question.dart';
import '../../core/services/pro_service.dart';
import '../../l10n/strings.dart';
import '../../widgets/ad_banner.dart';
import '../mock/mock_exam_page.dart';
import '../paywall/paywall_page.dart';
import '../quiz/quiz_page.dart';

/// Free sample per the pack's paywall plan: arithmetic bank free.
const kFreeBanks = {'turkce-anlam'};

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _isPro = false;
  final Map<String, int> _best = {};
  List<String> _mockHistory = [];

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
    setState(() {
      _isPro = pro;
      for (final s in subs) {
        _best[s.id] = prefs.getInt('best_${s.id}') ?? -1;
      }
      _best['mock'] = prefs.getInt('best_mock') ?? -1;
      _mockHistory = prefs.getStringList('mockscore_mock') ?? const [];
    });
  }

  Future<List<Question>> _mixed(int count) async {
    final subs = await QuestionRepository.subjects();
    final banks = <List<Question>>[];
    for (final s in subs) {
      banks.add(await QuestionRepository.bank(s.id));
    }
    final out = <Question>[];
    var i = 0;
    while (out.length < count) {
      for (final bank in banks) {
        if (i < bank.length && out.length < count) {
          out.add(bank[i]);
        }
      }
      i++;
    }
    return out;
  }

  Future<void> _openPaywall(String noteKey) async {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(S.t(noteKey))));
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const PaywallPage()));
    _load();
  }

  Future<void> _startMock() async {
    if (!_isPro) return _openPaywall('mockPro');
    final picked = await _mixed(50);
    if (!mounted) return;
    final done = await Navigator.of(context).push<bool>(MaterialPageRoute(
        builder: (_) => MockExamPage(
            questions: picked,
            title: S.t('mockExam'),
            quizId: 'mock',
            timeLimit: const Duration(minutes: 60))));
    if (done == true) _load();
  }

  Future<void> _startBank(Subject s) async {
    if (!_isPro && !kFreeBanks.contains(s.id)) {
      return _openPaywall('bankPro');
    }
    final qs = await QuestionRepository.bank(s.id);
    if (!mounted) return;
    final done = await Navigator.of(context).push<bool>(MaterialPageRoute(
        builder: (_) => QuizPage(
            questions: qs, title: S.t(s.titleKey), quizId: s.id)));
    if (done == true) _load();
  }

  IconData _icon(String name) => switch (name) {
        'spellcheck' => Icons.spellcheck,
        'menu_book' => Icons.menu_book,
        'school' => Icons.school,
        'fact_check' => Icons.fact_check,
        _ => Icons.category,
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(S.t('appTitle'))),
      body: Column(
        children: [
          Expanded(
            child: FutureBuilder<List<Subject>>(
              future: QuestionRepository.subjects(),
              builder: (context, snap) {
                final subs = snap.data ?? const <Subject>[];
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      color: kOrange.withValues(alpha: 0.08),
                      child: ListTile(
                        leading: const Icon(Icons.timer, color: kOrange),
                        title: Text(S.t('mockExam')),
                        subtitle: Text(S.t('mockDesc')),
                        trailing: _isPro
                            ? ((_best['mock'] ?? -1) >= 0
                                ? Text('${S.t('best')}: ${_best['mock']}%')
                                : const Icon(Icons.chevron_right))
                            : const Icon(Icons.lock_outline, color: kOrange),
                        onTap: _startMock,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final s in subs)
                      Card(
                        child: ListTile(
                          leading: Icon(_icon(s.icon), color: kOrange),
                          title: Row(
                            children: [
                              Flexible(child: Text(S.t(s.titleKey))),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: kFreeBanks.contains(s.id)
                                      ? Colors.green.shade100
                                      : Colors.amber.shade100,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  kFreeBanks.contains(s.id)
                                      ? S.t('freeTag')
                                      : S.t('proTag'),
                                  style: const TextStyle(fontSize: 11),
                                ),
                              ),
                            ],
                          ),
                          subtitle: Text('${s.count} ${S.t('questionsWithRationale')}'),
                          trailing: (_best[s.id] ?? -1) >= 0
                              ? Text('${S.t('best')}: ${_best[s.id]}%')
                              : (!_isPro && !kFreeBanks.contains(s.id)
                                  ? const Icon(Icons.lock_outline,
                                      color: kOrange)
                                  : const Icon(Icons.chevron_right)),
                          onTap: () => _startBank(s),
                        ),
                      ),
                    const SizedBox(height: 8),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(S.t('history'),
                                style:
                                    Theme.of(context).textTheme.titleSmall),
                            const SizedBox(height: 4),
                            Text(
                              _mockHistory.isEmpty
                                  ? S.t('noHistory')
                                  : _mockHistory.reversed.take(5).join('  -  '),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(S.t('questionsEnglishNote'),
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall),
                    ),
                  ],
                );
              },
            ),
          ),
          AdBanner(isPro: _isPro),
        ],
      ),
    );
  }
}
