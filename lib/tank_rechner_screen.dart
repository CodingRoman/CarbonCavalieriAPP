import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'dart:math' as math;
import 'l10n/app_localizations.dart';
import 'timer_service.dart';
import 'timer_screen.dart';

class TankRechnerScreen extends StatefulWidget {
  final Function(int)? onNavigateToTab;

  const TankRechnerScreen({super.key, this.onNavigateToTab});

  @override
  State<TankRechnerScreen> createState() => _TankRechnerScreenState();
}

class _TankRechnerScreenState extends State<TankRechnerScreen>
    with TickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  late TextEditingController _tankVolumenController;
  late TextEditingController _restMengeController;
  late TextEditingController _fahrzeitMinutenController;
  late TextEditingController _fahrzeitSekundenController;
  final FocusNode _focusNode = FocusNode();

  late AnimationController _calculateButtonController;
  late AnimationController _resultController;
  late Animation<double> _buttonScaleAnimation;
  late Animation<double> _resultFadeAnimation;
  late Animation<double> _resultSlideAnimation;

  double? _ergebnisMinuten;
  double? _ergebnisSekunden;
  bool _hasCalculated = false;

  @override
  void initState() {
    super.initState();

    _tankVolumenController = TextEditingController(text: '123');
    _restMengeController = TextEditingController();
    _fahrzeitMinutenController = TextEditingController();
    _fahrzeitSekundenController = TextEditingController();

    // Check for preset time from Timer/Stopwatch
    if (TimerService.presetMinutes != null || TimerService.presetSeconds != null) {
      _fahrzeitMinutenController.text = TimerService.presetMinutes?.toString() ?? '';
      _fahrzeitSekundenController.text = TimerService.presetSeconds?.toString() ?? '';
      TimerService.clearPreset();
    }

    // Button Animation
    _calculateButtonController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _buttonScaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(
        parent: _calculateButtonController,
        curve: Curves.easeInOut,
      ),
    );

    // Result Animation
    _resultController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _resultFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _resultController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );
    _resultSlideAnimation = Tween<double>(begin: 50.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _resultController,
        curve: const Interval(0.0, 0.8, curve: Curves.elasticOut),
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;

  void _checkForPresetTime() {
    if (TimerService.presetMinutes != null || TimerService.presetSeconds != null) {
      _fahrzeitMinutenController.text = TimerService.presetMinutes?.toString() ?? '';
      _fahrzeitSekundenController.text = TimerService.presetSeconds?.toString() ?? '';
      TimerService.clearPreset();
    }
  }

  void refreshFromService() {
    if (TimerService.presetMinutes != null || TimerService.presetSeconds != null) {
      _fahrzeitMinutenController.text = TimerService.presetMinutes?.toString() ?? '';
      _fahrzeitSekundenController.text = TimerService.presetSeconds?.toString() ?? '';
      TimerService.clearPreset();
      setState(() {}); // Rebuild to update UI
    }
  }

  @override
  void dispose() {
    _tankVolumenController.dispose();
    _restMengeController.dispose();
    _fahrzeitMinutenController.dispose();
    _fahrzeitSekundenController.dispose();
    _focusNode.dispose();
    _calculateButtonController.dispose();
    _resultController.dispose();
    super.dispose();
  }

  void _closeKeyboard() {
    FocusScope.of(context).unfocus();
    HapticFeedback.lightImpact();
  }

  void _berechnen() {
    final l10n = AppLocalizations.of(context)!;
    _closeKeyboard();

    final tankVolumen = double.tryParse(_tankVolumenController.text);
    final restMenge = double.tryParse(_restMengeController.text);
    final fahrzeitMinuten = int.tryParse(_fahrzeitMinutenController.text);
    final fahrzeitSekunden = int.tryParse(_fahrzeitSekundenController.text);

    if (tankVolumen == null ||
        restMenge == null ||
        fahrzeitMinuten == null ||
        fahrzeitSekunden == null) {
      _showError(l10n.fillAllFields);
      return;
    }

    if (restMenge >= tankVolumen) {
      _showError(l10n.restMustBeSmaller);
      return;
    }

    final verbrauchteMenge = tankVolumen - restMenge;
    final gegebeneZeit = fahrzeitMinuten * 60 + fahrzeitSekunden;

    if (verbrauchteMenge <= 0 || gegebeneZeit <= 0) {
      _showError(l10n.invalidValues);
      return;
    }

    final maximaleZeit = (tankVolumen / verbrauchteMenge) * gegebeneZeit;

    setState(() {
      _ergebnisMinuten = (maximaleZeit / 60).floorToDouble();
      _ergebnisSekunden = maximaleZeit % 60;
      _hasCalculated = true;
    });

    _resultController.forward(from: 0);
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFFE53935),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    // Check for preset time from Timer/Stopwatch
    _checkForPresetTime();
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: false,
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
              l.tankrechner,
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Oberer Bereich - Eingabefelder
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Tank Icon
                    Center(
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.0, end: 1.0),
                        duration: const Duration(milliseconds: 1000),
                        builder: (context, value, child) {
                          return Transform.scale(
                            scale: 0.8 + (0.2 * value),
                            child: Opacity(
                              opacity: value,
                              child: child,
                            ),
                          );
                        },
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFFE53935),
                              width: 3,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFE53935).withOpacity(0.3),
                                blurRadius: 20,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.local_gas_station,
                            size: 40,
                            color: Color(0xFFE53935),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Input Fields
                    _buildInputField(
                      controller: _tankVolumenController,
                      label: l.tankVolume,
                      icon: Icons.speed,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    ),
                    const SizedBox(height: 12),

                    _buildInputField(
                      controller: _restMengeController,
                      label: l.restAmount,
                      icon: Icons.water_drop_outlined,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    ),
                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: _buildInputField(
                            controller: _fahrzeitMinutenController,
                            label: l.minutes,
                            icon: Icons.timer,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(2),
                              _MaxValueFormatter(59),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildInputField(
                            controller: _fahrzeitSekundenController,
                            label: l.seconds,
                            icon: Icons.timer_outlined,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(2),
                              _MaxValueFormatter(59),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Ergebnis wenn bereits berechnet
                    if (_hasCalculated)
                      AnimatedBuilder(
                        animation: _resultController,
                        builder: (context, child) {
                          return Opacity(
                            opacity: _resultFadeAnimation.value,
                            child: Transform.translate(
                              offset: Offset(0, _resultSlideAnimation.value),
                              child: child,
                            ),
                          );
                        },
                        child: _buildResultCard(l),
                      ),
                  ],
                ),
              ),
            ),

            // Unterer Bereich - Button
            Padding(
              padding: const EdgeInsets.all(24),
              child: GestureDetector(
                onTapDown: (_) => _calculateButtonController.forward(),
                onTapUp: (_) {
                  _calculateButtonController.reverse();
                  _berechnen();
                },
                onTapCancel: () => _calculateButtonController.reverse(),
                child: AnimatedBuilder(
                  animation: _buttonScaleAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _buttonScaleAnimation.value,
                      child: child,
                    );
                  },
                  child: Container(
                    height: 60,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFE53935), Color(0xFFB71C1C)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFE53935).withOpacity(0.4),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.calculate, color: Colors.white),
                          const SizedBox(width: 10),
                          Text(
                            l.calculate,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: Colors.grey[800]!,
          width: 1,
        ),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        style: const TextStyle(color: Colors.white, fontSize: 16),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.grey[400]),
          prefixIcon: Icon(icon, color: const Color(0xFFE53935)),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 16,
          ),
        ),
      ),
    );
  }

  Widget _buildResultCard(AppLocalizations l) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFFE53935).withOpacity(0.2),
            const Color(0xFFE53935).withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFE53935).withOpacity(0.5),
          width: 2,
        ),
      ),
      child: Column(
        children: [
          Text(
            l.maxDrivingTime,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              TweenAnimationBuilder<int>(
                tween: IntTween(begin: 0, end: _ergebnisMinuten!.toInt()),
                duration: const Duration(milliseconds: 1000),
                builder: (context, value, child) {
                  return Text(
                    '$value',
                    style: const TextStyle(
                      color: Color(0xFFE53935),
                      fontSize: 42,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                },
              ),
              Text(
                ' ${l.minutes} ',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                ),
              ),
              TweenAnimationBuilder<int>(
                tween: IntTween(begin: 0, end: _ergebnisSekunden!.toInt()),
                duration: const Duration(milliseconds: 1000),
                builder: (context, value, child) {
                  return Text(
                    '$value',
                    style: const TextStyle(
                      color: Color(0xFFE53935),
                      fontSize: 42,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                },
              ),
              Text(
                ' ${l.seconds}',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Button to set timer
          if (_ergebnisMinuten != null || _ergebnisSekunden != null)
            ElevatedButton.icon(
              onPressed: () {
                // Round down to nearest 30 seconds
                int totalSeconds = ((_ergebnisMinuten?.toInt() ?? 0) * 60 + (_ergebnisSekunden?.toInt() ?? 0));
                int roundedSeconds = (totalSeconds ~/ 30) * 30;
                int minutes = roundedSeconds ~/ 60;
                int seconds = roundedSeconds % 60;

                TimerService.setPresetTime(minutes, seconds, reset: true);
                // Switch to Timer tab or push Timer screen
                if (widget.onNavigateToTab != null) {
                  widget.onNavigateToTab!.call(2);
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const TimerScreen()),
                  );
                }
              },
              icon: const Icon(Icons.timer, size: 20),
              label: Text(l.timer),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE53935),
                foregroundColor: Colors.white,
              ),
            ),
          const SizedBox(height: 12),
          // Benzin Animation
          SizedBox(
            height: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(15, (index) {
                return TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.3, end: 1.0),
                  duration: Duration(milliseconds: 500 + (index * 50)),
                  builder: (context, value, child) {
                    return Container(
                      width: 5,
                      height: 10 + (8 * math.sin(index * 0.5)),
                      margin: const EdgeInsets.symmetric(horizontal: 1.5),
                      decoration: BoxDecoration(
                        color: Color(0xFFE53935).withOpacity(value),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    );
                  },
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

// InputFormatter zur Begrenzung auf maximalen Wert
class _MaxValueFormatter extends TextInputFormatter {
  final int maxValue;

  _MaxValueFormatter(this.maxValue);

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return newValue;
    }

    final intValue = int.tryParse(newValue.text);
    if (intValue == null) {
      return oldValue;
    }

    if (intValue > maxValue) {
      return oldValue;
    }

    return newValue;
  }
}
