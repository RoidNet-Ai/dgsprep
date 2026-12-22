// Store screenshots. Run locally with:
//   STORE_SHOTS=1 flutter test test/store_screenshots_test.dart
// Output: build/store_shots/<lang>/<n>.png at 1290x2796. Not part of CI.
// The fonts come from the app's own pubspec (Poppins and Almarai).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dgsprep/app.dart';
import 'package:dgsprep/l10n/strings.dart';
import 'package:dgsprep/widgets/choice_tile.dart';

Future<void> _font(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final p in paths) {
    loader.addFont(
      Future.value(ByteData.sublistView(File(p).readAsBytesSync())),
    );
  }
  await loader.load();
}

void main() {
  testWidgets(
    'store screenshots',
    skip: Platform.environment['STORE_SHOTS'] == null,
    (tester) async {
      final sdk = Platform.environment['FLUTTER_ROOT'] ??
          '${Platform.environment['HOME']}/flutter';
      await _font('MaterialIcons', [
        '$sdk/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
      ]);
      await _font('Poppins', [
        'assets/fonts/poppins/Poppins-Regular.ttf',
        'assets/fonts/poppins/Poppins-Bold.ttf',
      ]);
      await _font('Almarai', [
        'assets/fonts/almarai/Almarai-Regular.ttf',
        'assets/fonts/almarai/Almarai-Bold.ttf',
      ]);

      tester.view.physicalSize = const Size(1290, 2796);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      SharedPreferences.setMockInitialValues({});

      // Fresh key per pump: reusing one GlobalKey preserves old app state.
      var key = GlobalKey();
      Future<void> pump(Widget child) async {
        key = GlobalKey();
        await tester.pumpWidget(RepaintBoundary(key: key, child: child));
      }

      Future<void> settle([int pumps = 6]) async {
        for (var i = 0; i < pumps; i++) {
          await tester.pump(const Duration(milliseconds: 400));
        }
      }

      Future<void> loadAssets() async {
        await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 400));
        });
        await settle(2);
      }

      var n = 0;
      var lang = 'en';
      Future<void> shoot() async {
        n++;
        await settle();
        await tester.runAsync(() async {
          final boundary = key.currentContext!.findRenderObject()!
              as RenderRepaintBoundary;
          final image = await boundary.toImage(pixelRatio: 3);
          final bytes =
              await image.toByteData(format: ui.ImageByteFormat.png);
          final file = File('build/store_shots/$lang/$n.png')
            ..createSync(recursive: true);
          file.writeAsBytesSync(bytes!.buffer.asUint8List());
        });
      }

      Future<void> open(String label) async {
        await tester.scrollUntilVisible(find.text(label), 200,
            scrollable: find.byType(Scrollable).first);
        await tester.tap(find.text(label));
        await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 500));
        });
        await settle(3);
      }


      Future<void> pass(String code) async {
        S.lang = code;
        lang = code;
        n = 0;
        SharedPreferences.setMockInitialValues({'onboarded': true, 'done_turkce-anlam': 64, 'done_paragraf': 22, 'done_sozel-mantik': 9, 'done_mat-temel': 41, 'done_mat-problemler': 15, 'done_geometri': 6, 'best_mock': 68});
        await pump(LetPrepApp(initialLocale: Locale(code)));
        await loadAssets();
        await shoot(); // 1 home
        await open(S.t('subTurkceAnlam'));
        await shoot(); // 2 question
        await tester.tap(find.byType(ChoiceTile).first);
        await settle(2);
        await shoot(); // 3 answered + rationale
        await pump(LetPrepApp(initialLocale: Locale(code)));
        await loadAssets();
        await open(S.t('subSozelMantik'));
        await tester.tap(find.byType(ChoiceTile).first);
        await settle(2);
        await shoot(); // 4 logic answered
        await pump(LetPrepApp(initialLocale: Locale(code)));
        await loadAssets();
        await open(S.t('subParagraf'));
        await tester.tap(find.byType(ChoiceTile).first);
        await settle(2);
        await shoot(); // 5 paragraph answered
        await pump(LetPrepApp(initialLocale: Locale(code)));
        await loadAssets();
        await open(S.t('subGeometri'));
        await tester.tap(find.byType(ChoiceTile).first);
        await settle(2);
        await shoot(); // 6 geometry answered
        await pump(LetPrepApp(initialLocale: Locale(code)));
        await loadAssets();
        await open(S.t('mockShort'));
        await shoot(); // 7 timed mock
        await pump(LetPrepApp(initialLocale: Locale(code)));
        await loadAssets();
        await tester.tap(find.byIcon(Icons.settings_rounded));
        await settle(2);
        await shoot(); // 8 settings
        // Onboarded but not pro: clearing every key puts the app on the
        // onboarding screen, where there is no settings icon to tap.
        SharedPreferences.setMockInitialValues({'onboarded': true});
        await pump(LetPrepApp(initialLocale: Locale(code)));
        await loadAssets();
        await tester.tap(find.byIcon(Icons.settings_rounded));
        await settle(2);
        await tester.tap(find.text(S.t('getPro')));
        await shoot(); // 9 paywall
      }

      await pass('en');
      await pass('tr');
      await pass('ar');

      // The paywall's offering read arms a five second store timeout when the
      // app starts. Left pending, the binding refuses the test after the tree
      // is gone; let it fire so the run ends clean.
      await tester.pump(const Duration(seconds: 6));
    },
  );
}
