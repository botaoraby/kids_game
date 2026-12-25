import 'package:flutter/material.dart';

import '../data/curriculum_data.dart';
import '../theme/app_theme.dart';
import 'exam_screen.dart';
import 'home_screen.dart';
import 'written_exam_screen.dart';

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
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF2F6FF), Color(0xFFFFF8E8)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final subjects = _subjects;
                    final firstRow = subjects.take(2).toList();
                    final secondRow = subjects.skip(2).toList();

                    Widget subjectCard(String subject) => _RevisionSubjectCard(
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
                        );

                    Widget subjectRow(List<String> rowSubjects) => Row(
                          children: [
                            for (int i = 0; i < rowSubjects.length; i++) ...[
                              if (i > 0) const SizedBox(width: 12),
                              Expanded(child: subjectCard(rowSubjects[i])),
                            ],
                          ],
                        );

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 16,
                          ),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF6C63FF), Color(0xFFB14DE6)],
                            ),
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF6C63FF)
                                    .withValues(alpha: 0.22),
                                blurRadius: 18,
                                offset: const Offset(0, 7),
                              ),
                            ],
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
                        SizedBox(height: constraints.maxHeight < 650 ? 10 : 16),
                        if (constraints.maxWidth < 520) ...[
                          _gradeSelector(),
                          const SizedBox(height: 8),
                          _termSelector(),
                        ] else
                          Row(
                            children: [
                              Expanded(child: _gradeSelector()),
                              const SizedBox(width: 12),
                              Expanded(child: _termSelector()),
                            ],
                          ),
                        SizedBox(height: constraints.maxHeight < 650 ? 8 : 14),
                        if (_grade == kGrade1)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: FilledButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => WrittenExamScreen(
                                      grade: kGrade1,
                                      term: _term,
                                    ),
                                  ),
                                );
                              },
                              style: FilledButton.styleFrom(
                                minimumSize: const Size.fromHeight(52),
                                backgroundColor: AppTheme.playfulCoral,
                              ),
                              icon: const Icon(Icons.edit_note_rounded),
                              label: const Text(
                                'امتحان عربي قابل للكتابة ✍️',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'اختر مغامرتك',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textDark,
                                ),
                              ),
                            ),
                            Text(
                              '${subjects.length} مواد',
                              style: TextStyle(
                                color: Colors.grey.shade700,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: Column(
                            children: [
                              Expanded(child: subjectRow(firstRow)),
                              if (secondRow.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                Expanded(child: subjectRow(secondRow)),
                              ],
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _gradeSelector() {
    return SegmentedButton<String>(
      segments: const [
        ButtonSegment(value: kGrade1, label: Text('الأول الابتدائي')),
        ButtonSegment(value: kGrade4, label: Text('الرابع الابتدائي')),
      ],
      selected: {_grade},
      onSelectionChanged: (value) {
        setState(() => _grade = value.first);
      },
    );
  }

  Widget _termSelector() {
    return SegmentedButton<String>(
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
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      elevation: 5,
      shadowColor: color.withValues(alpha: 0.18),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: InkWell(
        onTap: onTap,
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxHeight < 200) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: color.withValues(alpha: 0.14),
                      child: Text(emoji, style: const TextStyle(fontSize: 18)),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              height: 1,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            questionCount > 0
                                ? '$questionCount سؤال'
                                : 'تدريب شامل',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontSize: 10,
                              height: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: onTap,
                      tooltip: 'ابدأ اللعب',
                      style: IconButton.styleFrom(
                        backgroundColor: color,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.zero,
                        visualDensity: VisualDensity.compact,
                        minimumSize: const Size(32, 32),
                      ),
                      icon: const Icon(Icons.play_arrow_rounded),
                    ),
                  ],
                ),
              );
            }

            final compact = constraints.maxWidth < 250;
            final content = Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: compact ? 27 : 36,
                  backgroundColor: color.withValues(alpha: 0.14),
                  child: Text(
                    emoji,
                    style: TextStyle(fontSize: compact ? 25 : 34),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: compact ? 16 : 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  questionCount > 0
                      ? '$questionCount سؤال مراجعة'
                      : 'تدريب شامل من بنك الأسئلة',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontSize: compact ? 12 : 14,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: compact ? double.infinity : 150,
                  height: 44,
                  child: FilledButton.icon(
                    onPressed: onTap,
                    style: FilledButton.styleFrom(
                      backgroundColor: color,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    icon: const Icon(Icons.play_arrow_rounded, size: 20),
                    label: const Text(
                      'ابدأ اللعب',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            );

            return Padding(
              padding: EdgeInsets.all(compact ? 10 : 18),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 300),
                  child: content,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
