import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/models/question.dart';
import '../../core/quiz_layout.dart';
import '../../l10n/strings.dart';

/// One quiz session. Answer positions stay as authored in the banks;
/// bank authors balance positions across each set (guarded by tests).
class QuizPage extends StatefulWidget {
  const QuizPage(
      {super.key,
      required this.questions,
      required this.title,
      required this.quizId});

  final List<Question> questions;
  final String title;
  final String quizId;

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  int _index = 0;
  int _score = 0;
  int? _picked;
  bool _done = false;

  Future<void> _next() async {
    if (_index + 1 < widget.questions.length) {
      setState(() {
        _index++;
        _picked = null;
      });
    } else {
      final total = widget.questions.length;
      final pct = (100 * _score / total).round();
      final prefs = await SharedPreferences.getInstance();
      final key = 'best_${widget.quizId}';
      if ((prefs.getInt(key) ?? -1) < pct) {
        await prefs.setInt(key, pct);
      }
      setState(() => _done = true);
    }
  }

  void _pick(int i) {
    if (_picked != null) return;
    final q = widget.questions[_index];
    final ans = laidOutAnswer(q.answer, q.choices.length, _index);
    setState(() {
      _picked = i;
      if (i == ans) _score++;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_done) return _buildResults();
    final q = widget.questions[_index];
    final shown = laidOut(q.choices, _index);
    final ans = laidOutAnswer(q.answer, q.choices.length, _index);
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
              '${S.t('question')} ${_index + 1} ${S.t('ofWord')} ${widget.questions.length}',
              style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 8),
          Text(q.q,
              style: Theme.of(context).textTheme.titleMedium,
              textDirection: TextDirection.ltr),
          const SizedBox(height: 16),
          for (var i = 0; i < shown.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _ChoiceTile(
                text: shown[i],
                picked: _picked,
                index: i,
                answer: ans,
                onTap: () => _pick(i),
              ),
            ),
          if (_picked != null) ...[
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(q.explanation,
                    textDirection: TextDirection.ltr),
              ),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: _next,
              child: Text(_index + 1 < widget.questions.length
                  ? S.t('next')
                  : S.t('finish')),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildResults() {
    final total = widget.questions.length;
    final pct = (100 * _score / total).round();
    return Scaffold(
      appBar: AppBar(title: Text(S.t('results'))),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('$pct%',
                style: Theme.of(context).textTheme.displayLarge),
            Text('${S.t('correct')}: $_score / $total',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 24),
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

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.text,
    required this.picked,
    required this.index,
    required this.answer,
    required this.onTap,
  });

  final String text;
  final int? picked;
  final int index;
  final int answer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Color? bg;
    if (picked != null) {
      if (index == answer) {
        bg = Colors.green.shade100;
      } else if (index == picked) {
        bg = Colors.red.shade100;
      }
    }
    return Card(
      color: bg,
      child: ListTile(
          title: Text(text, textDirection: TextDirection.ltr), onTap: onTap),
    );
  }
}
