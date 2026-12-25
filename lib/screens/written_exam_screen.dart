import 'package:flutter/material.dart';

import '../data/curriculum_data.dart';
import '../theme/app_theme.dart';

class WrittenExamScreen extends StatefulWidget {
  final String grade;
  final String term;

  const WrittenExamScreen({
    super.key,
    required this.grade,
    required this.term,
  });

  @override
  State<WrittenExamScreen> createState() => _WrittenExamScreenState();
}

class _WrittenExamScreenState extends State<WrittenExamScreen> {
  final _nameController = TextEditingController();
  final _dateController = TextEditingController();
  final _classController = TextEditingController();
  final List<TextEditingController> _answerControllers = [];
  List<ExamQuestion> _questions = [];
  int? _score;

  @override
  void initState() {
    super.initState();
    var pool = CurriculumData.getExams(
      grade: widget.grade,
      term: widget.term,
      examType: 'final',
      subject: 'Arabic',
    );
    if (pool.length < 10) {
      pool = CurriculumData.getExams(
        grade: widget.grade,
        term: widget.term,
        examType: 'monthly',
        subject: 'Arabic',
      );
    }
    pool.shuffle();
    _questions = pool.take(15).toList();
    _answerControllers.addAll(
      List.generate(_questions.length, (_) => TextEditingController()),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dateController.dispose();
    _classController.dispose();
    for (final controller in _answerControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  String _normalize(String value) {
    return value
        .replaceAll(RegExp(r'[ًٌٍَُِّْـ]'), '')
        .replaceAll(RegExp(r'\s+'), '')
        .trim();
  }

  void _correctExam() {
    var score = 0;
    for (var i = 0; i < _questions.length; i++) {
      final correct = _questions[i].choices[_questions[i].correctIndex];
      if (_normalize(_answerControllers[i].text) == _normalize(correct)) {
        score++;
      }
    }
    setState(() => _score = score);
  }

  void _clearExam() {
    setState(() {
      _score = null;
      for (final controller in _answerControllers) {
        controller.clear();
      }
      _nameController.clear();
      _dateController.clear();
      _classController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('امتحان عربي قابل للكتابة'),
        actions: [
          IconButton(
            onPressed: _clearExam,
            tooltip: 'مسح الامتحان',
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          color: Color(0xFFF5F7FB),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        const Text(
                          'امتحان اللغة العربية',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textDark,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${widget.term} • ${widget.grade}',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: TextField(
                                controller: _nameController,
                                textDirection: TextDirection.rtl,
                                decoration: const InputDecoration(
                                  labelText: 'اسم الطالب',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 2,
                              child: TextField(
                                controller: _classController,
                                textDirection: TextDirection.rtl,
                                decoration: const InputDecoration(
                                  labelText: 'الفصل',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _dateController,
                          textDirection: TextDirection.rtl,
                          decoration: const InputDecoration(
                            labelText: 'التاريخ',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < _questions.length; i++) ...[
                  Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            '${i + 1}- ${_questions[i].questionText}',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _answerControllers[i],
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.right,
                            decoration: const InputDecoration(
                              labelText: 'الإجابة',
                              border: OutlineInputBorder(),
                              fillColor: Colors.white,
                              filled: true,
                            ),
                            onChanged: (_) {
                              if (_score != null) {
                                setState(() => _score = null);
                              }
                            },
                          ),
                          if (_score != null) ...[
                            const SizedBox(height: 8),
                            Builder(
                              builder: (context) {
                                final correct = _questions[i]
                                    .choices[_questions[i].correctIndex];
                                final isCorrect =
                                    _normalize(_answerControllers[i].text) ==
                                        _normalize(correct);
                                return Text(
                                  isCorrect
                                      ? 'إجابة صحيحة ✅'
                                      : 'الإجابة الصحيحة: $correct',
                                  style: TextStyle(
                                    color: isCorrect
                                        ? Colors.green.shade700
                                        : Colors.red.shade700,
                                    fontWeight: FontWeight.bold,
                                  ),
                                );
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 6),
                FilledButton.icon(
                  onPressed: _questions.isEmpty ? null : _correctExam,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(58),
                    backgroundColor: AppTheme.mintGreen,
                  ),
                  icon: const Icon(Icons.fact_check_rounded),
                  label: const Text(
                    'تصحيح الامتحان',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                if (_score != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: Card(
                      color: AppTheme.primaryBlue.withValues(alpha: 0.10),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          'النتيجة: $_score من ${_questions.length}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textDark,
                          ),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
