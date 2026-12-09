// PAYWALL_SHOT=1 flutter test test/paywall_shot_test.dart -> build/pw/paywall.png
// Renders the paywall with the spec prices (previewPackages hook) for App
// Store review reference. Skipped in the default test run.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:dgsprep/app.dart';
import 'package:dgsprep/features/paywall/paywall_page.dart';
import 'package:dgsprep/l10n/strings.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

Package _pkg(String id, double price, String ps, String title) => Package(
      id,
      PackageType.custom,
      StoreProduct(id, 'd', title, price, ps, 'TRY'),
      PresentedOfferingContext('default', null, null),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'paywall shot',
    skip: Platform.environment['PAYWALL_SHOT'] == null,
    (tester) async {
      final sdk = Platform.environment['FLUTTER_ROOT']!;
      Future<ByteData> f(String p) async =>
          File(p).readAsBytesSync().buffer.asByteData();
      final poppins = FontLoader('Poppins')
        ..addFont(f('assets/fonts/poppins/Poppins-Regular.ttf'))
        ..addFont(f('assets/fonts/poppins/Poppins-Bold.ttf'));
      await poppins.load();
      final alm = FontLoader('Almarai')
        ..addFont(f('assets/fonts/almarai/Almarai-Regular.ttf'))
        ..addFont(f('assets/fonts/almarai/Almarai-Bold.ttf'));
      await alm.load();
      final icons = FontLoader('MaterialIcons')
        ..addFont(f(
            '$sdk/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf'));
      await icons.load();

      S.lang = 'en';
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);

      final packages = [
        _pkg('pro_weekly', 99.99, 'TRY 99.99', 'Weekly'),
        _pkg('pro_monthly', 199.99, 'TRY 199.99', 'Monthly'),
        _pkg('pro_yearly', 1499.99, 'TRY 1,499.99', 'Yearly'),
        _pkg('pro_lifetime', 2999.99, 'TRY 2,999.99', 'Lifetime'),
      ];

      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: buildAppTheme(),
            home: PaywallPage(previewPackages: packages),
          ),
        ),
      );
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
      await tester.runAsync(() async {
        final b =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final img = await b.toImage(pixelRatio: 2);
        final data = await img.toByteData(format: ui.ImageByteFormat.png);
        File('build/pw/paywall.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(data!.buffer.asUint8List());
      });
    },
  );
}
