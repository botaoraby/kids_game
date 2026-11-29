import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/curriculum_data.dart';
import '../models/word_item.dart';
import '../services/progress_service.dart';
import '../theme/app_theme.dart';

/// Progress report for parents. A small maths question keeps young
/// children out of it.
class ProgressReportScreen extends StatefulWidget {
  final String grade;

  const ProgressReportScreen({
    super.key,
    this.grade = 'الصف الأول الابتدائي',
  });

  @override
  State<ProgressReportScreen> createState() => _ProgressReportScreenState();
}

class _ProgressReportScreenState extends State<ProgressReportScreen> {
  final Random _rng = Random();
  final TextEditingController _answerController = TextEditingController();
  late int _a;
  late int _b;
  bool _unlocked = false;
  bool _wrongAnswer = false;

  @override
  void initState() {
    super.initState();
    _a = 6 + _rng.nextInt(4);
    _b = 5 + _rng.nextInt(5);
  }

  @override
  void dispose() {
    _answerController.dispose();
    super.dispose();
  }

  void _checkGate() {
    if (int.tryParse(_answerController.text.trim()) == _a + _b) {
      setState(() => _unlocked = true);
    } else {
      setState(() {
        _wrongAnswer = true;
        _answerController.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تقرير ولي الأمر 👨‍👩‍👧')),
      body: SafeArea(
        child: _unlocked ? _ReportBody(grade: widget.grade) : _buildGate(),
      ),
    );
  }

  Widget _buildGate() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('🔒', style: TextStyle(fontSize: 48)),
                  const SizedBox(height: 8),
                  const Text(
                    'هذه الصفحة لولي الأمر',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'للدخول، أجب عن السؤال: $_a + $_b = ؟',
                    style: const TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _answerController,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 24),
                    decoration: InputDecoration(
                      hintText: 'الإجابة',
                      errorText: _wrongAnswer ? 'إجابة غير صحيحة، حاول مرة أخرى' : null,
                    ),
                    onSubmitted: (_) => _checkGate(),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _checkGate,
                      child: const Text('دخول'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReportData {
  final ProgressStats stats;
  final List<_SectionProgress> sections;
  final List<_PracticeWord> practiceWords;

  const _ReportData(this.stats, this.sections, this.practiceWords);
}

class _SectionProgress {
  final String label;
  final int learned;
  final int total;

  const _SectionProgress(this.label, this.learned, this.total);
}

class _PracticeWord {
  final WordItem word;
  final int mistakes;

  const _PracticeWord(this.word, this.mistakes);
}

class _ReportBody extends StatelessWidget {
  final String grade;

  const _ReportBody({required this.grade});

  Future<_ReportData> _load() async {
    final stats = await ProgressService.getStats();
    final learned = await ProgressService.getLearnedIds();

    final sections = <_SectionProgress>[];
    final practice = <_PracticeWord>[];

    final subjectCodes = grade.contains('الرابع')
        ? const [
            ('ar', 'اللغة العربية'),
            ('en', 'English'),
            ('math', 'Math'),
            ('science', 'Science'),
          ]
        : const [
            ('ar', 'اللغة العربية'),
            ('en', 'English'),
            ('math', 'Math'),
          ];

    for (final (code, name) in subjectCodes) {
      final units = CurriculumData.getUnitsForLanguage(
        code == 'ar' ? 'ar' : 'en',
      );
      for (int i = 0; i < units.length; i++) {
        final words = CurriculumData.getWordsByUnit(
          code,
          units[i],
          grade: grade,
        );
        if (words.isEmpty) continue;
        final termLabel = i == 0 ? 'الترم الأول' : 'الترم الثاني';
        sections.add(_SectionProgress(
          '$name - $termLabel',
          words.where((w) => learned.contains(w.id)).length,
          words.length,
        ));
        for (final w in words) {
          final m = await ProgressService.mistakeCount(w.id);
          if (m > 0) practice.add(_PracticeWord(w, m));
        }
      }
    }

    practice.sort((a, b) => b.mistakes.compareTo(a.mistakes));
    return _ReportData(stats, sections, practice.take(8).toList());
  }

  /// Plain-text version of the report, handy to paste into WhatsApp.
  String _summaryText(_ReportData data) {
    final s = data.stats;
    final b = StringBuffer()
      ..writeln('تقرير التقدم - $grade')
      ..writeln('⭐ النجوم: ${s.stars}')
      ..writeln('📚 الكلمات المتعلَّمة: ${s.learnedWords}')
      ..writeln('🔥 أيام متتالية: ${s.streak}')
      ..writeln('🎮 ألعاب مكتملة: ${s.gamesPlayed}')
      ..writeln('🎯 ألعاب بلا أخطاء: ${s.perfectGames}')
      ..writeln()
      ..writeln('التقدم في المنهج:');
    for (final sec in data.sections) {
      b.writeln('- ${sec.label}: ${sec.learned}/${sec.total}');
    }
    b
      ..writeln()
      ..writeln('عناصر تحتاج تدريباً إضافياً:');
    if (data.practiceWords.isEmpty) {
      b.writeln('- لا توجد أخطاء مسجلة');
    } else {
      for (final p in data.practiceWords) {
        b.writeln('- ${p.word.word} (${p.word.translation}): ${p.mistakes}');
      }
    }
    return b.toString();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_ReportData>(
      future: _load(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final data = snapshot.data!;
        final s = data.stats;

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'تقرير: $grade',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryBlue,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: [
                    _StatTile(emoji: '⭐', value: '${s.stars}', label: 'نجمة'),
                    _StatTile(emoji: '📚', value: '${s.learnedWords}', label: 'متعلَّم'),
                    _StatTile(emoji: '🔥', value: '${s.streak}', label: 'أيام متتالية'),
                    _StatTile(emoji: '🎮', value: '${s.gamesPlayed}', label: 'لعبة مكتملة'),
                    _StatTile(emoji: '🎯', value: '${s.perfectGames}', label: 'بلا أخطاء'),
                  ],
                ),
                const SizedBox(height: 22),
                const Text(
                  'التقدم في المنهج',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                for (final sec in data.sections)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${sec.label}  (${sec.learned}/${sec.total})',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: sec.total == 0 ? 0 : sec.learned / sec.total,
                            minHeight: 12,
                            backgroundColor: Colors.grey.shade200,
                            valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.mintGreen),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 14),
                const Text(
                  'عناصر تحتاج تدريباً إضافياً',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                if (data.practiceWords.isEmpty)
                  const Text(
                    'لا توجد أخطاء مسجلة حتى الآن، أحسنت! 🎉',
                    style: TextStyle(fontSize: 16),
                  )
                else
                  for (final p in data.practiceWords)
                    Card(
                      child: ListTile(
                        leading: Text(p.word.emoji, style: const TextStyle(fontSize: 32)),
                        title: Text(
                          p.word.word,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(p.word.translation),
                        trailing: Text(
                          '${p.mistakes} ${p.mistakes == 1 ? 'خطأ' : 'أخطاء'}',
                          style: const TextStyle(
                            color: AppTheme.playfulCoral,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(
                      ClipboardData(text: _summaryText(data)),
                    );
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('تم نسخ التقرير، يمكنك لصقه في واتساب 📋'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.copy_rounded),
                  label: const Text('نسخ التقرير للمشاركة'),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StatTile extends StatelessWidget {
  final String emoji;
  final String value;
  final String label;

  const _StatTile({required this.emoji, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 100,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
          child: Column(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 26)),
              Text(
                value,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}