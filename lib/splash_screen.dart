import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'l10n/app_localizations.dart';
import 'webview_screen.dart';
import 'tank_rechner_screen.dart';
import 'timer_screen.dart';
import 'wetter_screen.dart';
import 'setup_sheet_screen.dart';
import 'impressum_screen.dart';
import 'datenschutz_screen.dart';
import 'settings_screen.dart';
import 'background_widget.dart';
import 'onboarding_screen.dart';
import 'camber_measure_screen.dart';
import 'vehicle_service.dart';

class SplashScreen extends StatefulWidget {
  final Locale? initialLocale;
  final Function(Locale)? onLocaleChanged;

  const SplashScreen({
    super.key,
    this.initialLocale,
    this.onLocaleChanged,
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.elasticOut),
      ),
    );

    _controller.forward();

    // Check for onboarding
    _checkOnboarding();
  }

  Future<void> _checkOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    final onboardingCompleted = prefs.getBool('onboarding_completed') ?? false;

    // Marke laden bevor zur Hauptseite navigiert wird
    await VehicleService.loadBrand();

    // Nach 2 Sekunden zur Hauptseite wechseln
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    if (!onboardingCompleted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => OnboardingScreenWrapper(
            onLocaleChanged: widget.onLocaleChanged ?? (_) {},
          ),
        ),
      );
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => HomeScreenWrapper(
          initialLocale: widget.initialLocale,
          onLocaleChanged: widget.onLocaleChanged ?? (_) {},
        )),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Hintergrundbild
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('images/carbon.png'),
                fit: BoxFit.cover,
                opacity: 0.3,
              ),
            ),
          ),
          // Logo
          Center(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Opacity(
                  opacity: _fadeAnimation.value,
                  child: Transform.scale(
                    scale: _scaleAnimation.value,
                    child: child,
                  ),
                );
              },
              child: ColorFiltered(
                colorFilter: const ColorFilter.mode(
                  Colors.white,
                  BlendMode.srcIn,
                ),
                child: Image.asset(
                  'images/logo.png',
                  width: 350,
                  height: 350,
                ),
              ),
            ),
          ),
          // App-Name unter dem Logo
          Positioned(
            bottom: 100,
            left: 0,
            right: 0,
            child: AnimatedBuilder(
              animation: _fadeAnimation,
              builder: (context, child) {
                return Opacity(
                  opacity: _fadeAnimation.value,
                  child: child,
                );
              },
              child: const Column(
                children: [
                  Text(
                    'RC Carbon Cavalieri',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Mobilapp',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// HomeScreenWrapper - wrapper für die Hauptseite mit Localization
class HomeScreenWrapper extends StatefulWidget {
  final Locale? initialLocale;
  final Function(Locale)? onLocaleChanged;

  const HomeScreenWrapper({
    super.key,
    this.initialLocale,
    this.onLocaleChanged,
  });

  @override
  State<HomeScreenWrapper> createState() => _HomeScreenWrapperState();
}

class _HomeScreenWrapperState extends State<HomeScreenWrapper> {
  late Locale _locale;

  @override
  void initState() {
    super.initState();
    _locale = widget.initialLocale ?? const Locale('de');
  }

  void _changeLocale(Locale newLocale) {
    setState(() {
      _locale = newLocale;
    });
    widget.onLocaleChanged?.call(newLocale);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RC Carbon Cavalieri',
      debugShowCheckedModeBanner: false,
      locale: _locale,
      supportedLocales: const [
        Locale('de'),
        Locale('en'),
        Locale('es'),
        Locale('fr'),
        Locale('nl'),
        Locale('it'),
        Locale('sv'),
      ],
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: Colors.black,
        scaffoldBackgroundColor: Colors.black,
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFE53935),
          secondary: Color(0xFFE53935),
          surface: Colors.black,
          onPrimary: Colors.white,
          onSecondary: Colors.white,
          onSurface: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Colors.white),
          bodyMedium: TextStyle(color: Colors.white),
          bodySmall: TextStyle(color: Colors.white),
        ),
      ),
      home: HomeScreen(
        currentLocale: _locale,
        onLocaleChanged: _changeLocale,
      ),
    );
  }
}

// OnboardingScreenWrapper - wrapper for onboarding with localization
class OnboardingScreenWrapper extends StatefulWidget {
  final Function(Locale)? onLocaleChanged;

  const OnboardingScreenWrapper({
    super.key,
    this.onLocaleChanged,
  });

  @override
  State<OnboardingScreenWrapper> createState() => _OnboardingScreenWrapperState();
}

class _OnboardingScreenWrapperState extends State<OnboardingScreenWrapper> {
  Locale _locale = const Locale('en');

