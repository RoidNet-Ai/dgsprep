import 'package:dgsprep/app.dart';
import 'package:dgsprep/core/services/pro_service.dart';
import 'package:dgsprep/features/onboarding/onboarding_page.dart';
import 'package:dgsprep/l10n/strings.dart';
import 'package:dgsprep/widgets/back_scope.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late int exits;
  setUp(() {
    exits = 0;
    BackScope.exit = () => exits++;
    S.lang = 'en';
  });

  Future<void> back(WidgetTester t) async {
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
  }

  final snack = 'Press back again to exit';

  testWidgets('onboarding: back goes one screen, then asks, then exits', (
    t,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await t.pumpWidget(MaterialApp(home: OnboardingPage(onDone: () {})));
    await t.tap(find.text('Next'));
    await t.pumpAndSettle();
    await t.tap(find.text('Next'));
    await t.pumpAndSettle();
    expect(find.text(S.t('ob3Title')), findsOneWidget);
    await back(t);
    expect(find.text(S.t('ob2Title')), findsOneWidget);
    await back(t);
    expect(find.text(S.t('ob1Title')), findsOneWidget);
    expect(exits, 0);
    expect(find.text(snack), findsNothing);
    await back(t);
    expect(find.text(snack), findsOneWidget);
    expect(exits, 0);
    await back(t);
    expect(exits, 1);
  });

  testWidgets('a slow second back only asks again', (t) async {
    SharedPreferences.setMockInitialValues({});
    await t.pumpWidget(MaterialApp(home: OnboardingPage(onDone: () {})));
    await back(t);
    await t.pump(const Duration(seconds: 3));
    await back(t);
    expect(exits, 0);
  });

  testWidgets('home shell: settings tab goes back to practice, then asks', (
    t,
  ) async {
    SharedPreferences.setMockInitialValues({'onboarded': true});
    await t.pumpWidget(MaterialApp(home: HomeShell(onToggleLanguage: () {})));
    await t.pump(const Duration(milliseconds: 100));
    await t.tap(find.text(S.t('tabSettings')));
    await t.pump(const Duration(milliseconds: 300));
    await t.binding.handlePopRoute();
    await t.pump(const Duration(milliseconds: 300));
    expect(exits, 0);
    expect(find.text(snack), findsNothing);
    await t.binding.handlePopRoute();
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text(snack), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pump(const Duration(milliseconds: 300));
    expect(exits, 1);
    // The paywall asks the store for an offering, and that read is bounded by
    // ProService.storeTimeout. This widget stays mounted to the end of the test, so
    // there is no dispose to cancel the read: let it time out instead of leaving the
    // binding to fail on a pending timer.
    await t.pump(ProService.storeTimeout + const Duration(seconds: 1));
  });
}
