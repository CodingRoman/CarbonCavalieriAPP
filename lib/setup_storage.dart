import 'dart:convert';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';

class SetupStorage {
  static const String _setupsKey = 'saved_setups';

  // Save setup to SharedPreferences
  static Future<bool> saveSetup(Map<String, dynamic> setupData, String fileName) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final setups = await loadAllSetups();

      // Sanitize the name for use as key
      final sanitizedName = fileName.replaceAll(RegExp(r'[^\w\s-]'), '').replaceAll(' ', '_');

      // Add timestamp
      setupData['name'] = sanitizedName;
      setupData['date'] = DateTime.now().toIso8601String();

      // Find existing index or add new
      final existingIndex = setups.indexWhere((s) => s['name'] == sanitizedName);
      if (existingIndex >= 0) {
        setups[existingIndex] = setupData;
      } else {
        setups.add(setupData);
      }

      // Save all setups as JSON
      final jsonString = json.encode(setups);
      return await prefs.setString(_setupsKey, jsonString);
    } catch (e) {
      return false;
    }
  }

  // Load all setups
  static Future<List<Map<String, dynamic>>> loadAllSetups() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_setupsKey);

      if (jsonString == null || jsonString.isEmpty) {
        return [];
      }

      final setups = json.decode(jsonString) as List<dynamic>;
      final result = setups.map((s) => Map<String, dynamic>.from(s as Map)).toList();

      // Sort by date, newest first
      result.sort((a, b) {
        final dateA = DateTime.tryParse(a['date'] ?? '') ?? DateTime(1970);
        final dateB = DateTime.tryParse(b['date'] ?? '') ?? DateTime(1970);
        return dateB.compareTo(dateA);
      });

      return result;
    } catch (e) {
      return [];
    }
  }

  // Load a specific setup by name
  static Future<Map<String, dynamic>?> loadSetup(String fileName) async {
    try {
      final setups = await loadAllSetups();
      final sanitizedName = fileName.replaceAll(RegExp(r'[^\w\s-]'), '').replaceAll(' ', '_');

      for (final setup in setups) {
        if (setup['name'] == sanitizedName) {
          return setup;
        }
      }
    } catch (e) {
      // Handle error
    }
    return null;
  }

  // Delete a setup
  static Future<bool> deleteSetup(String fileName) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final setups = await loadAllSetups();

      final sanitizedName = fileName.replaceAll(RegExp(r'[^\w\s-]'), '').replaceAll(' ', '_');
      setups.removeWhere((s) => s['name'] == sanitizedName);

      final jsonString = json.encode(setups);
      return await prefs.setString(_setupsKey, jsonString);
    } catch (e) {
      return false;
    }
  }

  // Export setup using share_plus
  static Future<bool> exportSetup(Map<String, dynamic> setupData, String fileName) async {
    try {
      final sanitizedName = fileName.replaceAll(RegExp(r'[^\w\s-]'), '').replaceAll(' ', '_');
      final jsonString = const JsonEncoder.withIndent('  ').convert(setupData);

      // Create temp file for sharing
      final tempDir = Directory.systemTemp;
      final file = File('${tempDir.path}/$sanitizedName.json');
      await file.writeAsString(jsonString);

      // Share the file
      final result = await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Carbon Cavalieri Setup: $fileName',
      );

      return result.status == ShareResultStatus.success;
    } catch (e) {
      print('Export error: $e');
      return false;
    }
  }

  // Import setup - placeholder
  static Future<Map<String, dynamic>?> importSetup() async {
    // TODO: Implement import functionality
    return null;
  }
}