  void _changeLocale(Locale newLocale) {
    setState(() {
      _locale = newLocale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RC Carbon Cavalieri',
      debugShowCheckedModeBanner: false,
      locale: _locale,
      supportedLocales: const [
        Locale('de'),
        Locale('en'),
        Locale('es'),
        Locale('fr'),
        Locale('nl'),
        Locale('it'),
        Locale('sv'),
      ],
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: Colors.black,
        scaffoldBackgroundColor: Colors.black,
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFE53935),
          secondary: Color(0xFFE53935),
          surface: Colors.black,
          onPrimary: Colors.white,
          onSecondary: Colors.white,
          onSurface: Colors.white,
        ),
      ),
      home: OnboardingScreen(
        onLocaleChanged: (locale) {
          _changeLocale(locale);
          widget.onLocaleChanged?.call(locale);
        },
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  final Locale currentLocale;
  final Function(Locale) onLocaleChanged;

  const HomeScreen({
    super.key,
    required this.currentLocale,
    required this.onLocaleChanged,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  final GlobalKey _tankRechnerKey = GlobalKey();
  final GlobalKey _timerScreenKey = GlobalKey();
  final GlobalKey _wetterScreenKey = GlobalKey();
  final GlobalKey _camberMeasureKey = GlobalKey();
  final GlobalKey _webViewScreenKey = GlobalKey();

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      WebViewScreen(key: _webViewScreenKey),
      TankRechnerScreen(key: _tankRechnerKey, onNavigateToTab: _onItemTapped),
      TimerScreen(key: _timerScreenKey, onNavigateToTab: _onItemTapped),
      const SetupSheetScreen(),
      WetterScreen(key: _wetterScreenKey),
      CamberMeasureScreen(key: _camberMeasureKey),
    ];
  }

  void _onBrandChanged() {
    final state = _webViewScreenKey.currentState;
    if (state != null) {
      (state as dynamic).reloadWithBrandUrl();
    }
  }

  void _onItemTapped(int index) {
    // Close drawer first if it's open
    Navigator.of(context).maybePop();
    setState(() {
      _selectedIndex = index;
    });
    // Refresh Tankrechner if switching to it
    if (index == 1) {
      final state = _tankRechnerKey.currentState;
      if (state != null && state.mounted) {
        (state as dynamic).refreshFromService();
      }
    }
    // Refresh Timer if switching to it
    if (index == 2) {
      final state = _timerScreenKey.currentState;
      if (state != null && state.mounted) {
        (state as dynamic).refreshFromService();
      }
    }
    // Refresh Wetter if switching to it
    if (index == 4) {
      final state = _wetterScreenKey.currentState;
      if (state != null && state.mounted) {
        (state as dynamic).refreshFromService();
      }
    }
  }

  void _openPage(Widget page, String title) {
    Navigator.pop(context);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu, color: Colors.white),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
      ),
      drawer: _buildDrawer(l10n),
      body: BackgroundImage(
        child: IndexedStack(
          index: _selectedIndex,
          children: _screens,
        ),
      ),
    );
  }

  Widget _buildDrawer(AppLocalizations l10n) {
    return Drawer(
      backgroundColor: Colors.grey[900],
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 30, left: 20, right: 20, bottom: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFFE53935).withOpacity(0.8),
                  const Color(0xFFE53935).withOpacity(0.3),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ColorFiltered(
                  colorFilter: const ColorFilter.mode(
                    Colors.white,
                    BlendMode.srcIn,
                  ),
                  child: Image.asset(
                    'images/logo.png',
                    width: 100,
                    height: 100,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'RC Carbon Cavalieri',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          _buildDrawerItem(
            icon: Icons.language,
            title: l10n.webseite,
            isSelected: _selectedIndex == 0,
            onTap: () => _onItemTapped(0),
          ),
          _buildDrawerItem(
            icon: Icons.local_gas_station,
            title: l10n.tankrechner,
            isSelected: _selectedIndex == 1,
            onTap: () => _onItemTapped(1),
          ),
          _buildDrawerItem(
            icon: Icons.timer,
            title: l10n.timer,
            isSelected: _selectedIndex == 2,
            onTap: () => _onItemTapped(2),
          ),
          _buildDrawerItem(
            icon: Icons.tune,
            title: l10n.setupSheet,
            isSelected: _selectedIndex == 3,
            onTap: () => _onItemTapped(3),
          ),
          _buildDrawerItem(
            icon: Icons.cloud,
            title: l10n.wetter,
            isSelected: _selectedIndex == 4,
            onTap: () => _onItemTapped(4),
          ),
          _buildDrawerItem(
            icon: Icons.straighten,
            title: l10n.camberMeasure,
            isSelected: _selectedIndex == 5,
            onTap: () => _onItemTapped(5),
          ),
          const Divider(color: Colors.white24, height: 30),
          _buildDrawerItem(
            icon: Icons.settings,
            title: l10n.settings,
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SettingsScreen(
                    currentLocale: widget.currentLocale,
                    onLocaleChanged: widget.onLocaleChanged,
                    onBrandChanged: _onBrandChanged,
                  ),
                ),
              );
            },
          ),
          _buildDrawerItem(
            icon: Icons.info_outline,
            title: l10n.impressum,
            onTap: () => _openPage(const ImpressumScreen(), l10n.impressum),
          ),
          _buildDrawerItem(
            icon: Icons.privacy_tip_outlined,
            title: l10n.datenschutz,
            onTap: () => _openPage(const DatenschutzScreen(), l10n.datenschutz),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              '${l10n.version} 1.0.1',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isSelected = false,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isSelected ? const Color(0xFFE53935) : Colors.white70,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isSelected ? const Color(0xFFE53935) : Colors.white,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      selectedTileColor: const Color(0xFFE53935).withOpacity(0.1),
      onTap: onTap,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
    );
  }
}