import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/ads/fullscreen_ads.dart';
import 'features/onboarding/onboarding_page.dart';
import 'features/paywall/paywall_page.dart';
import 'package:material_ui/material_ui.dart';

import 'features/home/home_page.dart';
import 'features/settings/settings_page.dart';
import 'l10n/strings.dart';
import 'widgets/back_scope.dart';

const kOrange = Color(0xFFBF360C);
const kPaper = Color(0xFFFFF8F3);

ThemeData buildAppTheme() {
  final cs = ColorScheme.fromSeed(
    seedColor: kOrange,
    brightness: Brightness.light,
  ).copyWith(surface: Colors.white, surfaceContainerHighest: const Color(0xFFF2E9E4));
  final ar = S.lang == 'ar';
  return ThemeData(
    useMaterial3: true,
    fontFamily: ar ? 'Almarai' : 'Poppins',
    fontFamilyFallback:
        ar ? const ['Poppins', 'AppGlyphs'] : const ['Almarai', 'AppGlyphs'],
    colorScheme: cs,
    scaffoldBackgroundColor: kPaper,
    appBarTheme: AppBarTheme(
      backgroundColor: kPaper,
      foregroundColor: const Color(0xFF2B1810),
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: ar ? 'Almarai' : 'Poppins',
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: const Color(0xFF2B1810),
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: cs.outlineVariant),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: TextStyle(
            fontFamily: ar ? 'Almarai' : 'Poppins',
            fontFamilyFallback:
        ar ? const ['Poppins', 'AppGlyphs'] : const ['Almarai', 'AppGlyphs'],
            fontSize: 16,
            fontWeight: FontWeight.w700),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: cs.primaryContainer,
      height: 68,
    ),
  );
}

class LetPrepApp extends StatefulWidget {
  const LetPrepApp({super.key, this.initialLocale});

  final Locale? initialLocale;

  @override
  State<LetPrepApp> createState() => LetPrepAppState();
}

class LetPrepAppState extends State<LetPrepApp> with WidgetsBindingObserver {
  late Locale _locale;

  @override
  void initState() {
    super.initState();
    _locale = widget.initialLocale ?? const Locale('en');
    S.lang = _locale.languageCode;
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) FullScreenAds.onAppPaused();
    if (state == AppLifecycleState.resumed) FullScreenAds.onAppResumed();
  }

  void toggleLanguage() {
    setState(() {
      // Three languages now, so the button cycles instead of flipping: English,
      // Arabic, Turkish, back to English.
      final next = switch (_locale.languageCode) {
        'en' => 'ar',
        'ar' => 'tr',
        _ => 'en',
      };
      _locale = Locale(next);
      S.lang = next;
      // Remember the choice so it overrides the device language from now on.
      unawaited(_rememberLanguage(next));
    });
  }

  Future<void> _rememberLanguage(String code) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(uiLangKey, code);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: FullScreenAds.messengerKey,
      title: S.t('appTitle'),
      locale: _locale,
      supportedLocales: const [Locale('en'), Locale('ar'), Locale('tr')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: buildAppTheme(),
      home: HomeShell(onToggleLanguage: toggleLanguage),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.onToggleLanguage});

  final VoidCallback onToggleLanguage;

  @override
  State<HomeShell> createState() => HomeShellState();
}

class HomeShellState extends State<HomeShell> {
  int _tab = 0;
  bool _onboarded = true;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((prefs) {
      if (!mounted) return;
      setState(() => _onboarded = prefs.getBool('onboarded') ?? false);
      // First open: show what Pro includes once, after the home screen is up.
      if (_onboarded) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          PaywallPage.showOnce(
              context, 'pw_shown_first', PaywallSource.firstOpen,
              delay: const Duration(milliseconds: 1500));
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_onboarded) {
      return OnboardingPage(onDone: () async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('onboarded', true);
        if (mounted) setState(() => _onboarded = true);
      });
    }
    final pages = [
      HomePage(),
      SettingsPage(onToggleLanguage: widget.onToggleLanguage),
    ];
    return BackScope(
      message: S.t('pressBackAgain'),
      onBack: () {
        if (_tab == 0) return false;
        setState(() => _tab = 0);
        return true;
      },
      child: Scaffold(
      body: IndexedStack(index: _tab, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          NavigationDestination(
              icon: const Icon(Icons.school_rounded), label: S.t('tabHome')),
          NavigationDestination(
              icon: const Icon(Icons.settings_rounded), label: S.t('tabSettings')),
        ],
      ),
    ),
    );
  }
}
