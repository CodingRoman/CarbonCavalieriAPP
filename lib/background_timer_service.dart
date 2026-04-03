import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BackgroundTimerService {
  static final FlutterBackgroundService _service = FlutterBackgroundService();

  static const String _stopwatchAction = 'stopwatch';
  static const String _timerAction = 'timer';

  // Keys for SharedPreferences
  static const String _keyMode = 'timer_mode';
  static const String _keyRemainingSeconds = 'remaining_seconds';
  static const String _keyStopwatchMillis = 'stopwatch_millis';
  static const String _keyIsRunning = 'is_running';
  static const String _keyStartTime = 'start_time';

  static Future<void> initialize() async {
    await _service.configure(
      iosConfiguration: IosConfiguration(
        autoStart: false,
        onForeground: onStart,
        onBackground: onIosBackground,
      ),
      androidConfiguration: AndroidConfiguration(
        onStart: onStart,
        autoStart: false,
        isForegroundMode: true,
        notificationChannelId: 'carbon_cavalieri_timer',
        initialNotificationTitle: 'Carbon Cavalieri',
        initialNotificationContent: 'Timer läuft im Hintergrund',
      ),
    );
  }

  @pragma('vm:entry-point')
  static Future<bool> onIosBackground(ServiceInstance service) async {
    return true;
  }

  @pragma('vm:entry-point')
  static void onStart(ServiceInstance service) async {
    Timer? timer;
    Timer? stopwatchTimer;

    // Load initial state from SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    bool wasRunning = prefs.getBool(_keyIsRunning) ?? false;
    String mode = prefs.getString(_keyMode) ?? 'timer';
    int remainingSeconds = prefs.getInt(_keyRemainingSeconds) ?? 0;
    int stopwatchMillis = prefs.getInt(_keyStopwatchMillis) ?? 0;
    int? startTime = prefs.getInt(_keyStartTime);

    // If was running, calculate elapsed time
    if (wasRunning && startTime != null) {
      final elapsed = DateTime.now().millisecondsSinceEpoch - startTime;
      if (mode == 'stopwatch') {
        stopwatchMillis += elapsed;
      } else {
        remainingSeconds -= (elapsed ~/ 1000);
        if (remainingSeconds < 0) remainingSeconds = 0;
      }
    }

    service.on('start_stopwatch').listen((event) async {
      timer?.cancel();
      stopwatchTimer?.cancel();

      stopwatchMillis = 0;
      final start = DateTime.now().millisecondsSinceEpoch;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyMode, 'stopwatch');
      await prefs.setBool(_keyIsRunning, true);
      await prefs.setInt(_keyStartTime, start);

      stopwatchTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) async {
        stopwatchMillis += 100;
        service.invoke('update', {
          'type': _stopwatchAction,
          'millis': stopwatchMillis,
          'isRunning': true,
        });

        // Save state periodically
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt(_keyStopwatchMillis, stopwatchMillis);
      });
    });

    service.on('start_timer').listen((event) async {
      if (event != null && event['seconds'] != null) {
        remainingSeconds = event['seconds'];
      }
      timer?.cancel();
      stopwatchTimer?.cancel();

      final start = DateTime.now().millisecondsSinceEpoch;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyMode, 'timer');
      await prefs.setInt(_keyRemainingSeconds, remainingSeconds);
      await prefs.setBool(_keyIsRunning, true);
      await prefs.setInt(_keyStartTime, start);

      timer = Timer.periodic(const Duration(seconds: 1), (timer) async {
        if (remainingSeconds > 0) {
          remainingSeconds--;
          service.invoke('update', {
            'type': _timerAction,
            'remainingSeconds': remainingSeconds,
            'isRunning': true,
          });

          // Save state periodically
          final prefs = await SharedPreferences.getInstance();
          await prefs.setInt(_keyRemainingSeconds, remainingSeconds);
        } else {
          timer.cancel();
          service.invoke('update', {
            'type': _timerAction,
            'remainingSeconds': 0,
            'isRunning': false,
            'alarm': true,
          });

          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool(_keyIsRunning, false);
        }
      });
    });

    service.on('pause').listen((event) async {
      timer?.cancel();
      stopwatchTimer?.cancel();

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyIsRunning, false);
      await prefs.remove(_keyStartTime);

      service.invoke('update', {'isRunning': false});
    });

    service.on('reset').listen((event) async {
      timer?.cancel();
      stopwatchTimer?.cancel();

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyIsRunning, false);
      await prefs.setInt(_keyRemainingSeconds, 0);
      await prefs.setInt(_keyStopwatchMillis, 0);
      await prefs.remove(_keyStartTime);

      service.invoke('update', {
        'remainingSeconds': 0,
        'millis': 0,
        'isRunning': false,
        'reset': true,
      });
    });
  }

  static Future<void> startService() async {
    await _service.startService();
  }

  static Future<bool> isRunning() async {
    return await _service.isRunning();
  }

  static Stream<Map<String, dynamic>?> get onUpdate {
    return _service.on('update');
  }

  static void startStopwatch() {
    _service.invoke('start_stopwatch');
  }

  static void startTimer(int seconds) {
    _service.invoke('start_timer', {'seconds': seconds});
  }

  static void pause() {
    _service.invoke('pause');
  }

  static void reset() {
    _service.invoke('reset');
  }

  static void stopService() {
    _service.invoke('stop');
  }
}
