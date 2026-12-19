import 'dart:async';

import 'package:purchases_flutter/purchases_flutter.dart';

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

  test('a store that never answers still answers the caller', () async {
    // The regression this pins, exactly: offering() awaited the store read inside
    // itself, so a store that never answered kept the function from returning at all
    // and the timeout completed a completer nobody was listening to. A capture run
    // then sat on the onboarding button for 25 minutes and wrote no frames.
    final watch = Stopwatch()..start();
    final result = await ProService.boundedRead(() => Completer<Offering?>().future);
    watch.stop();
    expect(result, isNull);
    expect(watch.elapsed, lessThan(ProService.storeTimeout * 2),
        reason: 'the caller must be answered when the store does not answer');
  });

  test('a store that answers is passed through, and the timer is dropped', () async {
    final watch = Stopwatch()..start();
    final result = await ProService.boundedRead(() async => null);
    watch.stop();
    expect(result, isNull);
    expect(watch.elapsed, lessThan(ProService.storeTimeout),
        reason: 'an answering store must not wait for the timeout');
  });

  test('cancelling when nothing is in flight is harmless', () {
    ProService.cancelPendingOffering();
    ProService.cancelPendingOffering();
  });
}
