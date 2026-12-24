import 'package:flutter/material.dart';

import '../data/curriculum_data.dart';
import '../theme/app_theme.dart';
import 'exam_screen.dart';
import 'home_screen.dart';

class FinalRevisionScreen extends StatefulWidget {
  final String initialGrade;

  const FinalRevisionScreen({
    super.key,
    required this.initialGrade,
  });

  @override
  State<FinalRevisionScreen> createState() => _FinalRevisionScreenState();
}

class _FinalRevisionScreenState extends State<FinalRevisionScreen> {
  late String _grade;
  String _term = ExamQuestion.term1Name;

  @override
  void initState() {
    super.initState();
    _grade = widget.initialGrade;
  }

  List<String> get _subjects => _grade == kGrade4
      ? const ['Arabic', 'English', 'Math', 'Science']
      : const ['Arabic', 'English', 'Math'];

  int _questionCount(String subject) {
    return CurriculumData.getExams(
      grade: _grade,
      term: _term,
      examType: 'final',
      subject: subject,
    ).length;
  }

  String _subjectTitle(String subject) => switch (subject) {
        'Arabic' => 'اللغة العربية',
        'English' => 'اللغة الإنجليزية',
        'Math' => 'الرياضيات',
        'Science' => 'العلوم',
        _ => subject,
      };

  String _subjectEmoji(String subject) => switch (subject) {
        'Arabic' => '📖',
        'English' => '🔤',
        'Math' => '🧮',
        'Science' => '🔬',
        _ => '⭐',
      };

  Color _subjectColor(String subject) => switch (subject) {
        'Arabic' => AppTheme.playfulCoral,
        'English' => AppTheme.mintGreen,
        'Math' => AppTheme.primaryBlue,
        'Science' => AppTheme.purpleFun,
        _ => AppTheme.primaryBlue,
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('المراجعات النهائية 🏆'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF6C63FF), Color(0xFFB14DE6)],
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Row(
                    children: [
                      Text('🎮', style: TextStyle(fontSize: 42)),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'جاهز للتحدي؟ اختر مادة وابدأ رحلة المراجعة!',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                      value: kGrade1,
                      label: Text('الأول الابتدائي'),
                    ),
                    ButtonSegment(
                      value: kGrade4,
                      label: Text('الرابع الابتدائي'),
                    ),
                  ],
                  selected: {_grade},
                  onSelectionChanged: (value) {
                    setState(() => _grade = value.first);
                  },
                ),
                const SizedBox(height: 10),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                      value: ExamQuestion.term1Name,
                      label: Text('الترم الأول'),
                    ),
                    ButtonSegment(
                      value: ExamQuestion.term2Name,
                      label: Text('الترم الثاني'),
                    ),
                  ],
                  selected: {_term},
                  onSelectionChanged: (value) {
                    setState(() => _term = value.first);
                  },
                ),
                const SizedBox(height: 18),
                for (final subject in _subjects) ...[
                  _RevisionSubjectCard(
                    emoji: _subjectEmoji(subject),
                    title: _subjectTitle(subject),
                    questionCount: _questionCount(subject),
                    color: _subjectColor(subject),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ExamScreen(
                            grade: _grade,
                            term: _term,
                            initialSubject: subject,
                            initialExamType: 'final',
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RevisionSubjectCard extends StatelessWidget {
  final String emoji;
  final String title;
  final int questionCount;
  final Color color;
  final VoidCallback onTap;

  const _RevisionSubjectCard({
    required this.emoji,
    required this.title,
    required this.questionCount,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: color.withValues(alpha: 0.16),
                child: Text(emoji, style: const TextStyle(fontSize: 27)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      questionCount > 0
                          ? '$questionCount سؤال مراجعة نهائية'
                          : 'تدريب شامل من بنك الأسئلة',
                      style: TextStyle(color: Colors.grey.shade700),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Text(
                  'ابدأ',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
