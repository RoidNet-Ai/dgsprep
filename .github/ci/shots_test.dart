import 'dart:convert';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
// The app builds its widgets from package:material_ui, a re-hosted copy of the
// material library with its own Scaffold, InkWell, NavigationBar and the rest. A
// walker importing flutter/material.dart gets classes the app never builds, so
// every byType below finds nothing and falls back to pixels: that is how the
// Arabic tab walk came to treat the leftmost target as home in every repo.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:dgsprep/main.dart' as app;
import 'package:dgsprep/app.dart' as dgsapp;

/// Smoke mode: prove the walk can reach the home screen on a first launch, then stop.
///
/// The store-art capture only runs when someone asks for store art, so a modal that
/// covers the home screen can break it for days. This mode is the cheap early
/// warning: same prologue as the capture, no fixtures, no seeded preferences, and it
/// stops as soon as the tab bar resolves. `--dart-define=SMOKE=1`; absent the define
/// nothing changes, so a capture run is byte for byte what it was.
const bool smokeMode = bool.fromEnvironment('SMOKE');

Future<void> pumpFor(WidgetTester t, int ms) async {
  for (var i = 0; i < ms ~/ 100; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

const _go = [
  'next', 'continue', 'start', 'get started', 'begin', 'done', "let's go", 'ok', 'got it', 'accept',
  'ileri', 'i\u0307leri', 'devam', 'ba\u015fla', 'basla', 'bitti', 'tamam', 'kabul',
  '\u0627\u0644\u062a\u0627\u0644\u064a', '\u0645\u062a\u0627\u0628\u0639\u0629', '\u0627\u0628\u062f\u0623', '\u062a\u0645', '\u0645\u0648\u0627\u0641\u0642',
];

// The shell's own tab bar, found by widget type: a card chevron sitting in the
// same bottom strip is never mistaken for a tab.
List<Offset> navTargets(WidgetTester t) {
  final res = <Offset>[];
  void collect(Finder bar, Finder dest) {
    for (final b in bar.evaluate()) {
      for (final e in find.descendant(of: find.byElementPredicate((x) => x == b), matching: dest).evaluate()) {
        try {
          final c = t.getCenter(find.byElementPredicate((x) => x == e));
          // Two finders can resolve to the same pixel (a rail drawn inside a
          // bar, a destination with its own wrapper): keep one of each place.
          if (!res.any((o) => (o - c).distance < 12)) res.add(c);
        } catch (_) {}
      }
    }
  }
  collect(find.byType(NavigationBar), find.byType(NavigationDestination));
  // A tablet shell draws the same destinations as a vertical rail, which the
  // bottom-strip fallback below cannot see. Without this a tablet walk finds
  // only the two places the bar happened to expose and photographs one tab.
  collect(find.byType(NavigationRail), find.byType(NavigationRailDestination));
  // No geometry fallback and no re-sorting: the element order is the app's own
  // destination order, which is logical order and is already correct in Arabic.
  // A bar that cannot be read here returns empty, and requireNavTargets() is
  // what fails loudly at the point of use.
  return res;
}

// The tab bar, or a loud stop. A finder that cannot resolve is a broken harness,
// not a screen without tabs, and it must never fall back to geometry: the pixel
// fallback is what let the leftmost target be read as home in Arabic, in every
// repo, for weeks.
List<Offset> requireNavTargets(WidgetTester t, String where) {
  final found = navTargets(t);
  if (found.length >= 2) return found;
  final texts = find
      .byType(Text)
      .evaluate()
      .map((e) => ((e.widget as Text).data ?? '').trim())
      .where((s) => s.isNotEmpty)
      .take(10)
      .join(' | ');
  throw StateError('$where: the tab bar did not resolve - ${found.length} targets '
      'from ${find.byType(NavigationBar).evaluate().length} NavigationBar widgets; '
      'texts on screen: $texts');
}


Offset? goButton(WidgetTester t) {
  Offset? best;
  for (final e in find.byType(Text).evaluate()) {
    final w = e.widget as Text;
    final s = (w.data ?? w.textSpan?.toPlainText() ?? '').trim().toLowerCase();
    if (s.isEmpty) continue;
    if (!(_go.contains(s) || _go.any((k) => k.length > 3 && s.startsWith(k)) || s.startsWith('start ') || s.startsWith('ba\u015fla') || s.startsWith('\u0627\u0628\u062f\u0623'))) continue;
    try {
      final c = t.getCenter(find.byElementPredicate((x) => x == e));
      if (best == null || c.dy > best.dy) best = c;
    } catch (_) {}
  }
  if (best != null) return best;
  final size = t.view.physicalSize / t.view.devicePixelRatio;
  for (final e in find.byType(Text).evaluate()) {
    final w = e.widget as Text;
    final s = (w.data ?? '').trim().toLowerCase();
    if (s.isEmpty || s == 'back' || s == 'skip' || s == 'geri' || s.startsWith('skip')) continue;
    try {
      final c = t.getCenter(find.byElementPredicate((x) => x == e));
      if (c.dy > size.height * 0.85 && c.dy < size.height - 4 && (best == null || c.dx > best.dx)) best = c;
    } catch (_) {}
  }
  return best;
}

Offset? closeIcon(WidgetTester t) {
  final size = t.view.physicalSize / t.view.devicePixelRatio;
  Offset? best;
  for (final e in find.byType(Icon).evaluate()) {
    final w = e.widget as Icon;
    if (w.icon != Icons.close && w.icon != Icons.cancel) continue;
    try {
      final c = t.getCenter(find.byElementPredicate((x) => x == e));
      if (c.dy < size.height * 0.25 && (best == null || c.dy < best.dy)) best = c;
    } catch (_) {}
  }
  return best;
}

String pageSig(WidgetTester t) {
  final parts = <String>[];
  for (final e in find.byType(Text).evaluate().take(40)) {
    final w = e.widget as Text;
    final s = (w.data ?? w.textSpan?.toPlainText() ?? '').trim();
    if (s.isNotEmpty) parts.add(s);
  }
  return parts.join('|');
}


/// The screen a frame belongs to, as a name two frames can be compared by.
///
/// The route the frame was taken on, without its hash, plus the title the screen shows
/// at the top of the page.
/// Three questions on one mock-exam page are three images, three hashes and one
/// screen, so the question text cannot be the marker; the title can. Two tabs share
/// one route in this app's shell, so the route alone cannot be the marker either.
/// Both together name the screen and nothing else.
/// The label drawn under the navigation destination nearest [at], or null.
///
/// The bottom bar is the one place the app says what a screen is called: the
/// destination label. The walker taps a destination, so it knows which one it means,
/// and reading the text under the tap is exact where guessing a title is not.
String? navLabelAt(WidgetTester t, Offset at) {
  final size = t.view.physicalSize / t.view.devicePixelRatio;
  String? best;
  var bestD = double.infinity;
  for (final e in find.byType(Text).evaluate()) {
    final w = e.widget as Text;
    final s = (w.data ?? w.textSpan?.toPlainText() ?? '').trim();
    if (s.isEmpty || s.length > 24) continue;
    final ro = e.renderObject;
    if (ro is! RenderBox || !ro.hasSize) continue;
    final c = ro.localToGlobal(ro.size.center(Offset.zero));
    if (c.dy < size.height * 0.85) continue;
    final d = (c - at).distance;
    if (d < bestD) {
      bestD = d;
      best = s;
    }
  }
  return best;
}

/// The screen a frame belongs to, as a name two frames can be compared by.
///
/// Two rules, one fallback. When the bottom bar is on screen the screen is the label of
/// the destination the walk tapped - the app's own name for it, and the only name that
/// tells two tabs apart. When the shell is not on screen the frame is on a pushed route,
/// and there the title at the top of the page is the name.
///
/// Both halves were learned the hard way. The first Text in the tree is the question on a
/// question page, so two questions read as two screens. The topmost text is the app's own
/// title on every tab, so two tabs read as one screen and a real surface was dropped.
String screenMarker(WidgetTester t, {Offset? at}) {
  final top = stackTop(t)?.top ?? '';
  final route = top.replaceFirst(RegExp(r'#[^#]*$'), '');
  if (at != null) {
    final label = navLabelAt(t, at);
    if (label != null && label.isNotEmpty) {
      return route.isEmpty ? 'tab:$label' : '$route :: tab:$label';
    }
  }
  final size = t.view.physicalSize / t.view.devicePixelRatio;
  final cutoff = size.height * 0.22;
  final looksNumeric = RegExp(r'^[0-9:.,/ %+-]+$');
  String title = '';
  var bestY = double.infinity;
  for (final e in find.byType(Text).evaluate().take(40)) {
    final w = e.widget as Text;
    final s = (w.data ?? w.textSpan?.toPlainText() ?? '').trim();
    if (s.length < 4 || looksNumeric.hasMatch(s)) continue;
    final ro = e.renderObject;
    if (ro is! RenderBox || !ro.hasSize) continue;
    final y = ro.localToGlobal(Offset.zero).dy;
    if (y > cutoff || y >= bestY) continue;
    bestY = y;
    title = s.length > 48 ? s.substring(0, 48) : s;
  }
  if (title.isEmpty) return route;
  return route.isEmpty ? title : '$route :: $title';
}


// The letter chip of an option (A/B/C/D). The quiz draws each option as a
// lettered row, so tapping the letter is the deterministic way to answer: the
// mid-row heuristic finds nothing on a question whose options sit high on the
// page, and then the answered frame never comes back.
Offset? optionChip(WidgetTester t) {
  final size = t.view.physicalSize / t.view.devicePixelRatio;
  const letters = {'a', 'b', 'c', 'd', 'e'};
  Offset? best;
  for (final e in find.byType(Text).evaluate()) {
    final w = e.widget as Text;
    final s = (w.data ?? w.textSpan?.toPlainText() ?? '').trim().toLowerCase();
    if (!letters.contains(s)) continue;
    try {
      final c = t.getCenter(find.byElementPredicate((x) => x == e));
      if (c.dy < size.height * 0.12 || c.dy > size.height * 0.9) continue;
      if (best == null || c.dy < best.dy) best = c;
    } catch (_) {}
  }
  return best;
}

Offset? answerRow(WidgetTester t) {
  final size = t.view.physicalSize / t.view.devicePixelRatio;
  Offset? best;
  for (final e in find.byType(Text).evaluate()) {
    final w = e.widget as Text;
    final s = (w.data ?? '').trim();
    if (s.length < 2) continue;
    try {
      final c = t.getCenter(find.byElementPredicate((x) => x == e));
      if (c.dy < size.height * 0.1 || c.dy > size.height * 0.92) continue;
      if (best == null || c.dy < best.dy) best = c;
    } catch (_) {}
  }
  return best;
}

/// The first question-bank row on the home screen, found by its own progress count.
///
/// midRow() takes whatever text sits in the middle of the screen, which on this home
/// screen is the timed-mock card - so detail and mock both photographed the mock exam
/// page and the set had one screen under two names. A bank row carries a progress count
/// ("198 / 200") that no other row on this screen has, so it can be found on purpose.
Offset? bankRow(WidgetTester t) {
  final re = RegExp(r'[0-9]+\s*/\s*[0-9]+');
  for (final e in find.byType(Text).evaluate()) {
    final w = e.widget as Text;
    final s = (w.data ?? w.textSpan?.toPlainText() ?? '').trim();
    if (!re.hasMatch(s)) continue;
    final ro = e.renderObject;
    if (ro is! RenderBox || !ro.hasSize) continue;
    final c = ro.localToGlobal(ro.size.center(Offset.zero));
    if (c.dy < 60) continue;
    return c;
  }
  return null;
}

Offset? midRow(WidgetTester t) {
  final size = t.view.physicalSize / t.view.devicePixelRatio;
  // A row is a tappable list entry, not necessarily a text of four characters or
  // more: on a tablet the list can show short labels, the text heuristic then
  // finds nothing, and the detail screen is never reached at all.
  for (final finder in [find.byType(ListTile), find.byType(InkWell)]) {
    Offset? tile;
    var tileD = 1e9;
    for (final e in finder.evaluate()) {
      try {
        final c = t.getCenter(find.byElementPredicate((x) => x == e));
        if (c.dy < size.height * 0.22 || c.dy > size.height * 0.85) continue;
        final d = (c.dy - size.height * 0.5).abs();
        if (d < tileD) {
          tileD = d;
          tile = c;
        }
      } catch (_) {}
    }
    if (tile != null) return tile;
  }
  Offset? best;
  var bestD = 1e9;
  for (final e in find.byType(Text).evaluate()) {
    final w = e.widget as Text;
    final s = (w.data ?? '').trim();
    if (s.length < 4) continue;
    try {
      final c = t.getCenter(find.byElementPredicate((x) => x == e));
      if (c.dy < size.height * 0.22 || c.dy > size.height * 0.85) continue;
      final d = (c.dy - size.height * 0.5).abs();
      if (d < bestD) {
        bestD = d;
        best = c;
      }
    } catch (_) {}
  }
  return best;
}


// The timed-mock card on the home screen. Its title is the app's own string,
// so the walker looks for the words the card actually shows rather than for a
// position that moves with the layout.
Offset? mockCard(WidgetTester t) {
  final size = t.view.physicalSize / t.view.devicePixelRatio;
  for (final e in find.byType(Text).evaluate()) {
    final w = e.widget as Text;
    final s = (w.data ?? w.textSpan?.toPlainText() ?? '').trim().toLowerCase();
    if (s.isEmpty) continue;
    if (!(s.contains('timed mock') || s.contains('mock exam') || s.contains('\u0627\u062e\u062a\u0628\u0627\u0631 \u062a\u062c\u0631\u064a\u0628\u064a'))) continue;
    try {
      final c = t.getCenter(find.byElementPredicate((x) => x == e));
      if (c.dy < size.height * 0.15 || c.dy > size.height * 0.9) continue;
      return c;
    } catch (_) {}
  }
  return null;
}

const _cta = [
  'mock exam', 'exam simulator', 'full exam', 'practice test', 'deneme s\u0131nav\u0131',
  'quick', 'flashcards', 'quiz', 'study plan', '\u00e7al\u0131\u015fma plan\u0131',
];

Offset? ctaButton(WidgetTester t) {
  final size = t.view.physicalSize / t.view.devicePixelRatio;
  Offset? best;
  for (final e in find.byType(Text).evaluate()) {
    final w = e.widget as Text;
    final s = (w.data ?? '').trim().toLowerCase();
    if (s.isEmpty) continue;
    if (!_cta.any((k) => s.contains(k))) continue;
    try {
      final c = t.getCenter(find.byElementPredicate((x) => x == e));
      if (c.dy < size.height * 0.15 || c.dy > size.height * 0.9) continue;
      if (best == null || c.dy < best.dy) best = c;
    } catch (_) {}
  }
  return best;
}

// The quiz's own Next/Finish button: a FilledButton pinned to the bottom of the
// page. Taking the lowest one keeps the walker off a header action.
Offset? bottomButton(WidgetTester t) {
  Offset? best;
  for (final e in find.byType(FilledButton).evaluate()) {
    try {
      final c = t.getCenter(find.byElementPredicate((x) => x == e));
      if (best == null || c.dy > best.dy) best = c;
    } catch (_) {}
  }
  return best;
}

// True when the quiz's score card is on screen. The app labels it with its own
// word for "correct", so the walker looks for that word rather than for a
// layout that moves between devices.
bool scoreCard(WidgetTester t) {
  const keys = ['correct', 'do\u011fru', 'dogru', '\u0635\u062d\u064a\u062d'];
  for (final e in find.byType(Text).evaluate()) {
    final w = e.widget as Text;
    final s = (w.data ?? w.textSpan?.toPlainText() ?? '').trim().toLowerCase();
    if (s.isEmpty) continue;
    if (keys.any((k) => s.contains(k))) return true;
  }
  return false;
}

// Whether the paywall is still saying it could not load the plans, in any of the
// three languages the app ships. False means a plan list is on screen.
bool plansUnavailableOn(WidgetTester t) {
  for (final e in find.byType(Text).evaluate()) {
    final w = e.widget as Text;
    final s = (w.data ?? w.textSpan?.toPlainText() ?? '').trim().toLowerCase();
    if (s.isEmpty) continue;
    if (s.contains('plans are unavailable') ||
        s.contains('\u0627\u0644\u062e\u0637\u0637 \u063a\u064a\u0631 \u0645\u062a\u0627\u062d\u0629') ||
        s.contains('planlar \u015fu an')) {
      return true;
    }
  }
  return false;
}

// The Go Pro row on the Settings tab, in the app's own words.
Offset? proRow(WidgetTester t) {
  final size = t.view.physicalSize / t.view.devicePixelRatio;
  for (final e in find.byType(Text).evaluate()) {
    final w = e.widget as Text;
    final s = (w.data ?? w.textSpan?.toPlainText() ?? '').trim().toLowerCase();
    if (s.isEmpty) continue;
    if (!(s == 'go pro' || s.contains('\u0627\u062d\u0635\u0644 \u0639\u0644\u0649'))) continue;
    try {
      final c = t.getCenter(find.byElementPredicate((x) => x == e));
      if (c.dy < size.height * 0.1 || c.dy > size.height * 0.9) continue;
      return c;
    } catch (_) {}
  }
  return null;
}

// Where the navigation stack stands: how many routes are stacked, and which one is
// on top. Both, because neither alone is arrival. Depth alone misses a replace, which
// keeps the depth and swaps the screen. canPop alone is wrong at depth two: standing
// on a pushed screen, every push is canPop-true before and after the tap, so a correct
// tap read as no navigation and the screen behind it became unphotographable.
class StackTop {
  const StackTop(this.depth, this.top);
  final int depth;
  final String top;
  @override
  String toString() => 'depth $depth, top $top';
}

// The pages-based navigator's stack, or null when this navigator does not use the
// pages API. Null is not "no navigation": it means this walker cannot judge arrival
// here, and the caller records a named gap instead of guessing from a boolean that
// means something else.
// A stack top, from whichever navigator this app uses.
//
// The pages API is the clean read where it exists, but it is empty on a Navigator
// 1.0 app even while routes are pushed, and null here means "unmeasured", which the
// tap steps record as a gap. That is how one capture lost cta and detail with the
// taps having worked: the walker could not see the stack, so it blamed the app.
//
// When pages is empty the stack is read from the routes themselves. A route is on
// the stack while it is active, and the one on top is the current one, so counting
// the active routes is the depth and naming the current route is the top.
StackTop? stackTop(WidgetTester t) {
  final f = find.byType(Navigator);
  if (f.evaluate().isEmpty) return null;
  try {
    final pages = t.state<NavigatorState>(f.first).widget.pages;
    if (pages.isNotEmpty) {
      final last = pages.last;
      final name = last.name == null ? '' : ':${last.name}';
      final key = last.key == null ? '' : '#${last.key}';
      return StackTop(pages.length, '${last.runtimeType}$name$key');
    }
  } catch (_) {
    // A navigator that cannot be read here is not the end of it: the routes below
    // may still be visible.
  }
  try {
    final active = <Route<dynamic>>{};
    Route<dynamic>? current;
    for (final e in t.allElements) {
      // ModalRoute.of registers the element as a dependent of that route, and a
      // deactivated element is not a descendant of it any more: asking about one is
      // what made the canary throw a framework assertion during the next rebuild.
      if (!e.mounted) continue;
      Route<dynamic>? r;
      try {
        r = ModalRoute.of(e);
      } catch (_) {
        r = null;
      }
      if (r == null || !r.isActive) continue;
      active.add(r);
      if (r.isCurrent) current = r;
    }
    if (active.isEmpty || current == null) return null;
    // The route's own identity, not only its type and name: two pushes of the same
    // route type with no name are two different screens, and comparing type and name
    // alone reads the second one as no navigation at all - which is the defect this
    // fallback exists to fix, one level down.
    final name = current.settings.name == null ? '' : ':${current.settings.name}';
    return StackTop(active.length, '${current.runtimeType}$name#${current.hashCode}');
  } catch (_) {
    return null;
  }
}

// Which arrival fact fired, or null when neither did. Pure, so the test suite can
// hold the cases: a push at depth one, a push from depth two, a replace that keeps
// the depth, and a tap that changed nothing.
String? arrivalReason(StackTop? before, StackTop? after) {
  if (before == null || after == null) return null;
  if (after.depth > before.depth) return 'depth ${before.depth} -> ${after.depth}';
  if (after.top != before.top) return 'the top of the stack changed to ${after.top}';
  return null;
}

void _gap(String dirPath, String id, String why, {String reason = 'no-arrival'}) {
  debugPrint('GAP $id: $why; no frame is named $id');
  File('$dirPath/manifest.txt')
      .writeAsStringSync('- $id#0 not-applicable:$reason\n', mode: FileMode.append);
}

/// Bring the home screen back to the top of its own content.
///
/// The scroll step above leaves the home screen part-way down, and a pop back to
/// the shell does not reset a ScrollController: the offset survives the route. The
/// call-to-action card and the timed-mock card both live above the fold, so a lookup
/// from that offset found neither and the set lost two screens that the app shows on
/// a fresh install.
Future<void> homeToTop(WidgetTester t, Offset homeTab) async {
  final nav = navTargets(t);
  if (nav.isNotEmpty) {
    await t.tapAt(homeTab);
    await pumpFor(t, 1200);
  }
  for (var i = 0; i < 5; i++) {
    final sc = find.byType(Scrollable);
    if (sc.evaluate().isEmpty) return;
    double px;
    try {
      px = t.state<ScrollableState>(sc.first).position.pixels;
    } catch (_) {
      return;
    }
    if (px <= 0.5) return;
    await t.drag(sc.first, const Offset(0, 600));
    await pumpFor(t, 900);
  }
}

void main() {
  final b = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('store shots', (t) async {
    const dirPath = String.fromEnvironment('SHOT_DIR', defaultValue: '/tmp/shots/x');
    // The language comes from the app's own setting, not the simulator locale,
    // so an Arabic pass really renders the Arabic UI.
    const shotLang = String.fromEnvironment('SHOT_LANG', defaultValue: 'en');
    Directory(dirPath).createSync(recursive: true);
    // flutter_test checks that the test left ErrorWidget.builder alone, and the
    // app sets it in main(). Save it here and put it back when the test ends.
    final savedErrorBuilder = ErrorWidget.builder;
    addTearDown(() => ErrorWidget.builder = savedErrorBuilder);
    // A retried run writes into the same directory; start from an empty manifest
    // so no screen id is recorded twice.
    // The device kind, stated by the run rather than inferred later from the frame
    // size. The verifier refuses a manifest without it: an inferred kind decides
    // which table rows the frames are filed under, and a guess there is worse than
    // no answer.
    const shotKind = String.fromEnvironment('SHOT_KIND', defaultValue: '');
    File('$dirPath/manifest.txt')
        .writeAsStringSync(shotKind.isEmpty ? '' : '# kind: $shotKind\n');
    var n = 0;
    // Frames already captured in this pass, by their bytes. Two shots that
    // produce the same image are the same screen however the widget tree got
    // there, so the second is dropped instead of being written under a new id.
    final capturedBytes = <List<int>>[];
    var shotCalls = 0;
    bool sameAsEarlier(List<int> bytes) {
      for (final prev in capturedBytes) {
        if (prev.length != bytes.length) continue;
        var same = true;
        for (var i = 0; i < bytes.length; i++) {
          if (prev[i] != bytes[i]) { same = false; break; }
        }
        if (same) return true;
      }
      return false;
    }

    Future<bool> shot(String label, {Offset? at, String? expect}) async {
      // A screenshot taken too early can return the previous surface, so an
      // image that repeats an earlier frame is retried before it is dropped.
      for (var attempt = 0; attempt < 3; attempt++) {
        await b.convertFlutterSurfaceToImage();
        await t.pump();
        final bytes = await b.takeScreenshot('s${shotCalls++}');
        if (sameAsEarlier(bytes)) {
          debugPrint('SKIP $label: identical to an earlier frame (try ${attempt + 1})');
          await pumpFor(t, 800);
          continue;
        }
        capturedBytes.add(bytes);
        final p = '$dirPath/${(++n).toString().padLeft(2, '0')}.png';
        File(p).writeAsBytesSync(bytes);
        // The guard reads this: which screen each file is.
        // Which screen this frame is, in the form two frames can be compared by: the
        // guard refuses two ids that record one marker, so this is the screen and not
        // the content that happens to be on it.
        // A heuristic that silently renames a screen is how a tab was lost this
        // morning, so where the step declared what it meant to photograph, the derived
        // name has to contain it and the set fails loudly, naming both, when it does not.
        final mk = screenMarker(t, at: at);
        if (expect != null && expect.isNotEmpty && !mk.contains(expect)) {
          throw StateError('the step declared it was photographing "$expect" and the frame '
              'named $label is on "$mk": the marker and the tap disagree, so the name the '
              'guard compares by would be wrong');
        }
        File('$dirPath/manifest.txt').writeAsStringSync(
            '$p $label#$n${mk.isEmpty ? '' : ' marker=$mk'}' + '\n',
            mode: FileMode.append);
        debugPrint('SHOT $n $label');
        return true;
      }
      return false;
    }

    // Screens already photographed. A screen captured under one id is never
    // photographed again under another, so a tap that lands in a nested flow
    // cannot fill the set with the same screen under different names.
    // The screen's text signature is a hint, not the decision: a screen whose
    // texts repeat is still photographed, and the image comparison above drops
    // it only when the pixels really are the same. Deciding on the text alone
    // skipped real screens and missed repeats at the same time.
    final seen = <String>{};
    final usedMarkers = <String, String>{};
    Future<bool> shotScreen(String label, {Offset? at, String? expect}) async {
      if (!seen.add(pageSig(t))) {
        debugPrint('NOTE $label: same text signature as an earlier screen');
      }
      // A screen this walk already photographed, reached again under another id: the
      // app draws both ids on one surface. Record that instead of photographing it
      // twice - the guard refuses two ids on one marker, and a frame that has to be
      // dropped is better not written at all.
      final mk = screenMarker(t, at: at);
      final owner = usedMarkers[mk];
      if (mk.isNotEmpty && owner != null && owner != label) {
        _gap(dirPath, label, 'the app draws $label on the same screen as $owner',
            reason: 'one-surface');
        return true;
      }
      final ok = await shot(label, at: at, expect: expect);
      if (ok && mk.isNotEmpty) usedMarkers[mk] = label;
      return ok;
    }
    final sp = await SharedPreferences.getInstance();
    // Smoke mode proves the walk can reach the home screen and then stops. It runs
    // with no fixtures and no seeded preferences on purpose: a seeded simulator is
    // what hid the first-open paywall from this lane, because the seed made the
    // popup irrelevant while a real first launch was covered by it. Absent the
    // define nothing below changes.
    if (!smokeMode) {
    // Fixture: a plausible used device, for screenshots only. Never runs in a real install.
    final _dn = DateTime.now();
    String _ds(int ago) {
      final x = _dn.subtract(Duration(days: ago));
      return '${x.year.toString().padLeft(4, '0')}-${x.month.toString().padLeft(2, '0')}-${x.day.toString().padLeft(2, '0')}';
    }
    await sp.setInt('done_turkce-anlam', 138);
    await sp.setInt('done_paragraf', 106);
    await sp.setInt('done_sozel-mantik', 60);
    await sp.setInt('done_mat-temel', 133);
    await sp.setInt('done_mat-problemler', 60);
    await sp.setInt('done_geometri', 132);
    await sp.setString('last_bank', 'turkce-anlam');
    await sp.setInt('best_mock', 88);
    await sp.setString('mock_free_day', _ds(0));
    await sp.setBool('is_premium', true);
    // The app opens a paywall once on a first launch (PaywallPage.showOnce with
    // this flag, added 18 December). On a fresh simulator that popup covers the
    // home screen, the tab bar never resolves, and the walk dies at 'tabs'. The
    // paywall is still captured deliberately as 'pro' from Settings, so this
    // suppresses the automatic popup without dropping a screen from the set.
    await sp.setBool('pw_shown_first', true);
    await sp.setString('uiLang', shotLang);
    }
    await Future.any([app.main(), Future<void>.delayed(const Duration(seconds: 45))]);
    await pumpFor(t, 7000);

    var closedModals = 0;
    for (var k = 0; k < 3; k++) {
      final c = closeIcon(t);
      if (c == null) break;
      closedModals++;
      debugPrint('STEP close');
      await t.tapAt(c);
      await pumpFor(t, 2000);
    }

    // This app reaches Arabic only through its in-app toggle, never the device
    // locale, so flip it before the first frame when a non-English run is asked for.
    final _lang = Platform.environment['LANG_CODE'] ?? '';
    if (_lang.isNotEmpty && _lang != 'en') {
      try {
        final st = t.state<dgsapp.LetPrepAppState>(find.byType(dgsapp.LetPrepApp));
        if (st.mounted) {
          st.toggleLanguage();
          await pumpFor(t, 2000);
          debugPrint('STEP toggled locale to $_lang');
        }
      } catch (e) {
        debugPrint('STEP toggle failed $e');
      }
    }

    var steps = 0;
    while (steps < 12 && navTargets(t).length < 2) {
      final p = goButton(t);
      if (p == null) break;
      debugPrint('STEP go $steps');
      await t.tapAt(p);
      await pumpFor(t, 2500);
      steps++;
    }
    final tabs0 = navTargets(t);
    // A modal that opened after onboarding covers the home screen without being a
    // crash: the app launched, drew, and never reached the walk's first step. That is
    // the shape that broke this lane, so smoke mode checks the modal is dismissible
    // and that the bar resolves once it is gone.
    if (smokeMode && tabs0.length < 2) {
      for (var k = 0; k < 3; k++) {
        final c = closeIcon(t);
        if (c == null) break;
        closedModals++;
        debugPrint('STEP close after onboarding');
        await t.tapAt(c);
        await pumpFor(t, 2000);
      }
    }
    await shotScreen('main',
        at: tabs0.isEmpty ? null : tabs0.first,
        expect: tabs0.isEmpty ? null : navLabelAt(t, tabs0.first));
    final tabs = requireNavTargets(t, 'tabs');
    // The tab loop is only meaningful on the home screen. If onboarding never
    // finished, fail here instead of photographing the same screen four times.
    if (tabs.length < 2) {
      throw StateError('home screen not reached: ${tabs.length} tabs after onboarding');
    }
    debugPrint('STEP tabs ${tabs.length} lang=$shotLang');
    if (smokeMode) {
      debugPrint('SMOKE ok: home reached with ${tabs.length} tabs after $steps onboarding '
          'step(s) and $closedModals dismissed modal(s), with no fixtures seeded');
      return;
    }
    final home = tabs.first;
    var tabNo = 0;
    for (final p in tabs) {
      if (n >= 9) break;
      // The bar's first destination is the home screen, and the "main" frame is
      // already that screen. Photographing it again under a tab id would claim a
      // screen the walker never left.
      if ((p.dx - home.dx).abs() < 8 && (p.dy - home.dy).abs() < 8) {
        debugPrint('SKIP tab: the first destination is the home screen, which main already is');
        continue;
      }
      // Back to the home tab before every tab shot: a tap that lands in a nested
      // flow would otherwise leave the next tab shot photographing that flow.
      await t.tapAt(home);
      await pumpFor(t, 1500);
      await t.tapAt(p);
      await pumpFor(t, 2500);
      if (navTargets(t).length < 2) {
        // That tap opened a nested flow instead of switching tabs. Back out so
        // the next shot is not taken inside it.
        debugPrint('BACK tab${tabNo + 1}: left the shell');
        await t.binding.handlePopRoute();
        await pumpFor(t, 1500);
        continue;
      }
      final label = 'tab${tabNo + 1}';
      // The label under the destination the walk just tapped is the screen's own name,
      // and the frame has to agree with it.
      final tabLabel = navLabelAt(t, p);
      var ok = await shotScreen(label, at: p, expect: tabLabel);
      if (!ok) {
        debugPrint('RETRY $label: the frame repeated an earlier one');
        await t.tapAt(home);
        await pumpFor(t, 1200);
        await t.tapAt(p);
        await pumpFor(t, 3000);
        ok = navTargets(t).length >= 2 &&
            await shotScreen(label, at: p, expect: tabLabel);
      }
      if (!ok) {
        // A destination that is in the bar and was tapped, but produced no frame,
        // is a screen this run meant to take and did not. Recording nothing here
        // is how a set of five quietly became four.
        throw StateError('the $label destination is in the bar and was tapped, but no frame '
            'came back for it: after a retry the shot still repeated an earlier screen');
      }
      tabNo++;
    }
    await t.tapAt(home);
    await pumpFor(t, 2000);
    // A tablet layout can fit the whole page on screen. Dragging then produces
    // the frame we already have, the duplicate drop throws it away, and the
    // screen looks like a walker that never reached scroll. Record what
    // actually happened instead: no scroll extent on this device, with the
    // reason, so the guard can tell that apart from a stuck walker.
    final sc = find.byType(Scrollable);
    var extent = 0.0;
    var before = 0.0;
    if (sc.evaluate().isNotEmpty) {
      try {
        final st = t.state<ScrollableState>(sc.first);
        extent = st.position.maxScrollExtent;
        before = st.position.pixels;
      } catch (_) {
        extent = -1;
      }
    }
    debugPrint('SCROLL extent=$extent before=$before');
    // The scroll step stays as a check and stops shipping a frame. The scrolled state
    // is the screen main already is, and two frames of one screen is padding however
    // their hashes differ - the marker guard refuses it, and a set that has to drop
    // the frame anyway is better off not writing it.
    //
    // What the step is for is proving that content below the fold really renders, so
    // the assertion is on the scroll offset and not on the pixels: pixels differ for
    // any reason at all - a blinking cursor, an animation, a clock - and a drag that
    // moved nothing can still change them.
    if (extent < 0) {
      throw StateError('the capture could not read the scroll position on this device, so it '
          'cannot say whether this screen scrolls');
    }
    if (extent == 0) {
      debugPrint('SCROLL fits: no content below the fold on this device');
    } else if (n < 9) {
      await t.drag(sc.first, const Offset(0, -420));
      await pumpFor(t, 1500);
      var after = before;
      try {
        after = t.state<ScrollableState>(find.byType(Scrollable).first).position.pixels;
      } catch (_) {}
      final moved = after - before;
      debugPrint('SCROLL extent=$extent before=$before after=$after moved=$moved');
      if (moved < 24) {
        throw StateError('the scroll drag moved the scrollable by $moved px, which is noise: '
            'extent=$extent before=$before after=$after. This step exists to prove content '
            'below the fold renders, and this capture cannot say that');
      }
    }
    if (n < 9) {
      // Back to the shell at the top before looking: the call-to-action card is above
      // the fold, and the scroll step left the home screen part-way down.
      for (var i = 0; i < 3 && navTargets(t).length < 2; i++) {
        await t.binding.handlePopRoute();
        await pumpFor(t, 1000);
      }
      await homeToTop(t, home);
      final cta = ctaButton(t);
      if (cta != null) {
        debugPrint('STEP cta');
        final before = stackTop(t);
        await t.tapAt(cta);
        await pumpFor(t, 3000);
        final why = arrivalReason(before, stackTop(t));
        if (why != null) {
          debugPrint('ARRIVED $why');
          await shotScreen('cta');
        } else {
          _gap(dirPath, 'cta', 'the tap changed nothing on the navigation stack');
        }
      }
    }
    if (n < 9) {
      // The row tap has to happen on the shell. Run from inside the practice route the
      // call-to-action step pushed, a row tap opens nothing, and the gap it records
      // would blame the app for the walk's own position.
      for (var i = 0; i < 3 && navTargets(t).length < 2; i++) {
        await t.binding.handlePopRoute();
        await pumpFor(t, 1000);
      }
      // The bank row first: it opens the bank's own screen, where midRow lands on the
      // timed-mock card and photographs the mock exam page a second time.
      final row = bankRow(t) ?? midRow(t);
      if (row != null) {
        debugPrint('STEP row');
        final before = stackTop(t);
        await t.tapAt(row);
        await pumpFor(t, 2500);
        final why = arrivalReason(before, stackTop(t));
        if (why != null) {
          debugPrint('ARRIVED $why');
          await shotScreen('detail');
        } else {
          _gap(dirPath, 'detail', 'the tap changed nothing on the navigation stack');
        }
      }
    }
    if (n < 9) {
      // The letter chip first: it is a single letter in a fixed column, while the
      // label the free-text heuristic finds can be the question itself, and a tap
      // on that answers nothing.
      final ans = optionChip(t) ?? answerRow(t);
      if (ans != null) {
        debugPrint('STEP answer');
        await t.tapAt(ans);
        await pumpFor(t, 3000);
        await shotScreen('answer');
      }
    }
    if (n < 9) {
      // Finish the round the answer step opened. The score card is a screen of
      // its own, and a set that stops mid-round never shows it.
      var finished = false;
      for (var q = 0; q < 14 && !finished; q++) {
        final opt = optionChip(t) ?? answerRow(t);
        if (opt != null) {
          await t.tapAt(opt);
          await pumpFor(t, 1200);
        }
        var next = bottomButton(t);
        if (next == null) {
          // An answer that expands its explanation pushes Next below the fold, and
          // the loop then gave up on a round that was one scroll from its score card.
          final sc = find.byType(Scrollable);
          if (sc.evaluate().isNotEmpty) {
            await t.drag(sc.first, const Offset(0, -420));
            await pumpFor(t, 900);
            next = bottomButton(t);
          }
        }
        if (next == null) break;
        await t.tapAt(next);
        await pumpFor(t, 1400);
        finished = scoreCard(t);
      }
      if (finished) {
        debugPrint('STEP results');
        await shotScreen('results');
      } else {
        // A note the verifier cannot see is a silent shortfall: the set is one screen
        // short and the guard has no line saying so.
        _gap(dirPath, 'results', 'the round did not reach its score card');
      }
    }
    if (n < 9) {
      // The timed mock is a page type the tab loop and the quiz flow never enter.
      // Back to the shell first: the quiz steps above run inside a pushed route,
      // where the bar is not on screen and its old coordinates hit the question.
      for (var i = 0; i < 3 && navTargets(t).length < 2; i++) {
        await t.binding.handlePopRoute();
        await pumpFor(t, 1200);
      }
      await homeToTop(t, home);
      final mock = mockCard(t);
      if (mock == null) {
        debugPrint('NOTE mock: the home screen shows no timed-mock card');
      } else {
        debugPrint('STEP mock');
        final before = stackTop(t);
        await t.tapAt(mock);
        await pumpFor(t, 3500);
        final why = arrivalReason(before, stackTop(t));
        if (why != null) {
          debugPrint('ARRIVED $why');
          await shotScreen('mock');
        } else {
          _gap(dirPath, 'mock', 'the timed-mock card is there but pushed no route; it is '
              'disabled until the store packages load, and this capture blocks the store host');
        }
      }
    }
    if (n < 9) {
      // The Pro screen: what the purchase is, which a store browser expects to
      // see. The Settings tab carries its own row to it.
      for (var i = 0; i < 3 && navTargets(t).length < 2; i++) {
        await t.binding.handlePopRoute();
        await pumpFor(t, 1200);
      }
      final nav = navTargets(t);
      if (nav.length >= 2) {
        await t.tapAt(nav.last);
        await pumpFor(t, 2000);
        final pro = proRow(t);
        if (pro == null) {
          debugPrint('NOTE pro: no Go Pro row on the Settings tab');
        } else {
          // The Pro screen is a paywall that renders from the live RevenueCat
          // offerings, so on a runner where they have not arrived it draws "Plans
          // are unavailable right now" and a Try again. That is not a frame to
          // ship, but neither is a set that stops trying: tap through, give the
          // offerings a bounded wait, and photograph the paywall only when it
          // actually has plans on it.
          await t.tapAt(pro);
          await pumpFor(t, 2500);
          for (var i = 0; i < 15 && plansUnavailableOn(t); i++) {
            await pumpFor(t, 3000);
          }
          if (plansUnavailableOn(t)) {
            debugPrint('STEP pro: the paywall still had no plans after 45s');
            _gap(dirPath, 'pro',
                'the Pro screen is a paywall and its plans did not load',
                reason: 'paywall');
          } else {
            final ok = await shot('pro');
            if (!ok) {
              _gap(dirPath, 'pro', 'the paywall opened but wrote no frame',
                  reason: 'paywall');
            }
          }
          // Back to the shell: the settle below expects to end on it, and a walk
          // that finishes on a pushed route is reported as failed even though
          // every frame landed.
          for (var i = 0; i < 3 && navTargets(t).length > 2; i++) {
            await t.binding.handlePopRoute();
            await pumpFor(t, 1200);
          }
        }
      } else {
        debugPrint('NOTE pro: the shell bar was not on screen to reach Settings');
      }
    }
    // Leave the app on its shell before the test ends. A walk that finishes on a
    // pushed route leaves teardown waiting for the app, and the capture is then
    // reported as failed even though every frame landed.
    // A settle loop, not a pop. The pops here were the leading suspect for the
    // UnmanagedRestorationScope assertion this run kept dying on: a pop that lands
    // while the tree is being finalised disposes a restoration bucket after its
    // scope has gone. Nothing needs to be popped - the test ends here and the next
    // device gets its own process - so this only pumps and lets the tree settle.
    for (var i = 0; i < 4; i++) {
      await pumpFor(t, 800);
    }
    // Bounded settle, then fail loud. A capture that dies in a minute naming the
    // screen it was stuck on is worth more than one killed at the job timeout
    // with no marker at all.
    for (var i = 0; i < 10 && navTargets(t).length < 2; i++) {
      await pumpFor(t, 500);
    }
    if (navTargets(t).length < 2) {
      throw StateError('the walk never came back to the shell after its last '
          'screen, so teardown would hang; the app is on: ${pageSig(t)}');
    }
    debugPrint('TEST body end shots=$n');

    // Leave the app on its shell, then prove the frames are on disk and exit. The
    // walk ending on a pushed route leaves flutter_test waiting for the app, and on
    // some apps that wait never returns: two passes finished their walk and the job
    // still died at its limit. Every frame is written by then, so the capture ends
    // here, and only after the manifest and the files agree.
    // A settle loop, not a pop. The pops here were the leading suspect for the
    // UnmanagedRestorationScope assertion this run kept dying on: a pop that lands
    // while the tree is being finalised disposes a restoration bucket after its
    // scope has gone. Nothing needs to be popped - the test ends here and the next
    // device gets its own process - so this only pumps and lets the tree settle.
    for (var i = 0; i < 4; i++) {
      await pumpFor(t, 800);
    }
    // A gap line ('- id ...') names a screen the walk recorded as not applicable,
    // and a '#' line is the manifest header that names the device kind. Neither
    // names a frame, so counting them here made a good capture fail its own flush
    // check: the header was read as a missing file called '#', and the run died
    // saying "4 frames but 5 manifest rows name 1 missing or empty files: #".
    final rows = File('$dirPath/manifest.txt')
        .readAsLinesSync()
        .where((l) =>
            l.trim().isNotEmpty && !l.startsWith('-') && !l.startsWith('#'))
        .toList();
    final missing = rows
        .map((l) => l.split(' ').first)
        .where((p) => !File(p).existsSync() || File(p).lengthSync() == 0)
        .toList();
    if (missing.isNotEmpty || rows.length != n) {
      throw StateError('the capture took $n frames but ${rows.length} manifest rows '
          'name ${missing.length} missing or empty files: ${missing.join(", ")}');
    }
    debugPrint('FLUSH ok frames=$n');
    // No exit here. `exit(0)` inside the body ends the process before the test
    // reporter sees the test finish, and the runner then prints "No tests were
    // found. 0 tests passed" and fails the job even though every frame is on
    // disk. Run 48537418126 finished its body and reported one passing test six
    // seconds later, so the body is allowed to end on its own; the job's alarm
    // still bounds a walk that never returns.
  });
}
