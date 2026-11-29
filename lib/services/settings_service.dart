import 'package:shared_preferences/shared_preferences.dart';

/// Device-wide settings (sound, speech speed, vibration).
///
/// Values are cached in memory after [load] so synchronous callers such as
/// the TTS and feedback services can read them without awaiting.
class SettingsService {
  SettingsService._();

  static const String _soundKey = 'settings_sound_enabled';
  static const String _hapticsKey = 'settings_haptics_enabled';
  static const String _rateKey = 'settings_speech_rate';

  static const double minSpeechRate = 0.2;
  static const double maxSpeechRate = 0.6;
  static const double defaultSpeechRate = 0.38;

  static bool soundEnabled = true;
  static bool hapticsEnabled = true;
  static double speechRate = defaultSpeechRate;

  /// Reads saved settings. Falls back to the defaults if storage fails.
  static Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      soundEnabled = prefs.getBool(_soundKey) ?? true;
      hapticsEnabled = prefs.getBool(_hapticsKey) ?? true;
      speechRate = _clampRate(prefs.getDouble(_rateKey) ?? defaultSpeechRate);
    } catch (_) {
      // Keep the in-memory defaults.
    }
  }

  static Future<void> setSoundEnabled(bool value) async {
    soundEnabled = value;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_soundKey, value);
    } catch (_) {}
  }

  static Future<void> setHapticsEnabled(bool value) async {
    hapticsEnabled = value;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_hapticsKey, value);
    } catch (_) {}
  }

  static Future<void> setSpeechRate(double value) async {
    speechRate = _clampRate(value);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_rateKey, speechRate);
    } catch (_) {}
  }

  static double _clampRate(double value) =>
      value.clamp(minSpeechRate, maxSpeechRate).toDouble();
}
