import 'package:flutter_tts/flutter_tts.dart';
import 'settings_service.dart';

class TtsService {
  static final TtsService _instance = TtsService._internal();
  factory TtsService() => _instance;
  TtsService._internal();

  final FlutterTts _flutterTts = FlutterTts();
  bool _isInitialized = false;

  Future<void> init() async {
    if (_isInitialized) return;
    try {
      await _flutterTts.setSpeechRate(0.38); // Slower and clearer for young kids
      await _flutterTts.setVolume(1.0);
      await _flutterTts.setPitch(1.15); // Friendly, slightly higher cheerful pitch
      _isInitialized = true;
    } catch (e) {
      // Fallback silently if TTS not available in preview
    }
  }

  Future<void> speak(String text, String language) async {
    if (!SettingsService.soundEnabled) return;
    try {
      await init();
      await _flutterTts.setSpeechRate(SettingsService.speechRate);
      if (language == 'ar') {
        await _flutterTts.setLanguage('ar-EG');
      } else {
        await _flutterTts.setLanguage('en-US');
      }
      await _flutterTts.speak(text);
    } catch (e) {
      // TTS error fallback
    }
  }

  Future<void> stop() async {
    try {
      await _flutterTts.stop();
    } catch (_) {}
  }
}
