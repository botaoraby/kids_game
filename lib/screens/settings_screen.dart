import 'package:flutter/material.dart';
import '../services/settings_service.dart';
import '../services/tts_service.dart';
import '../theme/app_theme.dart';

/// Sound, speech speed and vibration settings.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late bool _sound;
  late bool _haptics;
  late double _rate;

  @override
  void initState() {
    super.initState();
    _sound = SettingsService.soundEnabled;
    _haptics = SettingsService.hapticsEnabled;
    _rate = SettingsService.speechRate;
  }

  @override
  void dispose() {
    TtsService().stop();
    super.dispose();
  }

  Future<void> _previewVoice() async {
    await TtsService().stop();
    await TtsService().speak('أحسنت يا بطل', 'ar');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات ⚙️')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: SwitchListTile(
                    secondary: const Text('🔊', style: TextStyle(fontSize: 28)),
                    title: const Text(
                      'الصوت والنطق',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: const Text('نطق الكلمات والتشجيع الصوتي'),
                    value: _sound,
                    onChanged: (value) {
                      setState(() => _sound = value);
                      SettingsService.setSoundEnabled(value);
                      if (!value) TtsService().stop();
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: SwitchListTile(
                    secondary: const Text('📳', style: TextStyle(fontSize: 28)),
                    title: const Text(
                      'الاهتزاز',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: const Text('اهتزاز خفيف عند الإجابة'),
                    value: _haptics,
                    onChanged: (value) {
                      setState(() => _haptics = value);
                      SettingsService.setHapticsEnabled(value);
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Text('🐢', style: TextStyle(fontSize: 28)),
                            SizedBox(width: 12),
                            Text(
                              'سرعة النطق',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        Slider(
                          value: _rate,
                          min: SettingsService.minSpeechRate,
                          max: SettingsService.maxSpeechRate,
                          divisions: 8,
                          label: _rate.toStringAsFixed(2),
                          onChanged: _sound
                              ? (value) {
                                  setState(() => _rate = value);
                                  SettingsService.speechRate = value;
                                }
                              : null,
                          onChangeEnd: (value) =>
                              SettingsService.setSpeechRate(value),
                        ),
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('بطيء'),
                            Text('سريع'),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: OutlinedButton.icon(
                            onPressed: _sound ? _previewVoice : null,
                            icon: const Icon(Icons.volume_up_rounded),
                            label: const Text('جرّب الصوت'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'تُحفظ الإعدادات على هذا الجهاز لكل الحسابات.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppTheme.textDark),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
