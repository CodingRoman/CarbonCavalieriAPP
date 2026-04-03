import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'l10n/app_localizations.dart';
import 'background_widget.dart';
import 'timer_service.dart';
import 'vehicle_service.dart';
import 'data/dmc_vereine.dart';

class SettingsScreen extends StatefulWidget {
  final Locale currentLocale;
  final Function(Locale) onLocaleChanged;
  final VoidCallback? onBrandChanged;

  const SettingsScreen({
    super.key,
    required this.currentLocale,
    required this.onLocaleChanged,
    this.onBrandChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String? _selectedBrand;

  @override
  void initState() {
    super.initState();
    _loadBrand();
  }

  Future<void> _loadBrand() async {
    await VehicleService.loadBrand();
    if (mounted) {
      setState(() {
        _selectedBrand = VehicleService.selectedBrand;
      });
    }
  }

  Future<void> _selectBrand(String brand) async {
    await VehicleService.setBrand(brand);
    if (mounted) {
      setState(() {
        _selectedBrand = brand;
      });
      widget.onBrandChanged?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // Alphabetically sorted languages
    final languages = [
      _LanguageOption(locale: const Locale('de'), name: l10n.german),
      _LanguageOption(locale: const Locale('en'), name: l10n.english),
      _LanguageOption(locale: const Locale('es'), name: l10n.spanish),
      _LanguageOption(locale: const Locale('nl'), name: l10n.dutch),
      _LanguageOption(locale: const Locale('it'), name: l10n.italian),
      _LanguageOption(locale: const Locale('sv'), name: l10n.swedish),
      _LanguageOption(locale: const Locale('fr'), name: l10n.french),
    ];

    // Sort alphabetically by name
    languages.sort((a, b) => a.name.compareTo(b.name));

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Row(
          children: [
            SvgPicture.asset(
              'images/logo.svg',
              width: 30,
              height: 30,
              colorFilter: const ColorFilter.mode(
                Colors.white,
                BlendMode.srcIn,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              l10n.settings,
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
      ),
      body: BackgroundImage(child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Home track input
          Container(
            decoration: BoxDecoration(
              color: Colors.grey[900],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        color: Color(0xFFE53935),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        l10n.homeTrack,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(color: Colors.white24, height: 1),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Autocomplete<Club>(
                    initialValue: TextEditingValue(text: TimerService.homeTrack ?? ''),
                    optionsBuilder: (TextEditingValue textEditingValue) {
                      if (textEditingValue.text.isEmpty) {
                        return const Iterable<Club>.empty();
                      }
                      return sucheClubs(textEditingValue.text);
                    },
                    displayStringForOption: (Club club) => club.anzeige,
                    fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
                      return TextField(
                        controller: controller,
                        focusNode: focusNode,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: l10n.enterHomeTrack,
                          hintStyle: TextStyle(color: Colors.grey[500]),
                          filled: true,
                          fillColor: Colors.grey[800],
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide.none,
                          ),
                          prefixIcon: const Icon(Icons.place, color: Color(0xFFE53935)),
                        ),
                        onChanged: (value) {
                          TimerService.setHomeTrack(value);
                        },
                      );
                    },
                    optionsViewBuilder: (context, onSelected, options) {
                      return Align(
                        alignment: Alignment.topLeft,
                        child: Material(
                          elevation: 4,
                          color: Colors.grey[900],
                          borderRadius: BorderRadius.circular(8),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxHeight: 200, maxWidth: 350),
                            child: ListView.builder(
                              padding: EdgeInsets.zero,
                              shrinkWrap: true,
                              itemCount: options.length,
                              itemBuilder: (context, index) {
                                final option = options.elementAt(index);
                                return ListTile(
                                  leading: const Icon(Icons.place, color: Color(0xFFE53935), size: 20),
                                  title: Text(
                                    option.anzeige,
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                  onTap: () {
                                    onSelected(option);
                                    // Set homeTrack AFTER onSelected to preserve the city
                                    TimerService.setHomeTrack(option.ort);
                                  },
                                );
                              },
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Vehicle brand selection
          Container(
            decoration: BoxDecoration(
              color: Colors.grey[900],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.directions_car,
                        color: Color(0xFFE53935),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        l10n.vehicleBrand,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(color: Colors.white24, height: 1),
                if (_selectedBrand != null)
                  ListTile(
                    title: Text(
                      _selectedBrand!,
                      style: const TextStyle(
                        color: Color(0xFFE53935),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    trailing: const Icon(Icons.check, color: Color(0xFFE53935)),
                    onTap: () => _showBrandPicker(context),
                  )
                else
                  ListTile(
                    title: Text(
                      l10n.selectVehicleBrand,
                      style: TextStyle(color: Colors.grey[500]),
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white54, size: 16),
                    onTap: () => _showBrandPicker(context),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Language selection
          Container(
            decoration: BoxDecoration(
              color: Colors.grey[900],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.language,
                        color: Color(0xFFE53935),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        l10n.language,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(color: Colors.white24, height: 1),
                ...languages.map((lang) => _buildLanguageTile(
                  context,
                  lang,
                  widget.currentLocale,
                  widget.onLocaleChanged,
                )),
              ],
            ),
          ),
        ],
      )),
    );
  }

  void _showBrandPicker(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.directions_car, color: Color(0xFFE53935)),
                    const SizedBox(width: 12),
                    Text(
                      l10n.vehicleBrand,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(color: Colors.white24),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: VehicleService.brands.length,
                  itemBuilder: (context, index) {
                    final brand = VehicleService.brands[index];
                    final isSelected = brand == _selectedBrand;
                    return ListTile(
                      title: Text(
                        brand,
                        style: TextStyle(
                          color: isSelected ? const Color(0xFFE53935) : Colors.white,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                      trailing: isSelected
                          ? const Icon(Icons.check, color: Color(0xFFE53935))
                          : null,
                      onTap: () {
                        _selectBrand(brand);
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLanguageTile(
    BuildContext context,
    _LanguageOption lang,
    Locale currentLocale,
    Function(Locale) onLocaleChanged,
  ) {
    final isSelected = currentLocale.languageCode == lang.locale.languageCode;

    return ListTile(
      title: Text(
        lang.name,
        style: TextStyle(
          color: isSelected ? const Color(0xFFE53935) : Colors.white,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      trailing: isSelected
          ? const Icon(Icons.check, color: Color(0xFFE53935))
          : null,
      onTap: () => onLocaleChanged(lang.locale),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }
}

class _LanguageOption {
  final Locale locale;
  final String name;

  _LanguageOption({required this.locale, required this.name});
}
