import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'l10n/app_localizations.dart';
import 'splash_screen.dart';

class OnboardingScreen extends StatefulWidget {
  final Function(Locale) onLocaleChanged;

  const OnboardingScreen({super.key, required this.onLocaleChanged});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _currentPage = 0;
  Locale? _selectedLocale;

  List<_OnboardingPage> _buildPages() {
    // Access locale through context to create dependency
    final l10n = AppLocalizations.of(context)!;
    return [
      _OnboardingPage(
        title: l10n.selectLanguage,
        content: '',
        icon: Icons.language,
        isLanguageSelection: true,
      ),
      _OnboardingPage(
        title: l10n.appFeatures,
        content: l10n.appFeatureDescription,
        icon: Icons.info_outline,
        isFeatureSummary: true,
      ),
      _OnboardingPage(
        title: l10n.welcomeTitle,
        content: l10n.welcomeMessage,
        icon: Icons.check_circle,
        isWelcome: true,
      ),
    ];
  }

  void _nextPage() {
    if (_currentPage < _buildPages().length - 1) {
      setState(() {
        _currentPage++;
      });
    } else {
      _completeOnboarding();
    }
  }

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_completed', true);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => SplashScreen(
          initialLocale: _selectedLocale ?? const Locale('de'),
          onLocaleChanged: widget.onLocaleChanged,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = _buildPages();
    final currentPageData = pages[_currentPage];

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('images/carbon.png'),
                fit: BoxFit.cover,
                opacity: 0.3,
              ),
            ),
          ),
          // Content
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 40),
                // Logo
                ColorFiltered(
                  colorFilter: const ColorFilter.mode(
                    Colors.white,
                    BlendMode.srcIn,
                  ),
                  child: Image.asset(
                    'images/logo.png',
                    width: 200,
                    height: 200,
                  ),
                ),
                const SizedBox(height: 40),
                // Page indicator
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(pages.length, (index) {
                    return Container(
                      width: 12,
                      height: 12,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: index == _currentPage
                            ? const Color(0xFFE53935)
                            : Colors.grey[600],
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 40),
                // Page content
                Expanded(
                  child: _buildPageContent(currentPageData),
                ),
                // Navigation button
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: _buildNavigationButton(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageContent(_OnboardingPage page) {
    if (page.isLanguageSelection) {
      return _buildLanguageSelection();
    } else if (page.isFeatureSummary) {
      return _buildFeatureSummary(page);
    } else if (page.isWelcome) {
      return _buildWelcomePage(page);
    }
    return const SizedBox.shrink();
  }

  Widget _buildLanguageSelection() {
    final l10n = AppLocalizations.of(context)!;

    final languages = [
      _LanguageData(locale: const Locale('de'), name: l10n.german, flag: '🇩🇪'),
      _LanguageData(locale: const Locale('en'), name: l10n.english, flag: '🇬🇧'),
      _LanguageData(locale: const Locale('es'), name: l10n.spanish, flag: '🇪🇸'),
      _LanguageData(locale: const Locale('nl'), name: l10n.dutch, flag: '🇳🇱'),
      _LanguageData(locale: const Locale('it'), name: l10n.italian, flag: '🇮🇹'),
      _LanguageData(locale: const Locale('sv'), name: l10n.swedish, flag: '🇸🇪'),
      _LanguageData(locale: const Locale('fr'), name: l10n.french, flag: '🇫🇷'),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Text(
            l10n.selectLanguage,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.selectLanguageHint,
            style: TextStyle(
              color: Colors.grey[400],
              fontSize: 16,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          ...languages.map((lang) => _buildLanguageTile(lang)),
        ],
      ),
    );
  }

  Widget _buildLanguageTile(_LanguageData lang) {
    final isSelected = _selectedLocale?.languageCode == lang.locale.languageCode;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedLocale = lang.locale;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFE53935).withOpacity(0.2)
              : Colors.grey[900],
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? const Color(0xFFE53935) : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Text(
              lang.flag,
              style: const TextStyle(fontSize: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                lang.name,
                style: TextStyle(
                  color: isSelected ? const Color(0xFFE53935) : Colors.white,
                  fontSize: 18,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: Color(0xFFE53935),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureSummary(_OnboardingPage page) {
    final l10n = AppLocalizations.of(context)!;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Icon(
            page.icon as IconData,
            size: 60,
            color: const Color(0xFFE53935),
          ),
          const SizedBox(height: 24),
          Text(
            l10n.appFeatures,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          _buildFeatureItem(
            icon: Icons.timer,
            title: l10n.timer,
            description: l10n.featureTimerDesc,
          ),
          const SizedBox(height: 16),
          _buildFeatureItem(
            icon: Icons.local_gas_station,
            title: l10n.tankrechner,
            description: l10n.featureTankrechnerDesc,
          ),
          const SizedBox(height: 16),
          _buildFeatureItem(
            icon: Icons.cloud,
            title: l10n.wetter,
            description: l10n.featureWetterDesc,
          ),
          const SizedBox(height: 16),
          _buildFeatureItem(
            icon: Icons.tune,
            title: l10n.setupSheet,
            description: l10n.featureSetupDesc,
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[900]?.withOpacity(0.8),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: const Color(0xFFE53935).withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: const Color(0xFFE53935),
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    color: Colors.grey[400],
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomePage(_OnboardingPage page) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 40),
          Icon(
            Icons.favorite,
            size: 80,
            color: const Color(0xFFE53935),
          ),
          const SizedBox(height: 32),
          Text(
            AppLocalizations.of(context)!.welcomeTitle,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFFE53935).withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFFE53935).withOpacity(0.3),
                width: 2,
              ),
            ),
            child: Column(
              children: [
                Text(
                  AppLocalizations.of(context)!.welcomeMessage,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE53935),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Text(
                    'WELCOMEAPP',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  AppLocalizations.of(context)!.save5Percent,
                  style: TextStyle(
                    color: Colors.grey[400],
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationButton() {
    final l10n = AppLocalizations.of(context)!;
    final isLastPage = _currentPage == _buildPages().length - 1;
    final canProceed = _currentPage == 0 ? _selectedLocale != null : true;

    return GestureDetector(
      onTap: canProceed ? _nextPage : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 60,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: canProceed
                ? [const Color(0xFFE53935), const Color(0xFFB71C1C)]
                : [Colors.grey[700]!, Colors.grey[800]!],
          ),
          borderRadius: BorderRadius.circular(30),
          boxShadow: canProceed
              ? [
                  BoxShadow(
                    color: const Color(0xFFE53935).withOpacity(0.4),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                isLastPage ? l10n.getStarted : l10n.continueButton,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                isLastPage ? Icons.rocket_launch : Icons.arrow_forward,
                color: Colors.white,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingPage {
  final String title;
  final String content;
  final IconData icon;
  final bool isLanguageSelection;
  final bool isFeatureSummary;
  final bool isWelcome;

  _OnboardingPage({
    required this.title,
    required this.content,
    required this.icon,
    this.isLanguageSelection = false,
    this.isFeatureSummary = false,
    this.isWelcome = false,
  });
}

class _LanguageData {
  final Locale locale;
  final String name;
  final String flag;

  _LanguageData({
    required this.locale,
    required this.name,
    required this.flag,
  });
}
