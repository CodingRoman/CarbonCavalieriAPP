import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'l10n/app_localizations.dart';

class CamberMeasureScreen extends StatefulWidget {
  const CamberMeasureScreen({super.key});

  @override
  State<CamberMeasureScreen> createState() => _CamberMeasureScreenState();
}

class _CamberMeasureScreenState extends State<CamberMeasureScreen> {
  StreamSubscription<AccelerometerEvent>? _subscription;
  double _angle = 0.0;
  bool _isCalibrated = false;
  double _calibrationOffset = 0.0;

  // Smoothing buffer
  static const int _smoothingWindow = 20;
  final List<double> _angleBuffer = [];

  @override
  void initState() {
    super.initState();
    _startListening();
  }

  void _startListening() {
    _subscription = accelerometerEventStream().listen((event) {
      // Only use X-axis for measurement
      // Calculate angle from X-axis in degrees
      final magnitude = math.sqrt(event.x * event.x + event.y * event.y + event.z * event.z);
      final normalizedX = (event.x / magnitude).clamp(-1.0, 1.0);
      final rawAngle = math.asin(normalizedX) * 180 / math.pi;

      // Add to buffer for smoothing
      _angleBuffer.add(rawAngle);
      if (_angleBuffer.length > _smoothingWindow) {
        _angleBuffer.removeAt(0);
      }

      // Calculate average
      final avgAngle = _angleBuffer.reduce((a, b) => a + b) / _angleBuffer.length;

      setState(() {
        _angle = avgAngle - _calibrationOffset;
      });
    });
  }

  void _calibrate() {
    // Set current raw angle as calibration offset
    // Buffer is cleared so calibration takes effect immediately
    _angleBuffer.clear();
    setState(() {
      _calibrationOffset = _angle + _calibrationOffset;
      _isCalibrated = true;
    });
  }

  void _reset() {
    setState(() {
      _calibrationOffset = 0.0;
      _isCalibrated = false;
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final displayAngle = _angle.toStringAsFixed(1);
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;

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
              l10n.camberMeasure,
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SafeArea(
        child: isLandscape ? _buildLandscapeLayout(l10n, displayAngle) : _buildPortraitLayout(l10n, displayAngle),
      ),
    );
  }

  Widget _buildPortraitLayout(AppLocalizations l10n, String displayAngle) {
    return Column(
      children: [
        const SizedBox(height: 10),
        Expanded(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildAngleIndicator(size: 120),
                const SizedBox(height: 16),
                _buildAngleDisplay(displayAngle, fontSize: 48),
                const SizedBox(height: 8),
                if (_isCalibrated) _buildCalibratedBadge(),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Text(
            l10n.camberInstructions,
            style: TextStyle(color: Colors.grey[400], fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ),
        _buildButtons(),
      ],
    );
  }

  Widget _buildLandscapeLayout(AppLocalizations l10n, String displayAngle) {
    return Column(
      children: [
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: Center(
                  child: _buildAngleIndicator(size: 100),
                ),
              ),
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildAngleDisplay(displayAngle, fontSize: 56),
                      const SizedBox(height: 8),
                      if (_isCalibrated) _buildCalibratedBadge(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Text(
            l10n.camberInstructions,
            style: TextStyle(color: Colors.grey[400], fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ),
        _buildButtons(),
      ],
    );
  }

  Widget _buildAngleIndicator({required double size}) {
    return Container(
      width: size,
      height: size * 1.8,
      decoration: BoxDecoration(
        border: Border.all(
          color: _angle.abs() < 0.5
              ? Colors.green
              : _angle.abs() < 2.0
                  ? Colors.orange
                  : Colors.red,
          width: 3,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.rotate(
            angle: _angle * math.pi / 180 * -1,
            child: Container(
              width: 3,
              height: size * 0.8,
              decoration: BoxDecoration(
                color: const Color(0xFFE53935),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Container(
            width: 10,
            height: 10,
            decoration: const BoxDecoration(
              color: Color(0xFFE53935),
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAngleDisplay(String displayAngle, {required double fontSize}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            displayAngle,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
              color: _angle.abs() < 0.5
                  ? Colors.green
                  : _angle.abs() < 2.0
                      ? Colors.orange
                      : Colors.red,
            ),
          ),
          Text(
            '°',
            style: TextStyle(
              fontSize: fontSize * 0.5,
              fontWeight: FontWeight.bold,
              color: _angle.abs() < 0.5
                  ? Colors.green
                  : _angle.abs() < 2.0
                      ? Colors.orange
                      : Colors.red,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalibratedBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.green),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check, color: Colors.green, size: 14),
          SizedBox(width: 4),
          Text(
            'Calibrated',
            style: TextStyle(color: Colors.green, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildButtons() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 12),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: _calibrate,
              icon: const Icon(Icons.tune),
              label: Text(AppLocalizations.of(context)!.calibrate),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE53935),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: _reset,
              icon: const Icon(Icons.refresh),
              label: Text(AppLocalizations.of(context)!.reset),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey[700],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
