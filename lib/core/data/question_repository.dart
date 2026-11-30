import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/question.dart';

/// Loads subject banks from bundled assets.
class QuestionRepository {
  QuestionRepository._();

  static List<Subject>? _subjects;
  static final Map<String, List<Question>> _banks = {};

  static Future<List<Subject>> subjects() async {
    if (_subjects != null) return _subjects!;
    final raw = await rootBundle.loadString('assets/questions/manifest.json');
    final j = jsonDecode(raw) as Map<String, dynamic>;
    _subjects = [
      for (final c in j['categories'] as List)
        Subject(
          id: c['id'] as String,
          titleKey: c['titleKey'] as String,
          icon: c['icon'] as String,
          count: (c['count'] as num?)?.toInt() ?? 0,
        )
    ];
    return _subjects!;
  }

  static Future<List<Question>> bank(String subjectId) async {
    if (_banks.containsKey(subjectId)) return _banks[subjectId]!;
    final raw =
        await rootBundle.loadString('assets/questions/$subjectId.json');
    final j = jsonDecode(raw) as Map<String, dynamic>;
    final list = [
      for (final q in j['questions'] as List)
        Question.fromJson(q as Map<String, dynamic>, subjectId)
    ];
    _banks[subjectId] = list;
    return list;
  }

  static Future<List<Question>> allQuestions() async {
    final subs = await subjects();
    final out = <Question>[];
    for (final s in subs) {
      out.addAll(await bank(s.id));
    }
    return out;
  }
}
