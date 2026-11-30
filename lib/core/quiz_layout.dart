/// Deterministic answer-position rotation.
///
/// Banks are authored with the correct choice in a small set of slots.
/// Rotating the choice order by the question index spreads the correct
/// answer evenly across all four positions, stable across sessions.
List<String> laidOut(List<String> choices, int questionIndex) {
  final n = choices.length;
  final shift = questionIndex % n;
  return [
    for (var i = 0; i < n; i++) choices[(i + shift) % n],
  ];
}

/// Index of the correct answer after [laidOut].
int laidOutAnswer(int answer, int choicesCount, int questionIndex) {
  final n = choicesCount;
  final shift = questionIndex % n;
  final pos = answer - shift;
  return pos < 0 ? pos + n : pos;
}
