import 'package:flutter_test/flutter_test.dart';

import 'package:dgsprep/core/services/pro_service.dart';

/// A store read must not outlive the page that asked for it.
///
/// The paywall bounds its offering read with ProService.storeTimeout. That timer used
/// to belong to Future.timeout, where nothing could reach it: a paywall closed while
/// the store was still answering kept the timer running for five seconds after the
/// widget was gone. It now belongs to ProService, and cancelPendingOffering() ends
/// both the wait and the timer.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a cancelled store read answers null and leaves nothing pending', () async {
    final read = ProService.offering();
    ProService.cancelPendingOffering();
    expect(await read, isNull,
        reason: 'a cancelled read must answer the caller, not leave it waiting');
  });

  test('cancelling when nothing is in flight is harmless', () {
    ProService.cancelPendingOffering();
    ProService.cancelPendingOffering();
  });
}
