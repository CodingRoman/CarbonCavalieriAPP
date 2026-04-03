import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'l10n/app_localizations.dart';
import 'setup_storage.dart';

// Text Input Field Widget
class _TextFieldWidget extends StatefulWidget {
  final String label;
  final String value;
  final Function(String) onChanged;

  const _TextFieldWidget({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  State<_TextFieldWidget> createState() => _TextFieldWidgetState();
}

class _TextFieldWidgetState extends State<_TextFieldWidget> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void didUpdateWidget(_TextFieldWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Only update if value changed externally and controller text differs
    if (widget.value != oldWidget.value && _controller.text != widget.value) {
      _controller.text = widget.value;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[850],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[700]!, width: 1),
      ),
      child: TextField(
        controller: _controller,
        style: const TextStyle(color: Colors.white, fontSize: 14),
        decoration: InputDecoration(
          labelText: widget.label,
          labelStyle: TextStyle(color: Colors.grey[400], fontSize: 12),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        onChanged: widget.onChanged,
      ),
    );
  }
}

// Setup Data Model
class SetupData {
  String name;
  String vehicle;
  String track;
  DateTime date;

  // Track Conditions
  String trackSize;
  String traction;
  String surface;
  double? temperature;
  double? humidity;

  // Drivetrain
  String escType;
  String motorType;
  String batteryType;
  int? motorGear;
  int? spurGear;

  // Diff Oils
  String diffFront;
  String diffCenter;
  String diffRear;

  // Tires
  String frontTireType;
  String frontTireFoam;
  String rearTireType;
  String rearTireFoam;

  // Front Shocks
  String frontShockCap;
  String frontShockCapMaterial;
  double frontShockSpacer;
  String frontShockOil;
  String frontShockPistons;
  String frontShockSpring;
  int frontShockTopMount; // 0-3: outer to inner
  int frontShockBottomMount; // 0-1: outer to inner

  // Rear Shocks
  String rearShockCap;
  String rearShockCapMaterial;
  double rearShockSpacer;
  String rearShockOil;
  String rearShockPistons;
  String rearShockSpring;
  int rearShockTopMount; // 0-3: outer to inner
  int rearShockBottomMount; // 0-1: outer to inner

  // Front Suspension
  int frontCamberLinkPosition;
  int frontAckerman;
  double frontCamber;
  double frontRideHeight;
  double frontShockLength;
  double frontToeAngle;
  double frontReboundStop;
  bool frontSwayBarUse;
  double? frontSwayBarSize;
  int frontUpperLinkPosition; // 0=oben, 1=mitte, 2=unten
  int frontUpperLinkPosition2; // 0=vorne, 1=mitte, 2=hinten
  int frontLowerLinkPosition; // 0=oben, 1=mitte, 2=unten
  int frontKickup; // 0=hoch, 1=mittel, 2=niedrig

  // Rear Suspension
  int rearCamberLinkPosition;
  double rearCamberAngle;
  double rearRideHeight;
  double rearShockLength;
  double rearToe;
  double rearDroop;
  bool rearSwayBarUse;
  double? rearSwayBarSize;
  String rearUpperLinkLength; // lang, mittel, kurz
  int rearUpperLinkPosition; // 0=oben, 1=mitte, 2=unten
  int rearLowerLinkPosition; // 0=oben, 1=mitte, 2=unten
  int rearAntiSquat; // 0=hoch, 1=mittel, 2=niedrig

  // Body & Wing
  String body;
  String wing;
  String wingPositionFront;
  String wingPositionRear;
  double wingAngle;

  // Wheelbase
  double wheelbaseFront;
  double wheelbaseRear;
  String wheelbaseAdjustment;

  // Balance
  int balancePositionA;
  int balancePositionB;
  int balancePositionC;

  // Option Parts
  String? frontUpperArm;
  String? frontLowerArm;
  String? rearLowerArm;
  double? frontCarbonCover;
  double? rearCarbonCover;

  // Notes
  String notes;

  SetupData({
    this.name = '',
    this.vehicle = '',
    this.track = '',
    DateTime? date,
    this.trackSize = 'medium',
    this.traction = 'medium',
    this.surface = 'medium',
    this.temperature,
    this.humidity,
    this.escType = '',
    this.motorType = '',
    this.batteryType = 'standard',
    this.motorGear,
    this.spurGear,
    this.diffFront = '5000',
    this.diffCenter = '5000',
    this.diffRear = '5000',
    this.frontTireType = '',
    this.frontTireFoam = '',
    this.rearTireType = '',
    this.rearTireFoam = '',
    this.frontShockCap = 'bladder',
    this.frontShockCapMaterial = 'medium',
    this.frontShockSpacer = 0,
    this.frontShockOil = '30wt',
    this.frontShockPistons = '1.3mm x 6',
    this.frontShockSpring = 'Pink',
    this.frontShockTopMount = 1,
    this.frontShockBottomMount = 0,
    this.rearShockCap = 'bladder',
    this.rearShockCapMaterial = 'medium',
    this.rearShockSpacer = 0,
    this.rearShockOil = '30wt',
    this.rearShockPistons = '1.3mm x 6',
    this.rearShockSpring = 'Pink',
    this.rearShockTopMount = 1,
    this.rearShockBottomMount = 0,
    this.frontCamberLinkPosition = 2,
    this.frontAckerman = 2,
    this.frontCamber = -2.0,
    this.frontRideHeight = 30,
    this.frontShockLength = 80,
    this.frontToeAngle = 0,
    this.frontReboundStop = 2,
    this.frontSwayBarUse = false,
    this.frontSwayBarSize,
    this.frontUpperLinkPosition = 1,
    this.frontUpperLinkPosition2 = 1,
    this.frontLowerLinkPosition = 1,
    this.frontKickup = 1,
    this.rearCamberLinkPosition = 2,
    this.rearCamberAngle = -2.0,
    this.rearRideHeight = 30,
    this.rearShockLength = 80,
    this.rearToe = 0,
    this.rearDroop = 2,
    this.rearSwayBarUse = false,
    this.rearSwayBarSize,
    this.rearUpperLinkLength = 'mittel',
    this.rearUpperLinkPosition = 1,
    this.rearLowerLinkPosition = 1,
    this.rearAntiSquat = 1,
    this.body = '',
    this.wing = '',
    this.wingPositionFront = 'H3',
    this.wingPositionRear = 'H2',
    this.wingAngle = 0,
    this.wheelbaseFront = 175,
    this.wheelbaseRear = 175,
    this.wheelbaseAdjustment = 'mittel',
    this.balancePositionA = 0,
    this.balancePositionB = 0,
    this.balancePositionC = 0,
    this.frontUpperArm,
    this.frontLowerArm,
    this.rearLowerArm,
    this.frontCarbonCover,
    this.rearCarbonCover,
    this.notes = '',
  }) : date = date ?? DateTime.now();

