import 'package:dgsprep/app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('locale toggle switches tab labels EN <-> AR', (tester) async {
    SharedPreferences.setMockInitialValues({'onboarded': true});
    await tester.pumpWidget(const LetPrepApp());
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsWidgets);

    final state =
        tester.state<LetPrepAppState>(find.byType(LetPrepApp));
    state.toggleLanguage();
    await tester.pumpAndSettle();
    expect(find.text('الإعدادات'), findsWidgets);
  });
}
