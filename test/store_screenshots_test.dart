// Store screenshots. Run locally with:
//   STORE_SHOTS=1 flutter test test/store_screenshots_test.dart
// Output: build/store_shots/<lang>/<n>.png at 1290x2796. Not part of CI.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dgsprep/app.dart';
import 'package:dgsprep/l10n/strings.dart';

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
      const noto = '/usr/share/fonts/truetype/noto';
      await _font('Roboto', ['$noto/NotoSans-Regular.ttf']);
      await _font('NotoSansArabic', ['$noto/NotoSansArabic-Regular.ttf']);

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

      // ---- EN pass ----
      await pump(const LetPrepApp());
      await loadAssets();
      await shoot(); // 1 home
      await tester.tap(find.text(S.t('subTurkceAnlam')));
      await settle(3);
      await shoot(); // 2 practice question
      await tester.tap(find.byType(Card).first);
      await settle(2);
      await shoot(); // 3 answered with explanation
      await pump(const LetPrepApp());
      await loadAssets();
      await tester.tap(find.byIcon(Icons.settings));
      await shoot(); // 4 settings
      await tester.tap(find.text(S.t('getPro')));
      await shoot(); // 5 paywall

      // ---- AR pass ----
      S.lang = 'ar';
      await pump(const LetPrepApp(initialLocale: Locale('ar')));
      await loadAssets();
      lang = 'ar';
      n = 0;
      await shoot(); // ar 1 home
      await tester.tap(find.text(S.t('subTurkceAnlam')));
      await settle(3);
      await shoot(); // ar 2 practice question
    },
  );
}
