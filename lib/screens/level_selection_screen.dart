import 'package:flutter/material.dart';
import '../data/curriculum_data.dart';
import '../models/word_item.dart';
import '../services/progress_service.dart';
import '../theme/app_theme.dart';
import 'exam_screen.dart';
import 'game_flashcards.dart';
import 'game_matching.dart';
import 'game_missing_letters.dart';
import 'game_spelling_bee.dart';

/// Lets the child pick a term and one of the games or exam mode for a subject.
class LevelSelectionScreen extends StatefulWidget {
  /// 'ar', 'en', or 'math'
  final String language;
  final String grade;

  const LevelSelectionScreen({
    super.key,
    required this.language,
    required this.grade,
  });

  @override
  State<LevelSelectionScreen> createState() => _LevelSelectionScreenState();
}

class _LevelSelectionScreenState extends State<LevelSelectionScreen> {
  int _unitIndex = 0;
  int _learned = 0;

  bool get _isMath => widget.language.toLowerCase().contains('math');
  bool get _isEnglish => !_isMath && widget.language.toLowerCase().startsWith('en');

  List<String> get _units => CurriculumData.getUnitsForLanguage(_isEnglish ? 'en' : 'ar');

  List<WordItem> get _words => CurriculumData.getWordsByUnit(
        widget.language,
        _units[_unitIndex],
        grade: widget.grade,
      );

  String get _currentTerm =>
      (_units[_unitIndex] == 'الترم الثاني' || _units[_unitIndex] == 'Term 2')
          ? 'الترم الثاني'
          : 'الترم الأول';

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final count = await ProgressService.learnedCount(_words.map((w) => w.id));
    if (!mounted) return;
    setState(() => _learned = count);
  }

  Future<void> _play(Widget screen) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    _loadProgress();
  }

  @override
  Widget build(BuildContext context) {
    final words = _words;
    final title = _isMath
        ? 'Math (أولى ابتدائي)'
        : _isEnglish
            ? 'English (Connect 1)'
            : 'لغتي العربية';
    final progress = words.isEmpty ? 0.0 : _learned / words.length;

    final games = <_GameInfo>[
      _GameInfo(
        emoji: '🧩',
        title: _isMath ? 'أكمل الناتج أو الرقم' : 'أكمل الحرف الناقص',
        subtitle: _isMath ? 'اختر القيمة أو الرمز الصحيح' : 'اختر الحرف الذي يكمل الكلمة',
        color: AppTheme.playfulCoral,
        minWords: 1,
        builder: () => GameMissingLettersScreen(words: words, title: title),
      ),
      _GameInfo(
        emoji: '🔗',
        title: _isMath ? 'اربط المسألة بالشرح' : 'اربط الصورة بالكلمة',
        subtitle: _isMath ? 'صل كل مسألة بمعناها' : 'صل كل صورة بكلمتها',
        color: AppTheme.purpleFun,
        minWords: 2,
        builder: () => GameMatchingScreen(words: words, title: title),
      ),
      _GameInfo(
        emoji: '🐝',
        title: _isMath ? 'رتّب الرموز والأرقام' : 'رتّب الحروف',
        subtitle: _isMath ? 'رتّب أجزاء المسألة أو النمط' : 'اسمع الكلمة ورتّب حروفها',
        color: AppTheme.primaryBlue,
        minWords: 1,
        builder: () => GameSpellingBeeScreen(words: words, title: title),
      ),
      _GameInfo(
        emoji: '🎴',
        title: 'بطاقات الحفظ',
        subtitle: _isMath ? 'راجع القواعد والأرقام خطوة بخطوة' : 'اقلب البطاقة واسمع النطق',
        color: AppTheme.mintGreen,
        minWords: 1,
        builder: () => GameFlashcardsScreen(words: words, title: title),
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                SegmentedButton<int>(
                  segments: [
                    for (int i = 0; i < _units.length; i++)
                      ButtonSegment(value: i, label: Text(_units[i])),
                  ],
                  selected: {_unitIndex},
                  onSelectionChanged: (sel) {
                    setState(() => _unitIndex = sel.first);
                    _loadProgress();
                  },
                ),
                const SizedBox(height: 18),
                Text(
                  'تعلّمت $_learned من ${words.length} ${_isMath ? 'مفاهيم' : 'كلمات'} 🌱',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 14,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.mintGreen),
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: () => _play(
                    ExamScreen(
                      grade: widget.grade,
                      term: _currentTerm,
                      initialSubject: _isMath ? 'Math' : (_isEnglish ? 'English' : 'all'),
                    ),
                  ),
                  icon: const Icon(Icons.quiz_rounded),
                  label: Text(
                    _isMath ? 'ابدأ اختبار الماث 📝' : 'ابدأ الاختبارات 📝',
                  ),
                ),
                const SizedBox(height: 22),
                if (words.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: Text(
                        'دروس جديدة قادمة قريباً! 🎈',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  )
                else
                  for (final g in games)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _GameCard(
                        info: g,
                        enabled: words.length >= g.minWords,
                        onTap: () => _play(g.builder()),
                      ),
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GameInfo {
  final String emoji;
  final String title;
  final String subtitle;
  final Color color;
  final int minWords;
  final Widget Function() builder;

  const _GameInfo({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.minWords,
    required this.builder,
  });
}

class _GameCard extends StatelessWidget {
  final _GameInfo info;
  final bool enabled;
  final VoidCallback onTap;

  const _GameCard({
    required this.info,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: enabled ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 68,
                  height: 68,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: info.color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(info.emoji, style: const TextStyle(fontSize: 38)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        info.title,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        info.subtitle,
                        style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.play_circle_fill_rounded, color: info.color, size: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}