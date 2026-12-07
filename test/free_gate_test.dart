import 'package:dgsprep/core/models/question.dart';
import 'package:dgsprep/features/quiz/quiz_page.dart';
import 'package:dgsprep/l10n/strings.dart';
import 'package:dgsprep/widgets/choice_tile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Question _q(int i) => Question(
    id: 'x-$i',
    q: 'Soru $i',
    choices: const ['a', 'b', 'c', 'd'],
    answer: 0,
    explanation: 'e',
    subject: 'x');

void main() {
  testWidgets('free users stop at the free limit with an unlock screen',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    S.lang = 'en';
    await tester.pumpWidget(MaterialApp(
        home: QuizPage(
            questions: [for (var i = 0; i < 5; i++) _q(i)],
            title: 'T',
            quizId: 'x',
            freeLimit: 2)));
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byType(ChoiceTile).first);
      await tester.pump();
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
    }
    expect(find.text(S.t('gateTitle')), findsOneWidget);
    expect(find.text(S.t('unlockRest')), findsOneWidget);
  });

  testWidgets('pro users are not stopped', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(MaterialApp(
        home: QuizPage(
            questions: [for (var i = 0; i < 5; i++) _q(i)],
            title: 'T',
            quizId: 'x')));
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byType(ChoiceTile).first);
      await tester.pump();
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
    }
    expect(find.text(S.t('gateTitle')), findsNothing);
    expect(find.text('Soru 2'), findsOneWidget);
  });
}
