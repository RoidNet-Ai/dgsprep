class Question {
  const Question({
    required this.id,
    required this.q,
    required this.choices,
    required this.answer,
    required this.explanation,
    required this.subject,
  });

  final String id;
  final String q;
  final List<String> choices;
  final int answer;
  final String explanation;
  final String subject;

  factory Question.fromJson(Map<String, dynamic> j, String subject) =>
      Question(
        id: j['id'] as String,
        q: j['q'] as String,
        choices: (j['choices'] as List).cast<String>(),
        answer: j['answer'] as int,
        explanation: j['explanation'] as String,
        subject: subject,
      );
}

class Subject {
  const Subject(
      {required this.id,
      required this.titleKey,
      required this.icon,
      this.count = 0});

  final String id;
  final String titleKey;
  final String icon;
  final int count;
}
