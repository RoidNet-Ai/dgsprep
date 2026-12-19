import 'package:dgsprep/app.dart';
import 'package:dgsprep/core/services/pro_service.dart';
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
    // Let the store read the paywall started finish timing out; this widget is still
    // mounted at the end of the test, so nothing disposes it for us.
    await tester.pump(ProService.storeTimeout + const Duration(seconds: 1));
  });
}
