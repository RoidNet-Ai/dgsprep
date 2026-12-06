import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app.dart';
import '../../core/models/question.dart';
import '../../core/quiz_layout.dart';
import '../../l10n/strings.dart';

/// Timed mock: 50 questions / 12 minutes (or 30 / 8 for the speed drill).
/// Score = number correct, matching the real format. Unanswered questions
/// count as wrong, as on the real test.
class MockExamPage extends StatefulWidget {
  const MockExamPage(
      {super.key,
      required this.questions,
      required this.title,
      required this.quizId,
      required this.timeLimit});

  final List<Question> questions;
  final String title;
  final String quizId;
  final Duration timeLimit;

  @override
  State<MockExamPage> createState() => _MockExamPageState();
}

class _MockExamPageState extends State<MockExamPage> {
  int _index = 0;
  int _score = 0;
  late int _secondsLeft;
  Timer? _timer;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _secondsLeft = widget.timeLimit.inSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 1) {
        _finish();
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _pick(int i) {
    final q = widget.questions[_index];
    final ans = laidOutAnswer(q.answer, q.choices.length, _index);
    if (i == ans) _score++;
    if (_index + 1 < widget.questions.length) {
      setState(() => _index++);
    } else {
      _finish();
    }
  }

  Future<void> _finish() async {
    if (_done) return;
    _timer?.cancel();
    final prefs = await SharedPreferences.getInstance();
    final key = 'mockscore_${widget.quizId}';
    final bestKey = 'best_${widget.quizId}';
    final history = prefs.getStringList(key) ?? <String>[];
    history.add('$_score/${widget.questions.length}');
    await prefs.setStringList(key, history.length > 10
        ? history.sublist(history.length - 10)
        : history);
    final pct = (100 * _score / widget.questions.length).round();
    if ((prefs.getInt(bestKey) ?? -1) < pct) {
      await prefs.setInt(bestKey, pct);
    }
    setState(() => _done = true);
  }

  @override
  Widget build(BuildContext context) {
    if (_done) return _buildResults();
    final q = widget.questions[_index];
    final shown = laidOut(q.choices, _index);
    final mm = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final ss = (_secondsLeft % 60).toString().padLeft(2, '0');
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(
              child: Text(
                '$mm:$ss',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _secondsLeft < 60 ? Colors.yellow : Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          LinearProgressIndicator(
            value: (_index + 1) / widget.questions.length,
            color: kOrange,
            backgroundColor: kOrange.withValues(alpha: 0.12),
          ),
          const SizedBox(height: 8),
          Text(
              '${S.t('question')} ${_index + 1} ${S.t('ofWord')} ${widget.questions.length}',
              style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 8),
          Text(q.q, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 16),
          for (var i = 0; i < shown.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(title: Text(shown[i]), onTap: () => _pick(i)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildResults() {
    final total = widget.questions.length;
    final band = _score * 50 / total < 18
        ? 'bandBelow'
        : (_score * 50 / total <= 25 ? 'bandAverage' : 'bandAbove');
    return Scaffold(
      appBar: AppBar(title: Text(S.t('results'))),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 16),
          Text(
            widget.questions.length == 50
                ? '$_score / $total'
                : '$_score / $total',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.displayLarge,
          ),
          const SizedBox(height: 8),
          Text(S.t('scoreContext'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 8),
          Text(S.t(band),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(S.t('unansweredNote'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(S.t('backHome')),
          ),
        ],
      ),
    );
  }
}
