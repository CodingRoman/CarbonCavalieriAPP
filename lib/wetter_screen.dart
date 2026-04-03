import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:geolocator/geolocator.dart';
import 'l10n/app_localizations.dart';
import 'timer_service.dart';

class WetterScreen extends StatefulWidget {
  const WetterScreen({super.key});

  @override
  State<WetterScreen> createState() => _WetterScreenState();
}

class _WetterScreenState extends State<WetterScreen> with AutomaticKeepAliveClientMixin {
  final TextEditingController _ortController = TextEditingController();
  bool _isLade = false;
  String? _fehler;

  // Modi: 'vorschau' oder 'renn'
  String _modus = 'vorschau';

  // Wetterdaten
  Map<String, dynamic>? _wetterDaten;
  String? _gefundenerOrt;

  // API Key - muss durch deinen eigenen ersetzt werden!
  static const String _apiKey = '27c80abb39614af9a12143938261203';

  @override
  void initState() {
    super.initState();
    _checkHomeTrack();
  }

  @override
  bool get wantKeepAlive => true;

  void _checkHomeTrack() {
    if (TimerService.homeTrack != null && TimerService.homeTrack!.isNotEmpty) {
      _ortController.text = TimerService.homeTrack!;
      // Load weather automatically
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _wetterLaden();
      });
    }
  }

  void refreshFromService() {
    _checkHomeTrack();
  }

  String _getLanguageCode() {
    final locale = Localizations.localeOf(context);
    const langMap = {
      'de': 'de',
      'en': 'en',
      'es': 'es',
      'fr': 'fr',
      'nl': 'nl',
      'it': 'it',
      'sv': 'sv',
    };
    return langMap[locale.languageCode] ?? 'de';
  }

  Future<void> _getCurrentLocation() async {
    final l10n = AppLocalizations.of(context)!;

    setState(() {
      _isLade = true;
      _fehler = null;
    });

    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _fehler = l10n.locationNotFound;
          _isLade = false;
        });
        return;
      }

      // Check permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _fehler = l10n.locationNotFound;
            _isLade = false;
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _fehler = l10n.locationNotFound;
          _isLade = false;
        });
        return;
      }

      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.low,
      );

      // Update text field and load weather
      _ortController.text = '${position.latitude},${position.longitude}';
      await _wetterLaden();
    } catch (e) {
      setState(() {
        _fehler = l10n.locationNotFound;
        _isLade = false;
      });
    }
  }

  Future<void> _wetterLaden() async {
    final l10n = AppLocalizations.of(context)!;
    final languageCode = _getLanguageCode();

    if (_ortController.text.isEmpty) {
      setState(() {
        _fehler = l10n.pleaseEnterLocation;
        _gefundenerOrt = null;
      });
      return;
    }

    setState(() {
      _isLade = true;
      _fehler = null;
      _gefundenerOrt = null;
    });

    try {
      final url = Uri.parse(
        'https://api.weatherapi.com/v1/forecast.json?key=$_apiKey&q=${_ortController.text}&days=3&aqi=no&alerts=no&lang=$languageCode'
      );

      final antwort = await http.get(url);

      if (antwort.statusCode == 200) {
        final daten = json.decode(antwort.body);
        setState(() {
          _wetterDaten = daten;
          _gefundenerOrt = daten['location']['name'] != null
              ? '${daten['location']['name']}, ${daten['location']['country']}'
              : null;
          _isLade = false;
        });
      } else if (antwort.statusCode == 401) {
        setState(() {
          _fehler = l10n.apiKeyInvalid;
          _gefundenerOrt = null;
          _isLade = false;
        });
      } else if (antwort.statusCode == 400) {
        setState(() {
          _fehler = l10n.locationNotFound;
          _gefundenerOrt = null;
          _isLade = false;
        });
      } else {
        setState(() {
          _fehler = l10n.errorLoading;
          _gefundenerOrt = null;
          _isLade = false;
        });
      }
    } catch (e) {
      setState(() {
        _fehler = l10n.networkError;
        _gefundenerOrt = null;
        _isLade = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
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
              l10n.wetter,
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location, color: Colors.white),
            onPressed: _isLade ? null : _getCurrentLocation,
            tooltip: 'Use current location',
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Modus-Auswahl
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: _ModusButton(
                      label: l10n.preview,
                      icon: Icons.calendar_today,
                      isSelected: _modus == 'vorschau',
                      onTap: () => setState(() => _modus = 'vorschau'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _ModusButton(
                      label: l10n.raceMode,
                      icon: Icons.speed,
                      isSelected: _modus == 'renn',
                      onTap: () => setState(() => _modus = 'renn'),
                    ),
                  ),
                ],
              ),
            ),

            // Ort-Eingabe
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.grey[900],
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: Colors.grey[800]!),
                      ),
                      child: TextField(
                        controller: _ortController,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: l10n.enterLocation,
                          hintStyle: TextStyle(color: Colors.grey[600]),
                          prefixIcon: const Icon(Icons.location_on, color: Color(0xFFE53935)),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                        ),
                        onSubmitted: (_) => _wetterLaden(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFE53935),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.search, color: Colors.white),
                      onPressed: _wetterLaden,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Gefundener Ort
            if (_gefundenerOrt != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE53935).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE53935)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle, color: Color(0xFFE53935), size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _gefundenerOrt!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Fehlermeldung
            if (_fehler != null)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  _fehler!,
                  style: const TextStyle(color: Color(0xFFE53935)),
                ),
              ),

            // Lade-Indikator
            if (_isLade)
              const CircularProgressIndicator(color: Color(0xFFE53935)),

            // Wetterdaten anzeigen
            if (_wetterDaten != null && !_isLade)
              Expanded(
                child: _modus == 'vorschau'
                    ? _buildVorschauModus()
                    : _buildRennModus(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildVorschauModus() {
    final forecast = _wetterDaten!['forecast']['forecastday'] as List;

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: forecast.length,
      itemBuilder: (context, index) {
        final tag = forecast[index];
        return _buildTagCard(tag, index == 0);
      },
    );
  }

  Widget _buildRennModus() {
    final forecast = _wetterDaten!['forecast']['forecastday'] as List;
    final heute = forecast[0];
    final stunden = heute['hour'] as List;

    // Nur Stunden ab aktueller Stunde anzeigen
    final jetzteStunde = DateTime.now().hour;
    final relevanteStunden = stunden.where((s) {
      return s['time_epoch'] > DateTime.now().subtract(const Duration(hours: 1)).millisecondsSinceEpoch / 1000;
    }).toList();

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: relevanteStunden.length,
      itemBuilder: (context, index) {
        final stunde = relevanteStunden[index];
        return _buildStundeCard(stunde, index);
      },
    );
  }

  Widget _buildTagCard(Map<String, dynamic> tag, bool isHeute) {
    final datum = DateTime.parse(tag['date']);
    final wochentag = _getWochentag(datum.weekday);
    final datumStr = '${datum.day}.${datum.month}.';

    final condition = tag['day']['condition']['text'] as String;
    final iconUrl = 'https:${tag['day']['condition']['icon']}';
    final tempMax = tag['day']['maxtemp_c'].round();
    final tempMin = tag['day']['mintemp_c'].round();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(15),
        border: isHeute
            ? Border.all(color: const Color(0xFFE53935), width: 2)
            : null,
      ),
      child: Row(
        children: [
          // Datum
          SizedBox(
            width: 80,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isHeute ? AppLocalizations.of(context)!.today : wochentag,
                  style: TextStyle(
                    color: isHeute ? const Color(0xFFE53935) : Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  datumStr,
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),

          // Wetter-Icon und Zustand
          Expanded(
            child: Row(
              children: [
                Image.network(iconUrl, width: 40, height: 40, errorBuilder: (_, __, ___) =>
                  const Icon(Icons.cloud, color: Colors.white70)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    condition,
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),

          // Temperatur
          Text(
            '$tempMin° / $tempMax°',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStundeCard(Map<String, dynamic> stunde, int index) {
    final zeit = DateTime.parse(stunde['time']);
    final stundeStr = '${zeit.hour}:00';

    final condition = stunde['condition']['text'] as String;
    final iconUrl = 'https:${stunde['condition']['icon']}';
    final temp = stunde['temp_c'].round();
    final wind = stunde['wind_kph'].round();
    final regen = stunde['chance_of_rain'] as int;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(15),
        border: index == 0
            ? Border.all(color: const Color(0xFFE53935), width: 2)
            : null,
      ),
      child: Row(
        children: [
          // Zeit
          SizedBox(
            width: 60,
            child: Text(
              stundeStr,
              style: TextStyle(
                color: index == 0 ? const Color(0xFFE53935) : Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ),

          // Wetter-Icon und Zustand
          Expanded(
            child: Row(
              children: [
                Image.network(iconUrl, width: 36, height: 36, errorBuilder: (_, __, ___) =>
                  const Icon(Icons.cloud, color: Colors.white70)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    condition,
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),

          // Regen-Wahrscheinlichkeit
          if (regen > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.3),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.water_drop, color: Colors.blue, size: 14),
                  Text(
                    '$regen%',
                    style: const TextStyle(color: Colors.blue, fontSize: 12),
                  ),
                ],
              ),
            ),

          // Temperatur und Wind
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$temp°',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              Text(
                '$wind km/h',
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _getWochentag(int wochentag) {
    const tage = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];
    return tage[wochentag - 1];
  }
}

class _ModusButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _ModusButton({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE53935) : Colors.grey[900],
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isSelected ? const Color(0xFFE53935) : Colors.grey[800]!,
            width: 2,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
