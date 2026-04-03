import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'l10n/app_localizations.dart';
import 'background_widget.dart';
import 'timer_service.dart';

class TimerScreen extends StatefulWidget {
  final Function(int)? onNavigateToTab;

  const TimerScreen({super.key, this.onNavigateToTab});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> with WidgetsBindingObserver, AutomaticKeepAliveClientMixin {
  // Timer mode
  bool _isStopwatch = false;
  int _minutes = 5;
  int _seconds = 0;
  int _remainingSeconds = 300;
  Timer? _timer;
  bool _isTimerRunning = false;
  bool _isAlarmPlaying = false;

  // Stopwatch
  int _stopwatchMillis = 0;
  Timer? _stopwatchTimer;
  bool _isStopwatchRunning = false;
  bool _stopwatchStopped = false;

  // Background support - timestamps
  DateTime? _backgroundStartTime;
  int _backgroundStartValue = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadSavedState();
    // Check for preset time from Tankrechner
    if (TimerService.presetMinutes != null || TimerService.presetSeconds != null) {
      _minutes = TimerService.presetMinutes ?? 5;
      _seconds = TimerService.presetSeconds ?? 0;
      _remainingSeconds = _minutes * 60 + _seconds;
      TimerService.clearPreset();
    }
  }

  Future<void> _loadSavedState() async {
    // Could load from SharedPreferences here if needed
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      // App going to background - save current state
      _saveStateForBackground();
    } else if (state == AppLifecycleState.resumed) {
      // App coming back to foreground - restore and continue
      _restoreFromBackground();
    }
  }

  void _saveStateForBackground() {
    if (_isTimerRunning || _isStopwatchRunning) {
      _backgroundStartTime = DateTime.now();
      if (_isStopwatch) {
        _backgroundStartValue = _stopwatchMillis;
      } else {
        _backgroundStartValue = _remainingSeconds;
      }
    }
  }

  void _restoreFromBackground() {
    if ((_isTimerRunning || _isStopwatchRunning) && _backgroundStartTime != null) {
      final elapsed = DateTime.now().difference(_backgroundStartTime!);
      final elapsedMillis = elapsed.inMilliseconds;

      setState(() {
        if (_isStopwatch) {
          _stopwatchMillis = _backgroundStartValue + elapsedMillis;
        } else {
          _remainingSeconds = _backgroundStartValue - elapsed.inSeconds;
          if (_remainingSeconds <= 0) {
            _remainingSeconds = 0;
            _isTimerRunning = false;
            _isAlarmPlaying = true;
            _playAlarm();
          }
        }
      });
    }
    _backgroundStartTime = null;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _stopwatchTimer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    setState(() {
      _remainingSeconds = _minutes * 60 + _seconds;
      _isTimerRunning = true;
      _isAlarmPlaying = false;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
        });
      } else {
        _timer?.cancel();
        setState(() {
          _isTimerRunning = false;
          _isAlarmPlaying = true;
        });
        _playAlarm();
      }
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    setState(() {
      _isTimerRunning = false;
    });
  }

  void _resetTimer() {
    _timer?.cancel();
    _stopAlarm();
    setState(() {
      _remainingSeconds = _minutes * 60 + _seconds;
      _isTimerRunning = false;
      _isAlarmPlaying = false;
    });
  }

  void _stopAlarm() {
    _timer?.cancel();
    setState(() {
      _isAlarmPlaying = false;
    });
  }

  void _restartTimer() {
    _stopAlarm();
    _startTimer();
  }

  Future<void> _playAlarm() async {
    for (int i = 0; i < 10; i++) {
      if (!_isAlarmPlaying) break;
      await HapticFeedback.vibrate();
      await SystemSound.play(SystemSoundType.alert);
      await Future.delayed(const Duration(milliseconds: 500));
    }
  }

  // Stopwatch functions
  void _startStopwatch() {
    if (_stopwatchStopped) {
      _stopwatchMillis = 0;
      _stopwatchStopped = false;
    }
    setState(() {
      _isStopwatchRunning = true;
    });

    _stopwatchTimer = Timer.periodic(const Duration(milliseconds: 10), (timer) {
      setState(() {
        _stopwatchMillis += 10;
      });
    });
  }

  void _pauseStopwatch() {
    _stopwatchTimer?.cancel();
    setState(() {
      _isStopwatchRunning = false;
    });
  }

  void _resetStopwatch() {
    _stopwatchTimer?.cancel();
    setState(() {
      _stopwatchStopped = true;
      _isStopwatchRunning = false;
    });
  }

  void _saveToTankrechner() {
    final totalSeconds = _stopwatchMillis ~/ 1000;
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;

    TimerService.setPresetTime(minutes, seconds);
    widget.onNavigateToTab?.call(1);
  }

  void refreshFromService() {
    if (TimerService.presetMinutes != null || TimerService.presetSeconds != null) {
      final minutes = TimerService.presetMinutes ?? 0;
      final seconds = TimerService.presetSeconds ?? 0;
      final shouldReset = TimerService.shouldResetTimer;

      TimerService.clearPreset();

      setState(() {
        // Switch to Timer mode
        _isStopwatch = false;

        // Set the time
        _minutes = minutes;
        _seconds = seconds;
        _remainingSeconds = minutes * 60 + seconds;

        // Reset timer if requested
        if (shouldReset) {
          _timer?.cancel();
          _isTimerRunning = false;
          _isAlarmPlaying = false;
        }
      });
    }
  }

  String get _displayTime {
    if (_isStopwatch) {
      final mins = (_stopwatchMillis ~/ 1000) ~/ 60;
      final secs = (_stopwatchMillis ~/ 1000) % 60;
      return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    } else {
      final mins = _remainingSeconds ~/ 60;
      final secs = _remainingSeconds % 60;
      return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    }
  }

  @override
  bool get wantKeepAlive => true;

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
              l10n.timer,
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: BackgroundImage(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Mode switch
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.grey[900]?.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.timer,
                        style: TextStyle(
                          color: !_isStopwatch ? Colors.white : Colors.grey,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Switch(
                        value: _isStopwatch,
                        onChanged: (value) {
                          setState(() {
                            _isStopwatch = value;
                          });
                        },
                        activeColor: const Color(0xFFE53935),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        l10n.stopwatch,
                        style: TextStyle(
                          color: _isStopwatch ? Colors.white : Colors.grey,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // Time display
                Container(
                  padding: const EdgeInsets.all(23),
                  decoration: BoxDecoration(
                    color: Colors.grey[900]?.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _isAlarmPlaying ? Colors.red : const Color(0xFFE53935),
                      width: 3,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        _displayTime,
                        style: TextStyle(
                          fontSize: 72,
                          fontWeight: FontWeight.bold,
                          color: _isAlarmPlaying ? Colors.red : Colors.white,
                          fontFamily: 'monospace',
                        ),
                      ),
                      if (_isAlarmPlaying)
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Text(
                            l10n.alarm,
                            style: const TextStyle(
                              fontSize: 24,
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // Timer mode: Time input (only when not running)
                if (!_isStopwatch && !_isTimerRunning && !_isAlarmPlaying) ...[
                  Text(
                    l10n.setTime,
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Minutes
                      Column(
                        children: [
                          IconButton(
                            onPressed: () {
                              if (_minutes < 59) {
                                setState(() => _minutes++);
                              }
                            },
                            icon: const Icon(Icons.keyboard_arrow_up, color: Color(0xFFE53935), size: 40),
                          ),
                          Container(
                            width: 80,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: Colors.grey[800],
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              _minutes.toString().padLeft(2, '0'),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              if (_minutes > 0) {
                                setState(() => _minutes--);
                              }
                            },
                            icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFFE53935), size: 40),
                          ),
                          Text(
                            l10n.minutes,
                            style: TextStyle(color: Colors.grey[400]),
                          ),
                        ],
                      ),
                      const SizedBox(width: 30),
                      Text(
                        ':',
                        style: TextStyle(
                          fontSize: 48,
                          color: Colors.grey[400],
                        ),
                      ),
                      const SizedBox(width: 30),
                      // Seconds
                      Column(
                        children: [
                          IconButton(
                            onPressed: () {
                              setState(() {
                                _seconds = (_seconds + 5) % 60;
                              });
                            },
                            icon: const Icon(Icons.keyboard_arrow_up, color: Color(0xFFE53935), size: 40),
                          ),
                          Container(
                            width: 80,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: Colors.grey[800],
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              _seconds.toString().padLeft(2, '0'),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              setState(() {
                                _seconds = (_seconds - 5 + 60) % 60;
                              });
                            },
                            icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFFE53935), size: 40),
                          ),
                          Text(
                            l10n.seconds,
                            style: TextStyle(color: Colors.grey[400]),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],

                const Spacer(),

                // Control buttons
                if (_isStopwatch)
                  _buildStopwatchControls(l10n)
                else
                  _buildTimerControls(l10n),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimerControls(AppLocalizations l10n) {
    if (_isAlarmPlaying) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: _stopAlarm,
              icon: const Icon(Icons.stop),
              label: Text(l10n.stopAlarm),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: _restartTimer,
              icon: const Icon(Icons.replay),
              label: Text(l10n.restartTimer),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE53935),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ),
        ],
      );
    } else {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (!_isTimerRunning)
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _startTimer,
                icon: const Icon(Icons.play_arrow),
                label: Text(l10n.start),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE53935),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            )
          else
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _pauseTimer,
                icon: const Icon(Icons.pause),
                label: Text(l10n.pause),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
          if (_isTimerRunning) ...[
            const SizedBox(width: 15),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _resetTimer,
                icon: const Icon(Icons.stop),
                label: Text(l10n.stop),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
          ],
        ],
      );
    }
  }

  Widget _buildStopwatchControls(AppLocalizations l10n) {
    final bool isPaused = !_isStopwatchRunning && _stopwatchMillis > 0;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Left button: START when stopped/paused, STOP (reset) when running
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _isStopwatchRunning ? _resetStopwatch : _startStopwatch,
                icon: Icon(_isStopwatchRunning ? Icons.stop : Icons.play_arrow),
                label: Text(_isStopwatchRunning ? l10n.stop : l10n.start),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isStopwatchRunning ? Colors.red : const Color(0xFFE53935),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
            const SizedBox(width: 15),
            // Right button: RESET when paused, PAUSE when running
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _isStopwatchRunning ? _pauseStopwatch : (isPaused ? _resetStopwatch : null),
                icon: Icon(_isStopwatchRunning ? Icons.pause : Icons.stop),
                label: Text(_isStopwatchRunning ? l10n.pause : l10n.stop),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isStopwatchRunning ? Colors.grey : Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
          ],
        ),
        if (isPaused) ...[
          const SizedBox(height: 15),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _saveToTankrechner,
              icon: const Icon(Icons.save),
              label: Text(AppLocalizations.of(context)!.saveToTankrechner),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
