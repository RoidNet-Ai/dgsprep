// The empty state is a state a user really meets: the store answers with no
// offerings, or never answers. It must show a message and a retry that asks the
// store again, not a screen that looks like a paywall with nothing to buy.
import 'package:dgsprep/core/services/pro_service.dart';
import 'package:dgsprep/features/paywall/paywall_page.dart';
import 'package:dgsprep/l10n/strings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('no offerings shows a message and a retry that asks again',
      (tester) async {
    var calls = 0;
    ProService.offeringOverride = () async {
      calls++;
      return null; // the store has nothing to sell
    };
    addTearDown(() => ProService.offeringOverride = null);

    await tester.pumpWidget(const MaterialApp(home: PaywallPage()));
    await tester.pumpAndSettle();

    expect(find.text(S.t('plansUnavailable')), findsOneWidget,
        reason: 'the user must be told the plans could not be loaded');
    expect(find.text(S.t('pwRetry')), findsOneWidget,
        reason: 'an empty store response must offer a retry');
    expect(calls, greaterThan(0));

    final before = calls;
    await tester.tap(find.text(S.t('pwRetry')));
    await tester.pumpAndSettle();

    expect(calls, greaterThan(before),
        reason: 'the retry must ask the store again, not just repaint');
    expect(find.text(S.t('plansUnavailable')), findsOneWidget);
  });
}
