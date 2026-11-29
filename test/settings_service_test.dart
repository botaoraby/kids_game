import 'package:flutter_test/flutter_test.dart';
import 'package:kids_grade1_flutter_game/services/settings_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('SettingsService', () {
    test('uses defaults when nothing is saved', () async {
      await SettingsService.load();
      expect(SettingsService.soundEnabled, isTrue);
      expect(SettingsService.hapticsEnabled, isTrue);
      expect(SettingsService.speechRate, SettingsService.defaultSpeechRate);
    });

    test('saved values survive a reload', () async {
      await SettingsService.setSoundEnabled(false);
      await SettingsService.setHapticsEnabled(false);
      await SettingsService.setSpeechRate(0.5);

      // Forget the in-memory values, then read them back from storage.
      SettingsService.soundEnabled = true;
      SettingsService.hapticsEnabled = true;
      SettingsService.speechRate = SettingsService.defaultSpeechRate;
      await SettingsService.load();

      expect(SettingsService.soundEnabled, isFalse);
      expect(SettingsService.hapticsEnabled, isFalse);
      expect(SettingsService.speechRate, 0.5);
    });

    test('speech rate is kept inside the allowed range', () async {
      await SettingsService.setSpeechRate(5);
      expect(SettingsService.speechRate, SettingsService.maxSpeechRate);

      await SettingsService.setSpeechRate(-1);
      expect(SettingsService.speechRate, SettingsService.minSpeechRate);
    });
  });
}
