import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The one gate every modal that opens itself on a first launch goes through.
///
/// Why it exists. A store-art capture runs on a fresh simulator, so a modal that
/// opens on a first launch covers the screen the walk is trying to photograph.
/// dgsprep's capture died at the tab bar for eight days because a first-open
/// paywall arrived on 18 December and nothing told the capture lane about it:
/// the walk photographed the paywall as "main" and then found no navigation bar
/// to tap. The lane only runs when someone asks for store art, so the break was
/// invisible until a run cost a macOS runner.
///
/// How it works. A first-open modal asks this gate instead of reading its own
/// flag:
///
///   if (!await firstOpenAllowed('pw_shown_first')) return;
///   await PaywallPage.open(context, source: PaywallSource.firstOpen);
///
/// In a capture build the gate always says no, so the modal never opens on its
/// own. It stays reachable where the walk looks for it (Settings, a Go Pro row),
/// so nothing leaves the store set. In every other build the answer is what it
/// was before: no once the flag is recorded, yes the first time, and the flag is
/// recorded on the way out.
///
/// Two locks keep the capture define out of a shipped app, because a release
/// that silently skipped its paywall would sell nothing and nobody would notice
/// until the revenue did not arrive:
///   - [kCaptureMode] is `&& !kReleaseMode`, so the define cannot switch the
///     gate on in a release build even if it is passed.
///   - checks/capture_mode.py fails a release build that carries the define,
///     loudly, the same shape as the signing guard.
/// checks/first_open_gate.py fails a build whose first-open modal does not come
/// through here, so the next person is told at build time rather than at capture
/// time.
const bool kCaptureMode = bool.fromEnvironment('CAPTURE_MODE') && !kReleaseMode;

/// True when a first-open modal may open now for [flag]. Records the flag when
/// it says yes, so the next launch says no, exactly as the per-modal code did.
Future<bool> firstOpenAllowed(String flag) async {
  if (kCaptureMode) return false;
  final prefs = await SharedPreferences.getInstance();
  if (prefs.getBool(flag) ?? false) return false;
  await prefs.setBool(flag, true);
  return true;
}