  // Convert to Map for JSON export
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'vehicle': vehicle,
      'track': track,
      'date': date.toIso8601String(),
      'trackSize': trackSize,
      'traction': traction,
      'surface': surface,
      'temperature': temperature,
      'humidity': humidity,
      'escType': escType,
      'motorType': motorType,
      'batteryType': batteryType,
      'motorGear': motorGear,
      'spurGear': spurGear,
      'diffFront': diffFront,
      'diffCenter': diffCenter,
      'diffRear': diffRear,
      'frontTireType': frontTireType,
      'frontTireFoam': frontTireFoam,
      'rearTireType': rearTireType,
      'rearTireFoam': rearTireFoam,
      'frontShockCap': frontShockCap,
      'frontShockCapMaterial': frontShockCapMaterial,
      'frontShockSpacer': frontShockSpacer,
      'frontShockOil': frontShockOil,
      'frontShockPistons': frontShockPistons,
      'frontShockSpring': frontShockSpring,
      'frontShockTopMount': frontShockTopMount,
      'frontShockBottomMount': frontShockBottomMount,
      'rearShockCap': rearShockCap,
      'rearShockCapMaterial': rearShockCapMaterial,
      'rearShockSpacer': rearShockSpacer,
      'rearShockOil': rearShockOil,
      'rearShockPistons': rearShockPistons,
      'rearShockSpring': rearShockSpring,
      'rearShockTopMount': rearShockTopMount,
      'rearShockBottomMount': rearShockBottomMount,
      'frontCamberLinkPosition': frontCamberLinkPosition,
      'frontAckerman': frontAckerman,
      'frontCamber': frontCamber,
      'frontRideHeight': frontRideHeight,
      'frontShockLength': frontShockLength,
      'frontToeAngle': frontToeAngle,
      'frontReboundStop': frontReboundStop,
      'frontSwayBarUse': frontSwayBarUse,
      'frontSwayBarSize': frontSwayBarSize,
      'frontUpperLinkPosition': frontUpperLinkPosition,
      'frontUpperLinkPosition2': frontUpperLinkPosition2,
      'frontLowerLinkPosition': frontLowerLinkPosition,
      'frontKickup': frontKickup,
      'rearCamberLinkPosition': rearCamberLinkPosition,
      'rearCamberAngle': rearCamberAngle,
      'rearRideHeight': rearRideHeight,
      'rearShockLength': rearShockLength,
      'rearToe': rearToe,
      'rearDroop': rearDroop,
      'rearSwayBarUse': rearSwayBarUse,
      'rearSwayBarSize': rearSwayBarSize,
      'rearUpperLinkLength': rearUpperLinkLength,
      'rearUpperLinkPosition': rearUpperLinkPosition,
      'rearLowerLinkPosition': rearLowerLinkPosition,
      'rearAntiSquat': rearAntiSquat,
      'body': body,
      'wing': wing,
      'wingPositionFront': wingPositionFront,
      'wingPositionRear': wingPositionRear,
      'wingAngle': wingAngle,
      'wheelbaseFront': wheelbaseFront,
      'wheelbaseRear': wheelbaseRear,
      'wheelbaseAdjustment': wheelbaseAdjustment,
      'balancePositionA': balancePositionA,
      'balancePositionB': balancePositionB,
      'balancePositionC': balancePositionC,
      'frontUpperArm': frontUpperArm,
      'frontLowerArm': frontLowerArm,
      'rearLowerArm': rearLowerArm,
      'frontCarbonCover': frontCarbonCover,
      'rearCarbonCover': rearCarbonCover,
      'notes': notes,
    };
  }

  // Create from Map (for JSON import)
  void fromMap(Map<String, dynamic> map) {
    name = map['name'] ?? '';
    vehicle = map['vehicle'] ?? '';
    track = map['track'] ?? '';
    date = DateTime.tryParse(map['date'] ?? '') ?? DateTime.now();
    trackSize = map['trackSize'] ?? 'medium';
    traction = map['traction'] ?? 'medium';
    surface = map['surface'] ?? 'medium';
    temperature = map['temperature']?.toDouble();
    humidity = map['humidity']?.toDouble();
    escType = map['escType'] ?? '';
    motorType = map['motorType'] ?? '';
    batteryType = map['batteryType'] ?? 'standard';
    motorGear = map['motorGear'];
    spurGear = map['spurGear'];
    diffFront = map['diffFront'] ?? '5000';
    diffCenter = map['diffCenter'] ?? '5000';
    diffRear = map['diffRear'] ?? '5000';
    frontTireType = map['frontTireType'] ?? '';
    frontTireFoam = map['frontTireFoam'] ?? '';
    rearTireType = map['rearTireType'] ?? '';
    rearTireFoam = map['rearTireFoam'] ?? '';
    frontShockCap = map['frontShockCap'] ?? 'bladder';
    frontShockCapMaterial = map['frontShockCapMaterial'] ?? 'medium';
    frontShockSpacer = (map['frontShockSpacer'] ?? 0).toDouble();
    frontShockOil = map['frontShockOil'] ?? '30wt';
    frontShockPistons = map['frontShockPistons'] ?? '1.3mm x 6';
    frontShockSpring = map['frontShockSpring'] ?? 'Pink';
    frontShockTopMount = map['frontShockTopMount'] ?? 1;
    frontShockBottomMount = map['frontShockBottomMount'] ?? 0;
    rearShockCap = map['rearShockCap'] ?? 'bladder';
    rearShockCapMaterial = map['rearShockCapMaterial'] ?? 'medium';
    rearShockSpacer = (map['rearShockSpacer'] ?? 0).toDouble();
    rearShockOil = map['rearShockOil'] ?? '30wt';
    rearShockPistons = map['rearShockPistons'] ?? '1.3mm x 6';
    rearShockSpring = map['rearShockSpring'] ?? 'Pink';
    rearShockTopMount = map['rearShockTopMount'] ?? 1;
    rearShockBottomMount = map['rearShockBottomMount'] ?? 0;
    frontCamberLinkPosition = map['frontCamberLinkPosition'] ?? 2;
    frontAckerman = map['frontAckerman'] ?? 2;
    frontCamber = (map['frontCamber'] ?? -2.0).toDouble();
    frontRideHeight = (map['frontRideHeight'] ?? 30).toDouble();
    frontShockLength = (map['frontShockLength'] ?? 80).toDouble();
    frontToeAngle = (map['frontToeAngle'] ?? 0).toDouble();
    frontReboundStop = (map['frontReboundStop'] ?? 2).toDouble();
    frontSwayBarUse = map['frontSwayBarUse'] ?? false;
    frontSwayBarSize = map['frontSwayBarSize']?.toDouble();
    frontUpperLinkPosition = map['frontUpperLinkPosition'] ?? 1;
    frontUpperLinkPosition2 = map['frontUpperLinkPosition2'] ?? 1;
    frontLowerLinkPosition = map['frontLowerLinkPosition'] ?? 1;
    frontKickup = map['frontKickup'] ?? 1;
    rearCamberLinkPosition = map['rearCamberLinkPosition'] ?? 2;
    rearCamberAngle = (map['rearCamberAngle'] ?? -2.0).toDouble();
    rearRideHeight = (map['rearRideHeight'] ?? 30).toDouble();
    rearShockLength = (map['rearShockLength'] ?? 80).toDouble();
    rearToe = (map['rearToe'] ?? 0).toDouble();
    rearDroop = (map['rearDroop'] ?? 2).toDouble();
    rearSwayBarUse = map['rearSwayBarUse'] ?? false;
    rearSwayBarSize = map['rearSwayBarSize']?.toDouble();
    rearUpperLinkLength = map['rearUpperLinkLength'] ?? 'mittel';
    rearUpperLinkPosition = map['rearUpperLinkPosition'] ?? 1;
    rearLowerLinkPosition = map['rearLowerLinkPosition'] ?? 1;
    rearAntiSquat = map['rearAntiSquat'] ?? 1;
    body = map['body'] ?? '';
    wing = map['wing'] ?? '';
    wingPositionFront = map['wingPositionFront'] ?? 'H3';
    wingPositionRear = map['wingPositionRear'] ?? 'H2';
    wingAngle = (map['wingAngle'] ?? 0).toDouble();
    wheelbaseFront = (map['wheelbaseFront'] ?? 175).toDouble();
    wheelbaseRear = (map['wheelbaseRear'] ?? 175).toDouble();
    wheelbaseAdjustment = map['wheelbaseAdjustment'] ?? '';
    balancePositionA = map['balancePositionA'] ?? 0;
    balancePositionB = map['balancePositionB'] ?? 0;
    balancePositionC = map['balancePositionC'] ?? 0;
    frontUpperArm = map['frontUpperArm'];
    frontLowerArm = map['frontLowerArm'];
    rearLowerArm = map['rearLowerArm'];
    frontCarbonCover = map['frontCarbonCover']?.toDouble();
    rearCarbonCover = map['rearCarbonCover']?.toDouble();
    notes = map['notes'] ?? '';
  }
}

