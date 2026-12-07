import 'package:material_ui/material_ui.dart';

import 'features/home/home_page.dart';
import 'features/settings/settings_page.dart';
import 'l10n/strings.dart';

const kOrange = Color(0xFFBF360C);
const kPaper = Color(0xFFFAF6FC);

class LetPrepApp extends StatefulWidget {
  const LetPrepApp({super.key, this.initialLocale});

  final Locale? initialLocale;

  @override
  State<LetPrepApp> createState() => LetPrepAppState();
}

class LetPrepAppState extends State<LetPrepApp> {
  late Locale _locale;

  @override
  void initState() {
    super.initState();
    _locale = widget.initialLocale ?? const Locale('en');
    S.lang = _locale.languageCode;
  }

  void toggleLanguage() {
    setState(() {
      final next = _locale.languageCode == 'en' ? 'ar' : 'en';
      _locale = Locale(next);
      S.lang = next;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DGS Hazırlık: Dikey Geçiş',
      locale: _locale,
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Poppins',
        fontFamilyFallback: const ['Almarai'],
        colorScheme: ColorScheme.fromSeed(seedColor: kOrange),
        scaffoldBackgroundColor: kPaper,
        appBarTheme: const AppBarTheme(
          backgroundColor: kOrange,
          foregroundColor: Colors.white,
        ),
      ),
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

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(),
      SettingsPage(onToggleLanguage: widget.onToggleLanguage),
    ];
    return Scaffold(
      body: IndexedStack(index: _tab, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          NavigationDestination(
              icon: const Icon(Icons.timer), label: S.t('tabHome')),
          NavigationDestination(
              icon: const Icon(Icons.settings), label: S.t('tabSettings')),
        ],
      ),
    );
  }
}
