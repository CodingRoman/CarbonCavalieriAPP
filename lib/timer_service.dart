// Service to pass data between screens
class TimerService {
  static int? presetMinutes;
  static int? presetSeconds;
  static String? homeTrack;
  static bool shouldResetTimer = false;

  static void setPresetTime(int minutes, int seconds, {bool reset = false}) {
    presetMinutes = minutes;
    presetSeconds = seconds;
    shouldResetTimer = reset;
  }

  static void clearPreset() {
    presetMinutes = null;
    presetSeconds = null;
    shouldResetTimer = false;
  }

  static void setHomeTrack(String location) {
    homeTrack = location;
  }

  static void clearHomeTrack() {
    homeTrack = null;
  }
}