class SetupSheetScreen extends StatefulWidget {
  const SetupSheetScreen({super.key});

  @override
  State<SetupSheetScreen> createState() => _SetupSheetScreenState();
}

class _SetupSheetScreenState extends State<SetupSheetScreen>
    with SingleTickerProviderStateMixin {
  late SetupData _setupData;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  String _activeSection = 'header';

  @override
  void initState() {
    super.initState();
    _setupData = SetupData();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOut,
      ),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _closeKeyboard() {
    FocusScope.of(context).unfocus();
    HapticFeedback.lightImpact();
  }

  Future<void> _showSaveDialog(BuildContext context) async {
    final l = AppLocalizations.of(context)!;
    final controller = TextEditingController(text: _setupData.name.isNotEmpty ? _setupData.name : 'setup');

    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: Text(l.saveSetup, style: const TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            labelText: l.setupName,
            labelStyle: TextStyle(color: Colors.grey[400]),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.grey[700]!),
            ),
            focusedBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: Color(0xFFE53935)),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              foregroundColor: Colors.white70,
              side: const BorderSide(color: Colors.white54),
            ),
            child: Text(l.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE53935),
              foregroundColor: Colors.white,
            ),
            child: Text(l.save),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty && mounted) {
      await _saveSetup(result);
    }
  }

  Future<void> _saveSetup(String fileName) async {
    try {
      final sanitizedFileName = fileName.replaceAll(RegExp(r'[^\w\s-]'), '').trim();
      final success = await SetupStorage.saveSetup(_setupData.toMap(), sanitizedFileName);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? 'Setup "$sanitizedFileName" gespeichert' : 'Fehler beim Speichern'),
            backgroundColor: success ? Colors.green[700] : Colors.red[700],
          ),
        );
      }
    } catch (e, stackTrace) {
      debugPrint('Save error: $e\n$stackTrace');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fehler beim Speichern: $e (${e.runtimeType})'),
            backgroundColor: Colors.red[700],
            duration: const Duration(seconds: 10),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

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
              l.setupSheet,
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: () => _showSaveDialog(context),
            tooltip: l.saveSetup,
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              _closeKeyboard();
              setState(() {
                _setupData = SetupData();
                _activeSection = 'header';
              });
            },
            tooltip: l.newSetup,
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeaderSection(l),
                    const SizedBox(height: 16),
                    _buildSection(
                      title: l.trackConditions,
                      icon: Icons.terrain,
                      sectionKey: 'trackConditions',
                      child: _buildTrackConditions(l),
                    ),
                    const SizedBox(height: 16),
                    _buildSection(
                      title: l.drivetrain,
                      icon: Icons.settings,
                      sectionKey: 'drivetrain',
                      child: _buildDrivetrain(l),
                    ),
                    const SizedBox(height: 16),
                    _buildSection(
                      title: l.diffOil,
                      icon: Icons.rotate_right,
                      sectionKey: 'diffOil',
                      child: _buildDiffOil(l),
                    ),
                    const SizedBox(height: 16),
                    _buildSection(
                      title: l.tires,
                      icon: Icons.circle_outlined,
                      sectionKey: 'tires',
                      child: _buildTires(l),
                    ),
                    const SizedBox(height: 16),
                    _buildSection(
                      title: l.frontShocks,
                      icon: Icons.arrow_downward,
                      sectionKey: 'frontShocks',
                      child: _buildFrontShocks(l),
                    ),
                    const SizedBox(height: 16),
                    _buildSection(
                      title: l.rearShocks,
                      icon: Icons.arrow_upward,
                      sectionKey: 'rearShocks',
                      child: _buildRearShocks(l),
                    ),
                    const SizedBox(height: 16),
                    _buildSection(
                      title: l.ackerman,
                      icon: Icons.swap_horiz,
                      sectionKey: 'ackerman',
                      child: _buildAckerman(l),
                    ),
                    const SizedBox(height: 16),
                    _buildSection(
                      title: l.frontSuspension,
                      icon: Icons.architecture,
                      sectionKey: 'frontSuspension',
                      child: _buildFrontSuspension(l),
                    ),
                    const SizedBox(height: 16),
                    _buildSection(
                      title: l.rearSuspension,
                      icon: Icons.architecture,
                      sectionKey: 'rearSuspension',
                      child: _buildRearSuspension(l),
                    ),
                    const SizedBox(height: 16),
                    _buildSection(
                      title: l.bodyAndWing,
                      icon: Icons.directions_car,
                      sectionKey: 'bodyAndWing',
                      child: _buildBodyAndWing(l),
                    ),
                    const SizedBox(height: 16),
                    _buildSection(
                      title: l.wheelbase,
                      icon: Icons.straighten,
                      sectionKey: 'wheelbase',
                      child: _buildWheelbase(l),
                    ),
                    const SizedBox(height: 16),
                    _buildSection(
                      title: l.balance,
                      icon: Icons.balance,
                      sectionKey: 'balance',
                      child: _buildBalance(l),
                    ),
                    const SizedBox(height: 16),
                    _buildSection(
                      title: l.optionParts,
                      icon: Icons.tune,
                      sectionKey: 'optionParts',
                      child: _buildOptionParts(l),
                    ),
                    const SizedBox(height: 16),
                    _buildSection(
                      title: l.notes,
                      icon: Icons.note,
                      sectionKey: 'notes',
                      child: _buildNotes(l),
                    ),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
            _buildSaveButton(l),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderSection(AppLocalizations l) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE53935).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          _buildTextField(
            label: 'Setup Name',
            value: _setupData.name,
            onChanged: (v) => setState(() => _setupData.name = v),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  label: l.vehicle,
                  value: _setupData.vehicle,
                  onChanged: (v) => setState(() => _setupData.vehicle = v),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildTextField(
                  label: l.track,
                  value: _setupData.track,
                  onChanged: (v) => setState(() => _setupData.track = v),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildDatePicker(l),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required String sectionKey,
    required Widget child,
  }) {
    final isExpanded = _activeSection == sectionKey;

    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isExpanded
              ? const Color(0xFFE53935).withOpacity(0.5)
              : Colors.grey[800]!,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () {
              setState(() {
                _activeSection = isExpanded ? '' : sectionKey;
              });
              HapticFeedback.selectionClick();
            },
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    icon,
                    color: const Color(0xFFE53935),
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: Colors.grey[400],
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: child,
            ),
            crossFadeState: isExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 300),
          ),
        ],
      ),
    );
  }

  Widget _buildTrackConditions(AppLocalizations l) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildSegmentSelector(
                label: l.size,
                options: [l.sizeOpen, l.sizeMedium, l.sizeTight],
                selectedIndex: ['open', 'medium', 'tight']
                    .indexOf(_setupData.trackSize),
                onChanged: (i) => setState(() {
                  _setupData.trackSize = ['open', 'medium', 'tight'][i];
                }),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSegmentSelector(
                label: l.traction,
                options: [l.tractionHigh, l.tractionMedium, l.tractionLow],
                selectedIndex: ['high', 'medium', 'low']
                    .indexOf(_setupData.traction),
                onChanged: (i) => setState(() {
                  _setupData.traction = ['high', 'medium', 'low'][i];
                }),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildSegmentSelector(
                label: l.surface,
                options: [l.surfaceSmooth, l.surfaceMedium, l.surfaceBumpy],
                selectedIndex: ['smooth', 'medium', 'bumpy']
                    .indexOf(_setupData.surface),
                onChanged: (i) => setState(() {
                  _setupData.surface = ['smooth', 'medium', 'bumpy'][i];
                }),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${l.temperature} (°C)',
                    style: const TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  _buildNumberInput(
                    label: '',
                    value: _setupData.temperature,
                    onChanged: (v) => setState(() => _setupData.temperature = v),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildNumberInput(
          label: '${l.humidity} (%)',
          value: _setupData.humidity,
          onChanged: (v) => setState(() => _setupData.humidity = v),
        ),
      ],
    );
  }

  Widget _buildDrivetrain(AppLocalizations l) {
    final bool isNitro = _setupData.batteryType == 'nitro';
    return Column(
      children: [
        _buildSegmentSelector(
          label: '',
          options: [l.nitro, l.electric],
          selectedIndex: _setupData.batteryType == 'nitro' ? 0 : 1,
          onChanged: (i) => setState(() {
            _setupData.batteryType = i == 0 ? 'nitro' : 'electric';
          }),
        ),
        const SizedBox(height: 12),
        _buildTextField(
          label: l.motor,
          value: _setupData.motorType,
          onChanged: (v) => setState(() => _setupData.motorType = v),
        ),
        const SizedBox(height: 12),
        _buildTextField(
          label: isNitro ? l.reso : l.esc,
          value: _setupData.escType,
          onChanged: (v) => setState(() => _setupData.escType = v),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildNumberInput(
                label: l.motorGear,
                value: _setupData.motorGear?.toDouble(),
                onChanged: (v) =>
                    setState(() => _setupData.motorGear = v?.toInt()),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildNumberInput(
                label: l.spurGear,
                value: _setupData.spurGear?.toDouble(),
                onChanged: (v) =>
                    setState(() => _setupData.spurGear = v?.toInt()),
              ),
            ),
          ],
        ),
        if (_setupData.motorGear != null && _setupData.spurGear != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFE53935).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Ratio: ',
                    style: TextStyle(color: Colors.white70),
                  ),
                  Text(
                    '${(_setupData.spurGear! / _setupData.motorGear!).toStringAsFixed(1)}:1',
                    style: const TextStyle(
                      color: Color(0xFFE53935),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildDiffOil(AppLocalizations l) {
    return Row(
      children: [
        Expanded(
          child: _buildTextField(
            label: l.front,
            value: _setupData.diffFront,
            onChanged: (v) => setState(() => _setupData.diffFront = v),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildTextField(
            label: l.center,
            value: _setupData.diffCenter,
            onChanged: (v) => setState(() => _setupData.diffCenter = v),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildTextField(
            label: l.rear,
            value: _setupData.diffRear,
            onChanged: (v) => setState(() => _setupData.diffRear = v),
          ),
        ),
      ],
    );
  }

  Widget _buildTires(AppLocalizations l) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildTextField(
                label: '${l.front} ${l.type}',
                value: _setupData.frontTireType,
                onChanged: (v) => setState(() => _setupData.frontTireType = v),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildTextField(
                label: '${l.front} ${l.foam}',
                value: _setupData.frontTireFoam,
                onChanged: (v) =>
                    setState(() => _setupData.frontTireFoam = v),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildTextField(
                label: '${l.rear} ${l.type}',
                value: _setupData.rearTireType,
                onChanged: (v) => setState(() => _setupData.rearTireType = v),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildTextField(
                label: '${l.rear} ${l.foam}',
                value: _setupData.rearTireFoam,
                onChanged: (v) => setState(() => _setupData.rearTireFoam = v),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 80,
          child: CustomPaint(
            painter: TireDiagramPainter(frontLabel: l.front, rearLabel: l.rear),
            size: const Size(double.infinity, 80),
          ),
        ),
      ],
    );
  }

  Widget _buildFrontShocks(AppLocalizations l) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildSegmentSelector(
                label: l.cap,
                options: const ['Bladder', 'Emulsion'],
                selectedIndex:
                    _setupData.frontShockCap == 'bladder' ? 0 : 1,
                onChanged: (i) => setState(() {
                  _setupData.frontShockCap = i == 0 ? 'bladder' : 'emulsion';
                }),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSegmentSelector(
                label: l.material,
                options: [l.soft, l.medium, l.option],
                selectedIndex: ['soft', 'medium', 'option']
                    .indexOf(_setupData.frontShockCapMaterial),
                onChanged: (i) => setState(() {
                  _setupData.frontShockCapMaterial =
                      ['soft', 'medium', 'option'][i];
                }),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildTextField(
                label: l.oil,
                value: _setupData.frontShockOil,
                onChanged: (v) => setState(() => _setupData.frontShockOil = v),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildTextField(
                label: l.pistons,
                value: _setupData.frontShockPistons,
                onChanged: (v) =>
                    setState(() => _setupData.frontShockPistons = v),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildTextField(
                label: l.spring,
                value: _setupData.frontShockSpring,
                onChanged: (v) =>
                    setState(() => _setupData.frontShockSpring = v),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildNumberInput(
                label: '${l.spacer} (mm)',
                value: _setupData.frontShockSpacer,
                onChanged: (v) =>
                    setState(() => _setupData.frontShockSpacer = v ?? 0),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Top Mount - 4 positions (outer to inner)
        Row(
          children: [
            Expanded(
              child: _buildSegmentSelector(
                label: l.topMount,
                options: const ['1', '2', '3', '4'],
                selectedIndex: _setupData.frontShockTopMount,
                onChanged: (i) => setState(() {
                  _setupData.frontShockTopMount = i;
                }),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSegmentSelector(
                label: l.bottomMount,
                options: const ['1', '2'],
                selectedIndex: _setupData.frontShockBottomMount,
                onChanged: (i) => setState(() {
                  _setupData.frontShockBottomMount = i;
                }),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 100,
          child: CustomPaint(
            painter: ShockDiagramPainter(
              springColor: _getSpringColor(_setupData.frontShockSpring),
              topMountIndex: _setupData.frontShockTopMount,
              bottomMountIndex: _setupData.frontShockBottomMount,
            ),
            size: const Size(double.infinity, 100),
          ),
        ),
      ],
    );
  }

  Widget _buildRearShocks(AppLocalizations l) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildSegmentSelector(
                label: l.cap,
                options: const ['Bladder', 'Emulsion'],
                selectedIndex: _setupData.rearShockCap == 'bladder' ? 0 : 1,
                onChanged: (i) => setState(() {
                  _setupData.rearShockCap = i == 0 ? 'bladder' : 'emulsion';
                }),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSegmentSelector(
                label: l.material,
                options: [l.soft, l.medium, l.option],
                selectedIndex: ['soft', 'medium', 'option']
                    .indexOf(_setupData.rearShockCapMaterial),
                onChanged: (i) => setState(() {
                  _setupData.rearShockCapMaterial =
                      ['soft', 'medium', 'option'][i];
                }),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildTextField(
                label: l.oil,
                value: _setupData.rearShockOil,
                onChanged: (v) => setState(() => _setupData.rearShockOil = v),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildTextField(
                label: l.pistons,
                value: _setupData.rearShockPistons,
                onChanged: (v) =>
                    setState(() => _setupData.rearShockPistons = v),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildTextField(
                label: l.spring,
                value: _setupData.rearShockSpring,
                onChanged: (v) =>
                    setState(() => _setupData.rearShockSpring = v),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildNumberInput(
                label: '${l.spacer} (mm)',
                value: _setupData.rearShockSpacer,
                onChanged: (v) =>
                    setState(() => _setupData.rearShockSpacer = v ?? 0),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Top Mount - 4 positions (outer to inner)
        Row(
          children: [
            Expanded(
              child: _buildSegmentSelector(
                label: l.topMount,
                options: const ['1', '2', '3', '4'],
                selectedIndex: _setupData.rearShockTopMount,
                onChanged: (i) => setState(() {
                  _setupData.rearShockTopMount = i;
                }),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSegmentSelector(
                label: l.bottomMount,
                options: const ['1', '2'],
                selectedIndex: _setupData.rearShockBottomMount,
                onChanged: (i) => setState(() {
                  _setupData.rearShockBottomMount = i;
                }),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 100,
          child: CustomPaint(
            painter: ShockDiagramPainter(
              springColor: _getSpringColor(_setupData.rearShockSpring),
              topMountIndex: _setupData.rearShockTopMount,
              bottomMountIndex: _setupData.rearShockBottomMount,
            ),
            size: const Size(double.infinity, 100),
          ),
        ),
      ],
    );
  }

  Widget _buildFrontSuspension(AppLocalizations l) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildNumberInput(
                label: '${l.camber} (°)',
                value: _setupData.frontCamber,
                onChanged: (v) =>
                    setState(() => _setupData.frontCamber = v ?? -2.0),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildNumberInput(
                label: '${l.camberLink} (mm)',
                value: _setupData.frontCamberLinkPosition.toDouble(),
                onChanged: (v) => setState(() =>
                    _setupData.frontCamberLinkPosition = v?.toInt() ?? 2),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildNumberInput(
                label: '${l.rideHeight} (mm)',
                value: _setupData.frontRideHeight,
                onChanged: (v) =>
                    setState(() => _setupData.frontRideHeight = v ?? 30),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildNumberInput(
                label: '${l.shockLength} (mm)',
                value: _setupData.frontShockLength,
                onChanged: (v) =>
                    setState(() => _setupData.frontShockLength = v ?? 80),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildNumberInput(
                label: '${l.toe} (°)',
                value: _setupData.frontToeAngle,
                onChanged: (v) =>
                    setState(() => _setupData.frontToeAngle = v ?? 0),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildNumberInput(
                label: '${l.droop} (mm)',
                value: _setupData.frontReboundStop,
                onChanged: (v) =>
                    setState(() => _setupData.frontReboundStop = v ?? 2),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildSwitch(
                label: l.swayBar,
                value: _setupData.frontSwayBarUse,
                onChanged: (v) =>
                    setState(() => _setupData.frontSwayBarUse = v),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Opacity(
                opacity: _setupData.frontSwayBarUse ? 1.0 : 0.3,
                child: IgnorePointer(
                  ignoring: !_setupData.frontSwayBarUse,
                  child: _buildNumberInput(
                    label: l.sizeMm,
                    value: _setupData.frontSwayBarSize,
                    onChanged: (v) =>
                        setState(() => _setupData.frontSwayBarSize = v),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Upper Positions
        Row(
          children: [
            Expanded(
              child: _buildSegmentSelector(
                label: l.upperLinkPosition,
                options: [l.top, l.center, l.bottom],
                selectedIndex: _setupData.frontUpperLinkPosition,
                onChanged: (i) =>
                    setState(() => _setupData.frontUpperLinkPosition = i),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSegmentSelector(
                label: l.upperLinkPosition,
                options: [l.front, l.center, l.rear],
                selectedIndex: _setupData.frontUpperLinkPosition2,
                onChanged: (i) =>
                    setState(() => _setupData.frontUpperLinkPosition2 = i),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Lower Link
        Row(
          children: [
            Expanded(
              child: _buildSegmentSelector(
                label: l.lowerLink,
                options: [l.top, l.center, l.bottom],
                selectedIndex: _setupData.frontLowerLinkPosition,
                onChanged: (i) =>
                    setState(() => _setupData.frontLowerLinkPosition = i),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Kickup
        Row(
          children: [
            Expanded(
              child: _buildSegmentSelector(
                label: l.kickup,
                options: [l.tractionHigh, l.tractionMedium, l.tractionLow],
                selectedIndex: _setupData.frontKickup,
                onChanged: (i) =>
                    setState(() => _setupData.frontKickup = i),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Querlänkerhöhe
      ],
    );
  }

  Widget _buildAckerman(AppLocalizations l) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildSegmentSelector(
                label: 'Ackerman',
                options: const ['1', '2', '3', '4'],
                selectedIndex: _setupData.frontAckerman - 1,
                onChanged: (i) => setState(() {
                  _setupData.frontAckerman = i + 1;
                }),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRearSuspension(AppLocalizations l) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildNumberInput(
                label: '${l.camber} (°)',
                value: _setupData.rearCamberAngle,
                onChanged: (v) =>
                    setState(() => _setupData.rearCamberAngle = v ?? -2.0),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildNumberInput(
                label: '${l.camberLink} (mm)',
                value: _setupData.rearCamberLinkPosition.toDouble(),
                onChanged: (v) => setState(() =>
                    _setupData.rearCamberLinkPosition = v?.toInt() ?? 2),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildNumberInput(
                label: '${l.rideHeight} (mm)',
                value: _setupData.rearRideHeight,
                onChanged: (v) =>
                    setState(() => _setupData.rearRideHeight = v ?? 30),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildNumberInput(
                label: '${l.shockLength} (mm)',
                value: _setupData.rearShockLength,
                onChanged: (v) =>
                    setState(() => _setupData.rearShockLength = v ?? 80),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildNumberInput(
                label: '${l.toe} (°)',
                value: _setupData.rearToe,
                onChanged: (v) =>
                    setState(() => _setupData.rearToe = v ?? 0),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildNumberInput(
                label: '${l.droop} (mm)',
                value: _setupData.rearDroop,
                onChanged: (v) =>
                    setState(() => _setupData.rearDroop = v ?? 2),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildSwitch(
                label: l.swayBar,
                value: _setupData.rearSwayBarUse,
                onChanged: (v) =>
                    setState(() => _setupData.rearSwayBarUse = v),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Opacity(
                opacity: _setupData.rearSwayBarUse ? 1.0 : 0.3,
                child: IgnorePointer(
                  ignoring: !_setupData.rearSwayBarUse,
                  child: _buildNumberInput(
                    label: l.sizeMm,
                    value: _setupData.rearSwayBarSize,
                    onChanged: (v) =>
                        setState(() => _setupData.rearSwayBarSize = v),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Upper Link
        Row(
          children: [
            Expanded(
              child: _buildSegmentSelector(
                label: l.upperLink,
                options: [l.long, l.medium, l.short],
                selectedIndex: ['long', 'medium', 'short']
                    .indexOf(_setupData.rearUpperLinkLength),
                onChanged: (i) => setState(() {
                  _setupData.rearUpperLinkLength =
                      ['long', 'medium', 'short'][i];
                }),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSegmentSelector(
                label: l.upperLinkPosition,
                options: [l.top, l.center, l.bottom],
                selectedIndex: _setupData.rearUpperLinkPosition,
                onChanged: (i) =>
                    setState(() => _setupData.rearUpperLinkPosition = i),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Lower Link
        Row(
          children: [
            Expanded(
              child: _buildSegmentSelector(
                label: l.lowerLink,
                options: [l.top, l.center, l.bottom],
                selectedIndex: _setupData.rearLowerLinkPosition,
                onChanged: (i) =>
                    setState(() => _setupData.rearLowerLinkPosition = i),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Anti Squat
        Row(
          children: [
            Expanded(
              child: _buildSegmentSelector(
                label: l.antiSquat,
                options: [l.tractionHigh, l.tractionMedium, l.tractionLow],
                selectedIndex: _setupData.rearAntiSquat,
                onChanged: (i) =>
                    setState(() => _setupData.rearAntiSquat = i),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBodyAndWing(AppLocalizations l) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildTextField(
                label: 'Body',
                value: _setupData.body,
                onChanged: (v) => setState(() => _setupData.body = v),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildTextField(
                label: 'Wing',
                value: _setupData.wing,
                onChanged: (v) => setState(() => _setupData.wing = v),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildSegmentSelector(
                label: 'Wing Front',
                options: const ['H1', 'H2', 'H3', 'H4', 'H5'],
                selectedIndex: ['H1', 'H2', 'H3', 'H4', 'H5']
                    .indexOf(_setupData.wingPositionFront),
                onChanged: (i) => setState(() {
                  _setupData.wingPositionFront =
                      ['H1', 'H2', 'H3', 'H4', 'H5'][i];
                }),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSegmentSelector(
                label: 'Wing Rear',
                options: const ['H1', 'H2', 'H3', 'H4', 'H5'],
                selectedIndex: ['H1', 'H2', 'H3', 'H4', 'H5']
                    .indexOf(_setupData.wingPositionRear),
                onChanged: (i) => setState(() {
                  _setupData.wingPositionRear =
                      ['H1', 'H2', 'H3', 'H4', 'H5'][i];
                }),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildNumberInput(
          label: 'Wing Angle (°)',
          value: _setupData.wingAngle,
          onChanged: (v) => setState(() => _setupData.wingAngle = v ?? 0),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 80,
          child: CustomPaint(
            painter: WingDiagramPainter(
              angle: _setupData.wingAngle,
            ),
            size: const Size(double.infinity, 80),
          ),
        ),
      ],
    );
  }

  Widget _buildWheelbase(AppLocalizations l) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildNumberInput(
                label: '${l.front} (mm)',
                value: _setupData.wheelbaseFront,
                onChanged: (v) =>
                    setState(() => _setupData.wheelbaseFront = v ?? 175),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildNumberInput(
                label: '${l.rear} (mm)',
                value: _setupData.wheelbaseRear,
                onChanged: (v) =>
                    setState(() => _setupData.wheelbaseRear = v ?? 175),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildSegmentSelector(
          label: l.wheelbase,
          options: [l.long, l.medium, l.short],
          selectedIndex: ['long', 'medium', 'short']
              .indexOf(_setupData.wheelbaseAdjustment),
          onChanged: (i) => setState(() {
            _setupData.wheelbaseAdjustment = ['long', 'medium', 'short'][i];
          }),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildBalance(AppLocalizations l) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildNumberInput(
                label: l.weightFront,
                value: _setupData.balancePositionA.toDouble(),
                onChanged: (v) => setState(
                    () => _setupData.balancePositionA = v?.toInt() ?? 0),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildNumberInput(
                label: l.weightRear,
                value: _setupData.balancePositionB.toDouble(),
                onChanged: (v) => setState(
                    () => _setupData.balancePositionB = v?.toInt() ?? 0),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildOptionParts(AppLocalizations l) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildSegmentSelector(
                label: l.frontUpperArm,
                options: [l.hard, l.soft],
                selectedIndex: _setupData.frontUpperArm == 'soft' ? 1 : 0,
                onChanged: (i) => setState(() {
                  _setupData.frontUpperArm = i == 0 ? 'hard' : 'soft';
                }),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSegmentSelector(
                label: l.frontLowerArm,
                options: [l.ultraHard, l.hard, l.medium, l.softShort],
                selectedIndex: ['ultra_hard', 'hard', 'medium', 'soft']
                    .indexOf(_setupData.frontLowerArm ?? 'medium'),
                onChanged: (i) => setState(() {
                  _setupData.frontLowerArm = [
                    'ultra_hard',
                    'hard',
                    'medium',
                    'soft'
                  ][i];
                }),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildSegmentSelector(
                label: l.rearLowerArm,
                options: [l.ultraHard, l.hard, l.medium, l.softShort],
                selectedIndex: ['ultra_hard', 'hard', 'medium', 'soft']
                    .indexOf(_setupData.rearLowerArm ?? 'medium'),
                onChanged: (i) => setState(() {
                  _setupData.rearLowerArm = [
                    'ultra_hard',
                    'hard',
                    'medium',
                    'soft'
                  ][i];
                }),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildNumberInput(
                label: 'Front Carbon (mm)',
                value: _setupData.frontCarbonCover,
                onChanged: (v) =>
                    setState(() => _setupData.frontCarbonCover = v),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildNumberInput(
                label: 'Rear Carbon (mm)',
                value: _setupData.rearCarbonCover,
                onChanged: (v) =>
                    setState(() => _setupData.rearCarbonCover = v),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildNotes(AppLocalizations l) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[850],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[700]!, width: 1),
      ),
      child: TextField(
        maxLines: 5,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: '${l.notes}...',
          hintStyle: TextStyle(color: Colors.grey[500]),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(16),
        ),
        onChanged: (v) => setState(() => _setupData.notes = v),
      ),
    );
  }

  Widget _buildSaveButton(AppLocalizations l) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        border: Border(
          top: BorderSide(color: Colors.grey[800]!, width: 1),
        ),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Action buttons row
            Row(
              children: [
                // Load button
                Expanded(
                  child: _buildActionButton(
                    icon: Icons.folder_open,
                    label: l.loadSetup,
                    onTap: _showLoadDialog,
                    isPrimary: false,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Save button
            GestureDetector(
              onTap: () {
                _closeKeyboard();
                _showSaveDialog(context);
              },
              child: Container(
                height: 56,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFE53935), Color(0xFFB71C1C)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(28),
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
                      const Icon(Icons.save, color: Colors.white),
                      const SizedBox(width: 10),
                      Text(
                        l.saveSetup,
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
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required bool isPrimary,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: isPrimary ? const Color(0xFFE53935) : Colors.grey[800],
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLoadDialog() async {
    final l10n = AppLocalizations.of(context)!;
    final setups = await SetupStorage.loadAllSetups();

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.loadSetup,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (setups.isEmpty)
              Padding(
                padding: const EdgeInsets.all(32),
                child: Center(
                  child: Text(
                    l10n.noSetups,
                    style: TextStyle(color: Colors.grey[400]),
                  ),
                ),
              )
            else
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: setups.length,
                  itemBuilder: (context, index) {
                    final setup = setups[index];
                    final name = setup['name'] ?? 'Unnamed';
                    final vehicle = setup['vehicle'] ?? '';
                    final track = setup['track'] ?? '';
                    final date = DateTime.tryParse(setup['date'] ?? '');

                    return ListTile(
                      leading: const Icon(Icons.settings, color: Color(0xFFE53935)),
                      title: Text(name, style: const TextStyle(color: Colors.white)),
                      subtitle: Text(
                        '$vehicle${vehicle.isNotEmpty && track.isNotEmpty ? ' - ' : ''}$track',
                        style: TextStyle(color: Colors.grey[400], fontSize: 12),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.white54, size: 20),
                            onPressed: () async {
                              await SetupStorage.deleteSetup(name);
                              Navigator.pop(context);
                              _showLoadDialog();
                            },
                          ),
                        ],
                      ),
                      onTap: () {
                        setState(() {
                          _setupData.fromMap(setup);
                        });
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(l10n.setupLoaded),
                            backgroundColor: const Color(0xFFE53935),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String value,
    required Function(String) onChanged,
  }) {
    return _TextFieldWidget(
      label: label,
      value: value,
      onChanged: onChanged,
    );
  }

  Widget _buildNumberInput({
    required String label,
    required double? value,
    required Function(double?) onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[850],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[700]!, width: 1),
      ),
      child: TextField(
        style: const TextStyle(color: Colors.white, fontSize: 14),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.grey[400], fontSize: 12),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        onChanged: (v) => onChanged(double.tryParse(v.replaceAll(',', '.'))),
      ),
    );
  }

  Widget _buildSegmentSelector({
    required String label,
    required List<String> options,
    required int selectedIndex,
    required Function(int) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.grey[400], fontSize: 12),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.grey[850],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[700]!, width: 1),
          ),
          child: Row(
            children: List.generate(options.length, (i) {
              final isSelected = i == selectedIndex;
              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    onChanged(i);
                    HapticFeedback.selectionClick();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFFE53935)
                          : Colors.transparent,
                      borderRadius: BorderRadius.horizontal(
                        left: i == 0 ? const Radius.circular(11) : Radius.zero,
                        right: i == options.length - 1
                            ? const Radius.circular(11)
                            : Radius.zero,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        options[i],
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.grey[400],
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildSwitch({
    required String label,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey[850],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[700]!, width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: Colors.grey[400], fontSize: 14),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFFE53935),
          ),
        ],
      ),
    );
  }

  Widget _buildDatePicker(AppLocalizations l) {
    return GestureDetector(
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: _setupData.date,
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          builder: (context, child) {
            return Theme(
              data: ThemeData.dark().copyWith(
                colorScheme: ColorScheme.dark(
                  primary: const Color(0xFFE53935),
                  surface: Colors.grey[900]!,
                ),
              ),
              child: child!,
            );
          },
        );
        if (date != null) {
          setState(() => _setupData.date = date);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.grey[850],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[700]!, width: 1),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today,
                color: Color(0xFFE53935), size: 20),
            const SizedBox(width: 12),
            Text(
              '${_setupData.date.day}.${_setupData.date.month}.${_setupData.date.year}',
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Color _getSpringColor(String springName) {
    final colors = {
      'Yellow': Colors.yellow,
      'Red': Colors.red,
      'Pink': Colors.pink,
      'Blue': Colors.blue,
      'Green': Colors.green,
      'White': Colors.white,
      'Black': Colors.black,
    };
    return colors[springName] ?? Colors.grey;
  }
}

// Custom Painters for Diagrams

class TireDiagramPainter extends CustomPainter {
  final String frontLabel;
  final String rearLabel;

  TireDiagramPainter({required this.frontLabel, required this.rearLabel});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFE53935).withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final fillPaint = Paint()
      ..color = const Color(0xFFE53935).withOpacity(0.1)
      ..style = PaintingStyle.fill;

    // Draw front tire
    final frontRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
          center: Offset(size.width * 0.25, size.height * 0.5),
          width: 40,
          height: 60),
      const Radius.circular(20),
    );
    canvas.drawRRect(frontRect, fillPaint);
    canvas.drawRRect(frontRect, paint);

    // Draw rear tire
    final rearRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
          center: Offset(size.width * 0.75, size.height * 0.5),
          width: 50,
          height: 70),
      const Radius.circular(25),
    );
    canvas.drawRRect(rearRect, fillPaint);
    canvas.drawRRect(rearRect, paint);

    // Labels
    final textPainter = TextPainter(
      text: TextSpan(
        text: frontLabel,
        style: const TextStyle(color: Colors.white54, fontSize: 10),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(size.width * 0.25 - 15, size.height - 15));

    textPainter.text = TextSpan(
      text: rearLabel,
      style: const TextStyle(color: Colors.white54, fontSize: 10),
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(size.width * 0.75 - 15, size.height - 15));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class ShockDiagramPainter extends CustomPainter {
  final Color springColor;
  final int topMountIndex; // 0-3
  final int bottomMountIndex; // 0-1

  ShockDiagramPainter({
    required this.springColor,
    required this.topMountIndex,
    required this.bottomMountIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Save canvas state
    canvas.save();

    // Translate to center and rotate -30 degrees (tilt to left)
    final centerX = size.width * 0.5;
    final centerY = size.height * 0.5;
    canvas.translate(centerX, centerY);
    canvas.rotate(-30 * 3.14159 / 180); // -30 degrees in radians (left tilt)
    canvas.translate(-centerX, -centerY);

    final paint = Paint()
      ..color = Colors.white54
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final springPaint = Paint()
      ..color = springColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    // Draw shock body
    canvas.drawLine(
      Offset(centerX, 10),
      Offset(centerX, size.height - 10),
      paint,
    );

    // Draw spring
    final springTop = 25.0;
    final springBottom = size.height - 25;
    final springHeight = springBottom - springTop;
    final coils = 6;
    final coilWidth = 20.0;

    final path = Path();
    path.moveTo(centerX - coilWidth / 2, springTop);

    for (var i = 0; i < coils; i++) {
      final y = springTop + (springHeight / coils) * i;
      final nextY = springTop + (springHeight / coils) * (i + 1);
      path.lineTo(centerX + coilWidth / 2, y + (nextY - y) * 0.3);
      path.lineTo(centerX - coilWidth / 2, y + (nextY - y) * 0.7);
    }
    path.lineTo(centerX, springBottom);

    canvas.drawPath(path, springPaint);

    // Draw caps
    final capPaint = Paint()
      ..color = const Color(0xFFE53935)
      ..style = PaintingStyle.fill;

    canvas.drawRect(
      Rect.fromCenter(center: Offset(centerX, 8), width: 20, height: 6),
      capPaint,
    );
    canvas.drawRect(
      Rect.fromCenter(
          center: Offset(centerX, size.height - 8), width: 16, height: 6),
      capPaint,
    );

    // Oil level indicator
    final oilPaint = Paint()
      ..color = const Color(0xFFE53935).withValues(alpha: 0.5)
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromLTWH(centerX - 4, 35, 8, size.height - 60),
      oilPaint,
    );

    // Draw top mount points (4 points)
    final topMountY = 8.0;
    final topMountSpacing = 8.0;
    final topMountStartX = centerX - (3 * topMountSpacing / 2);

    for (int i = 0; i < 4; i++) {
      final pointX = topMountStartX + (i * topMountSpacing);
      final isSelected = i == topMountIndex;
      final pointPaint = Paint()
        ..color = isSelected ? const Color(0xFF4CAF50) : Colors.white54
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(pointX, topMountY), isSelected ? 5 : 3, pointPaint);
    }

    // Draw bottom mount points (2 points)
    final bottomMountY = size.height - 8.0;
    final bottomMountSpacing = 10.0;
    final bottomMountStartX = centerX - (bottomMountSpacing / 2);

    for (int i = 0; i < 2; i++) {
      final pointX = bottomMountStartX + (i * bottomMountSpacing);
      final isSelected = i == bottomMountIndex;
      final pointPaint = Paint()
        ..color = isSelected ? const Color(0xFF4CAF50) : Colors.white54
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(pointX, bottomMountY), isSelected ? 5 : 3, pointPaint);
    }

    // Restore canvas state
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant ShockDiagramPainter oldDelegate) {
    return springColor != oldDelegate.springColor ||
        topMountIndex != oldDelegate.topMountIndex ||
        bottomMountIndex != oldDelegate.bottomMountIndex;
  }
}

class SuspensionDiagramPainter extends CustomPainter {
  final int camberLinkPosition;
  final bool isFront;
  final String frontLabel;
  final String rearLabel;

  SuspensionDiagramPainter({
    required this.camberLinkPosition,
    required this.isFront,
    required this.frontLabel,
    required this.rearLabel,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white54
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final fillPaint = Paint()
      ..color = const Color(0xFFE53935).withOpacity(0.3)
      ..style = PaintingStyle.fill;

    final highlightPaint = Paint()
      ..color = const Color(0xFFE53935)
      ..style = PaintingStyle.fill;

    final centerX = size.width * 0.4;
    final armY = size.height * 0.7;

    // Draw suspension arm
    canvas.drawLine(
      Offset(centerX - 40, armY),
      Offset(centerX + 40, armY),
      paint,
    );

    // Draw hub
    canvas.drawCircle(Offset(centerX + 40, armY), 15, fillPaint);
    canvas.drawCircle(Offset(centerX + 40, armY), 15, paint);

    // Draw camber link positions
    final positions = [0.2, 0.4, 0.6, 0.8];
    for (var i = 0; i < 4; i++) {
      final x = centerX - 40 + (80 * positions[i]);
      final isSelected = i + 1 == camberLinkPosition;
      canvas.drawCircle(
        Offset(x, armY - 30),
        8,
        isSelected ? highlightPaint : fillPaint,
      );
      canvas.drawCircle(
        Offset(x, armY - 30),
        8,
        paint,
      );
    }

    // Draw camber link connection
    canvas.drawLine(
      Offset(centerX + 40, armY),
      Offset(
          centerX - 40 + (80 * positions[camberLinkPosition - 1]), armY - 30),
      paint,
    );

    // Labels
    final textPainter = TextPainter(
      text: TextSpan(
        text: isFront ? frontLabel : rearLabel,
        style: const TextStyle(color: Colors.white54, fontSize: 10),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(centerX - 10, size.height - 12));
  }

  @override
  bool shouldRepaint(covariant SuspensionDiagramPainter oldDelegate) {
    return camberLinkPosition != oldDelegate.camberLinkPosition ||
        isFront != oldDelegate.isFront;
  }
}

class WingDiagramPainter extends CustomPainter {
  final double angle;

  WingDiagramPainter({required this.angle});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFE53935)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    final fillPaint = Paint()
      ..color = const Color(0xFFE53935).withOpacity(0.3)
      ..style = PaintingStyle.fill;

    final centerX = size.width * 0.5;
    final centerY = size.height * 0.6;

    // Draw wing
    canvas.save();
    canvas.translate(centerX, centerY);
    canvas.rotate(angle * 3.14159 / 180);

    final path = Path();
    path.moveTo(-40, 0);
    path.lineTo(-30, -30);
    path.lineTo(30, -30);
    path.lineTo(40, 0);
    path.lineTo(30, 10);
    path.lineTo(-30, 10);
    path.close();

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, paint);

    // End plates
    canvas.drawRect(Rect.fromLTWH(-45, -5, 5, 20), paint);
    canvas.drawRect(Rect.fromLTWH(40, -5, 5, 20), paint);

    canvas.restore();

    // Label
    final textPainter = TextPainter(
      text: TextSpan(
        text: '${angle.toStringAsFixed(0)}°',
        style: const TextStyle(color: Colors.white54, fontSize: 10),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(centerX - 8, size.height - 12));
  }

  @override
  bool shouldRepaint(covariant WingDiagramPainter oldDelegate) {
    return angle != oldDelegate.angle;
  }
}

class WheelbaseDiagramPainter extends CustomPainter {
  final double front;
  final double rear;
  final String adjustment;

  WheelbaseDiagramPainter({
    required this.front,
    required this.rear,
    required this.adjustment,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white54
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final highlightPaint = Paint()
      ..color = const Color(0xFFE53935)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;

    final centerX = size.width * 0.5;
    final y = size.height * 0.5;

    // Draw chassis
    canvas.drawLine(
      Offset(centerX - 80, y),
      Offset(centerX + 80, y),
      paint,
    );

    // Draw front wheel position
    canvas.drawCircle(Offset(centerX - 80, y), 10, paint);
    if (adjustment == 'F') {
      canvas.drawCircle(Offset(centerX - 80, y), 10, highlightPaint);
    }

    // Draw rear wheel position
    canvas.drawCircle(Offset(centerX + 80, y), 12, paint);
    if (adjustment == 'R') {
      canvas.drawCircle(Offset(centerX + 80, y), 12, highlightPaint);
    }

    // Labels
    final textPainter = TextPainter(
      text: TextSpan(
        text: 'F: ${front.toStringAsFixed(0)}mm',
        style: const TextStyle(color: Colors.white54, fontSize: 9),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(centerX - 80 - 20, y + 18));

    textPainter.text = TextSpan(
      text: 'R: ${rear.toStringAsFixed(0)}mm',
      style: const TextStyle(color: Colors.white54, fontSize: 9),
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(centerX + 80 - 15, y + 18));
  }

  @override
  bool shouldRepaint(covariant WheelbaseDiagramPainter oldDelegate) {
    return front != oldDelegate.front ||
        rear != oldDelegate.rear ||
        adjustment != oldDelegate.adjustment;
  }
}

class BalanceDiagramPainter extends CustomPainter {
  final int positionA;
  final int positionB;
  final int positionC;

  BalanceDiagramPainter({
    required this.positionA,
    required this.positionB,
    required this.positionC,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white54
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final weightPaint = Paint()
      ..color = const Color(0xFFE53935)
      ..style = PaintingStyle.fill;

    final centerX = size.width * 0.5;
    final y = size.height * 0.5;

    // Draw buggy top view (simplified)
    final path = Path();
    path.moveTo(centerX - 60, y);
    path.lineTo(centerX - 50, y - 20);
    path.lineTo(centerX + 50, y - 20);
    path.lineTo(centerX + 60, y);
    path.lineTo(centerX + 50, y + 15);
    path.lineTo(centerX - 50, y + 15);
    path.close();

    canvas.drawPath(path, paint);

    // Draw weight positions
    // Position A (front)
    for (var i = 0; i < positionA && i < 5; i++) {
      canvas.drawCircle(
        Offset(centerX - 30 + (i * 10), y - 10),
        4,
        weightPaint,
      );
    }

    // Position B (center)
    for (var i = 0; i < positionB && i < 5; i++) {
      canvas.drawCircle(
        Offset(centerX - 10 + (i * 8), y + 5),
        4,
        weightPaint,
      );
    }

    // Position C (rear)
    for (var i = 0; i < positionC && i < 5; i++) {
      canvas.drawCircle(
        Offset(centerX + 20 + (i * 10), y - 5),
        4,
        weightPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant BalanceDiagramPainter oldDelegate) {
    return positionA != oldDelegate.positionA ||
        positionB != oldDelegate.positionB ||
        positionC != oldDelegate.positionC;
  }
}

class AckermanDiagramPainter extends CustomPainter {
  final int ackermanPosition;

  AckermanDiagramPainter({
    required this.ackermanPosition,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height / 2;

    // Draw chassis reference line
    final chassisPaint = Paint()
      ..color = Colors.grey[600]!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(centerX - size.width * 0.4, centerY),
      Offset(centerX + size.width * 0.4, centerY),
      chassisPaint,
    );

    // Draw Ackerman pivot point (turntable)
    final pivotPaint = Paint()
      ..color = Colors.grey[700]!
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(centerX, centerY), 6, pivotPaint);

    // Wheel positions
    final wheelY = centerY - 25.0;
    final wheelWidth = 30.0;
    final wheelHeight = 12.0;
    final trackWidth = 50.0;

    // Ackerman angles based on position (inner wheel turn angle)
    // Position 1 = most negative (toe out), Position 4 = most positive (toe in)
    final ackermanAngles = [-20.0, -7.0, 7.0, 20.0];
    final angle = ackermanAngles[ackermanPosition - 1];

    // Draw left wheel
    final leftWheelX = centerX - trackWidth / 2;
    canvas.save();
    canvas.translate(leftWheelX, wheelY);
    canvas.rotate(angle * 3.14159 / 180);
    final wheelPaint = Paint()
      ..color = const Color(0xFFE53935)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: wheelHeight, height: wheelWidth),
        const Radius.circular(3),
      ),
      wheelPaint,
    );
    // Steering arm
    final armPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawLine(
      const Offset(0, 0),
      Offset(15, 0),
      armPaint,
    );
    canvas.restore();

    // Draw right wheel
    final rightWheelX = centerX + trackWidth / 2;
    canvas.save();
    canvas.translate(rightWheelX, wheelY);
    canvas.rotate(-angle * 3.14159 / 180); // Opposite angle for right wheel
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: wheelHeight, height: wheelWidth),
        const Radius.circular(3),
      ),
      wheelPaint,
    );
    // Steering arm
    canvas.drawLine(
      const Offset(0, 0),
      Offset(-15, 0),
      armPaint,
    );
    canvas.restore();

    // Draw Ackerman bars visualization
    final barPaint = Paint()
      ..color = Colors.white54
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round;

    // Draw tie rod lines
    canvas.drawLine(
      Offset(leftWheelX, wheelY + 8),
      Offset(centerX, centerY + 6),
      barPaint,
    );
    canvas.drawLine(
      Offset(rightWheelX, wheelY + 8),
      Offset(centerX, centerY + 6),
      barPaint,
    );

    // Draw Ackerman position number
    final textPainter = TextPainter(
      text: TextSpan(
        text: '$ackermanPosition',
        style: const TextStyle(
          color: Color(0xFFE53935),
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(centerX - textPainter.width / 2, size.height - 18));
  }

  @override
  bool shouldRepaint(covariant AckermanDiagramPainter oldDelegate) {
    return ackermanPosition != oldDelegate.ackermanPosition;
  }
}
