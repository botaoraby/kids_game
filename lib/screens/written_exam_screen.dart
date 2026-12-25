import 'package:flutter/material.dart';

import '../data/curriculum_data.dart';
import '../models/word_item.dart';
import '../theme/app_theme.dart';
import '../utils/lang.dart';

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
  late final List<String> _availableSubjects;
  late String _subject;
  List<ExamQuestion> _questions = [];
  List<WordItem> _matchWords = [];
  List<WordItem> _pictureChoices = [];
  final Map<String, int?> _matchAnswers = {};
  int? _score;

  @override
  void initState() {
    super.initState();
    _availableSubjects = ExamQuestion.subjects.where((subject) {
      return CurriculumData.getExams(
            grade: widget.grade,
            term: widget.term,
            examType: 'final',
            subject: subject,
          ).isNotEmpty ||
          CurriculumData.getExams(
            grade: widget.grade,
            term: widget.term,
            examType: 'monthly',
            subject: subject,
          ).isNotEmpty;
    }).toList();
    _subject = _availableSubjects.contains('Arabic')
        ? 'Arabic'
        : _availableSubjects.isNotEmpty
            ? _availableSubjects.first
            : 'Arabic';
    _loadSubjectContent();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dateController.dispose();
    _classController.dispose();
    _disposeAnswerControllers();
    super.dispose();
  }

  void _disposeAnswerControllers() {
    for (final controller in _answerControllers) {
      controller.dispose();
    }
    _answerControllers.clear();
  }

  String _subjectTitle(String subject) => switch (subject) {
        'Arabic' => 'اللغة العربية',
        'English' => 'اللغة الإنجليزية',
        'Math' => 'الرياضيات',
        'Science' => 'العلوم',
        _ => subject,
      };

  String _normalize(String value) {
    return value
        .replaceAll(RegExp(r'[ًٌٍَُِّْـ]'), '')
        .replaceAll(RegExp(r'\s+'), '')
        .trim()
        .toLowerCase();
  }

  void _loadSubjectContent() {
    _disposeAnswerControllers();
    var pool = CurriculumData.getExams(
      grade: widget.grade,
      term: widget.term,
      examType: 'final',
      subject: _subject,
    );
    if (pool.isEmpty) {
      pool = CurriculumData.getExams(
        grade: widget.grade,
        term: widget.term,
        examType: 'monthly',
        subject: _subject,
      );
    }
    pool.shuffle();
    _questions = pool.take(15).toList();
    _answerControllers.addAll(
      List.generate(_questions.length, (_) => TextEditingController()),
    );

    final candidates = CurriculumData.getWordsByUnit(
      _subject,
      widget.term,
      grade: widget.grade,
    );
    final seenWords = <String>{};
    _matchWords = candidates
        .where((word) =>
            word.plainWord.trim().isNotEmpty &&
            word.emoji.trim().isNotEmpty &&
            seenWords.add(_normalize(word.plainWord)))
        .take(5)
        .toList()
      ..shuffle();
    _pictureChoices = [..._matchWords]..shuffle();
    _matchAnswers.clear();
    _score = null;
  }

  void _changeSubject(String subject) {
    setState(() {
      _subject = subject;
      _loadSubjectContent();
    });
  }

  void _correctExam() {
    var score = 0;
    for (var i = 0; i < _questions.length; i++) {
      final correct = _questions[i].choices[_questions[i].correctIndex];
      if (_normalize(_answerControllers[i].text) == _normalize(correct)) {
        score++;
      }
    }
    for (final word in _matchWords) {
      final selected = _matchAnswers[word.id];
      if (selected != null && _pictureChoices[selected].id == word.id) {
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
      _matchAnswers.clear();
      _nameController.clear();
      _dateController.clear();
      _classController.clear();
    });
  }

  int get _totalQuestions => _questions.length + _matchWords.length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('امتحان مكتوب'),
        actions: [
          IconButton(
            onPressed: _clearExam,
            tooltip: 'مسح الامتحان',
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: Container(
        color: const Color(0xFFF5F7FB),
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
                        Text(
                          'امتحان ${_subjectTitle(_subject)}',
                          style: const TextStyle(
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
                        if (_availableSubjects.length > 1) ...[
                          const SizedBox(height: 14),
                          DropdownButtonFormField<String>(
                            value: _subject,
                            decoration: const InputDecoration(
                              labelText: 'المادة',
                              border: OutlineInputBorder(),
                            ),
                            items: _availableSubjects
                                .map(
                                  (subject) => DropdownMenuItem(
                                    value: subject,
                                    child: Text(_subjectTitle(subject)),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value != null && value != _subject) {
                                _changeSubject(value);
                              }
                            },
                          ),
                        ],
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
                for (var i = 0; i < _questions.length; i++)
                  _buildWrittenQuestion(i),
                if (_matchWords.isNotEmpty) _buildMatchingQuestion(),
                if (_questions.isEmpty && _matchWords.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(18),
                      child: Text(
                        'لا توجد أسئلة متاحة لهذه المادة حاليًا.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                const SizedBox(height: 6),
                FilledButton.icon(
                  onPressed: _totalQuestions == 0 ? null : _correctExam,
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
                          'النتيجة: $_score من $_totalQuestions',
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

  Widget _buildWrittenQuestion(int index) {
    final question = _questions[index];
    final correct = question.choices[question.correctIndex];
    final isCorrect = _score != null &&
        _normalize(_answerControllers[index].text) == _normalize(correct);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${index + 1}- ${question.questionText}',
              textDirection: looksEnglish(question.questionText)
                  ? TextDirection.ltr
                  : TextDirection.rtl,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _answerControllers[index],
              textDirection: looksEnglish(question.questionText)
                  ? TextDirection.ltr
                  : TextDirection.rtl,
              textAlign: TextAlign.right,
              decoration: const InputDecoration(
                labelText: 'الإجابة',
                border: OutlineInputBorder(),
                fillColor: Colors.white,
                filled: true,
              ),
              onChanged: (_) {
                if (_score != null) setState(() => _score = null);
              },
            ),
            if (_score != null) ...[
              const SizedBox(height: 8),
              Text(
                isCorrect ? 'إجابة صحيحة ✅' : 'الإجابة الصحيحة: $correct',
                textDirection: looksEnglish(correct)
                    ? TextDirection.ltr
                    : TextDirection.rtl,
                style: TextStyle(
                  color:
                      isCorrect ? Colors.green.shade700 : Colors.red.shade700,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMatchingQuestion() {
    final isArabic = _subject == 'Arabic';
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'السؤال التالي: صِل كل كلمة بالصورة المناسبة',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text('اختر رقم الصورة بجوار الكلمة.'),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: [
                for (var i = 0; i < _pictureChoices.length; i++)
                  Container(
                    width: 105,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBlue.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppTheme.primaryBlue.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'صورة ${i + 1}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _pictureChoices[i].emoji,
                          style: const TextStyle(fontSize: 38),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            for (final word in _matchWords)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        word.plainWord,
                        textDirection:
                            isArabic ? TextDirection.rtl : TextDirection.ltr,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    DropdownButton<int>(
                      value: _matchAnswers[word.id],
                      hint: const Text('رقم الصورة'),
                      items: [
                        for (var i = 0; i < _pictureChoices.length; i++)
                          DropdownMenuItem(
                            value: i,
                            child: Text('${i + 1}'),
                          ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _matchAnswers[word.id] = value;
                          _score = null;
                        });
                      },
                    ),
                    if (_score != null)
                      Icon(
                        _matchAnswers[word.id] != null &&
                                _pictureChoices[_matchAnswers[word.id]!].id ==
                                    word.id
                            ? Icons.check_circle
                            : Icons.cancel,
                        color: _matchAnswers[word.id] != null &&
                                _pictureChoices[_matchAnswers[word.id]!].id ==
                                    word.id
                            ? Colors.green
                            : Colors.red,
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
