import 'dart:math';
import 'package:flutter/services.dart';
import 'settings_service.dart';
import 'tts_service.dart';

/// Haptic + voice feedback. No audio files are needed: the device
/// text-to-speech voice says the encouragement.
class FeedbackService {
  FeedbackService._();

  static final Random _rng = Random();

  static const List<String> _praiseAr = [
    'أحسنت!',
    'برافو!',
    'ممتاز!',
    'عمل رائع!',
    'أنت بطل!',
  ];
  static const List<String> _praiseEn = [
    'Great job!',
    'Well done!',
    'Excellent!',
    'Awesome!',
    'Super!',
  ];

  /// A random praise line to show on screen.
  static String praise(String language) {
    final list = language == 'en' ? _praiseEn : _praiseAr;
    return list[_rng.nextInt(list.length)];
  }

  static void correct() {
    if (SettingsService.hapticsEnabled) HapticFeedback.mediumImpact();
  }

  /// Gentle buzz and a spoken "try again" in the word's language.
  static void wrong(String language) {
    if (SettingsService.hapticsEnabled) HapticFeedback.selectionClick();
    TtsService().speak(
      language == 'en' ? 'Try again' : 'حاول مرة أخرى',
      language,
    );
  }
}
