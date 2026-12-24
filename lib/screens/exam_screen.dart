import 'package:flutter/material.dart';
import '../data/curriculum_data.dart';
import '../services/feedback_service.dart';
import '../services/progress_service.dart';
import '../theme/app_theme.dart';
import '../utils/lang.dart';
import '../widgets/game_result_dialog.dart';

class ExamScreen extends StatefulWidget {
  /// Full grade name, e.g. 'الصف الأول الابتدائي' or 'الصف الرابع الابتدائي'
  final String grade;

  /// 'الترم الأول' or 'الترم الثاني'
  final String term;

  /// Optional initial subject filter: 'all', 'Math', 'English', 'Arabic', or 'Science'
  final String initialSubject;

  /// Optional initial exam type: 'monthly', 'midterm', or 'final'
  final String initialExamType;

  const ExamScreen({
    super.key,
    required this.grade,
    required this.term,
    this.initialSubject = 'all',
    this.initialExamType = 'monthly',
  });

  @override
  State<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends State<ExamScreen> {
  late String _term;
  late String _subject;
  String _examType = 'monthly';
  String _difficulty = 'all';
  String _governorate = 'الكل';

  List<ExamQuestion> _questions = [];
  List<int> _order = [];
  int _currentIndex = 0;
  int _score = 0;
  int _starsEarned = 0;
  int? _selectedChoice;

  bool get _isGrade4 => widget.grade.contains('الرابع');

  @override
  void initState() {
    super.initState();
    _term = widget.term;
    _subject = widget.initialSubject;
    if (ExamQuestion.examTypes.contains(widget.initialExamType)) {
      _examType = widget.initialExamType;
    }
    if (_subject == 'Science' && !_isGrade4) {
      _subject = 'all';
    }
    _loadQuestions();
  }

  int _targetQuestionCount() {
    final baseCount = switch (_examType) {
      'monthly' => 12,
      'midterm' => 18,
      'final' => 50,
      _ => 12,
    };
    return _examType != 'final' && _difficulty == 'hard'
        ? baseCount + 6
        : baseCount;
  }

  void _loadQuestions() {
    var pool = CurriculumData.getExams(
      grade: widget.grade,
      term: _term,
      examType: _examType,
      governorate: _governorate,
      subject: _subject,
      difficulty: _examType == 'final' ? 'all' : _difficulty,
    );

    if (pool.length < 6) {
      final widerSameTerm = CurriculumData.getExams(
        grade: widget.grade,
        term: _term,
        examType: _examType,
        governorate: 'الكل',
        subject: _subject,
        difficulty: 'all',
      );
      if (widerSameTerm.length > pool.length) {
        pool = widerSameTerm;
      }
    }

    if (pool.length < 6) {
      for (final type in const ['monthly', 'midterm', 'final']) {
        final extra = CurriculumData.getExams(
          grade: widget.grade,
          term: _term,
          examType: type,
          governorate: 'الكل',
          subject: _subject,
          difficulty: _difficulty == 'all' ? 'all' : _difficulty,
        );
        for (final item in extra) {
          if (!pool.any((q) => q.id == item.id)) {
            pool.add(item);
          }
        }
      }
    }

    if (pool.length < 6) {
      for (final otherTerm in const ['الترم الأول', 'الترم الثاني']) {
        final extra = CurriculumData.getExams(
          grade: widget.grade,
          term: otherTerm,
          examType: _examType,
          governorate: 'الكل',
          subject: _subject,
          difficulty: 'all',
        );
        for (final item in extra) {
          if (!pool.any((q) => q.id == item.id)) {
            pool.add(item);
          }
        }
      }
    }

    if (_examType == 'midterm' ||
        _examType == 'final' ||
        _difficulty == 'hard') {
      pool.sort((a, b) {
        int rank(String d) {
          if (_difficulty != 'all' && d == _difficulty) return 0;
          return switch (d) {
            'hard' => 1,
            'medium' => 2,
            _ => 3,
          };
        }

        return rank(a.difficulty).compareTo(rank(b.difficulty));
      });
    } else {
      pool.shuffle();
    }

    final limit = _targetQuestionCount();
    _questions = pool.take(limit).toList();
    _currentIndex = 0;
    _score = 0;
    _starsEarned = 0;
    _prepareQuestion();
  }

  /// Answers are stored with the right one first, so shuffle their order.
  void _prepareQuestion() {
    _selectedChoice = null;
    if (_currentIndex < _questions.length) {
      _order = List.generate(_questions[_currentIndex].choices.length, (i) => i)
        ..shuffle();
    } else {
      _order = [];
    }
  }

  int _pointsForQuestion(ExamQuestion q) {
    return switch (q.difficulty) {
      'hard' => 4,
      'medium' => 3,
      _ => 2,
    };
  }

  void _onChoice(int position, ExamQuestion q) {
    if (_selectedChoice != null) return;
    final correct = _order[position] == q.correctIndex;
    final pts = _pointsForQuestion(q);
    setState(() {
      _selectedChoice = position;
      if (correct) {
        _score++;
        _starsEarned += pts;
      }
    });
    if (correct) {
      FeedbackService.correct();
      ProgressService.addStars(pts);
    }
  }

  Future<void> _next() async {
    if (_currentIndex + 1 < _questions.length) {
      setState(() {
        _currentIndex++;
        _prepareQuestion();
      });
      return;
    }

    final replay = await GameResultDialog.show(
      context,
      language: 'ar',
      correct: _score,
      total: _questions.length,
      starsEarned: _starsEarned,
    );
    if (!mounted) return;
    if (replay) {
      setState(_loadQuestions);
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentQ =
        _currentIndex < _questions.length ? _questions[_currentIndex] : null;

    return Scaffold(
      appBar: AppBar(title: const Text('الاختبارات 📝')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                        value: 'الترم الأول', label: Text('الترم الأول')),
                    ButtonSegment(
                        value: 'الترم الثاني', label: Text('الترم الثاني')),
                  ],
                  selected: {_term},
                  onSelectionChanged: (val) {
                    setState(() {
                      _term = val.first;
                      _loadQuestions();
                    });
                  },
                ),
                const SizedBox(height: 10),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'monthly', label: Text('شهري')),
                    ButtonSegment(value: 'midterm', label: Text('نصف العام')),
                    ButtonSegment(value: 'final', label: Text('آخر العام')),
                  ],
                  selected: {_examType},
                  onSelectionChanged: (val) {
                    setState(() {
                      _examType = val.first;
                      _loadQuestions();
                    });
                  },
                ),
                const SizedBox(height: 10),
                SegmentedButton<String>(
                  segments: [
                    const ButtonSegment(value: 'all', label: Text('الكل')),
                    const ButtonSegment(
                        value: 'Arabic', label: Text('عربي 📖')),
                    const ButtonSegment(value: 'Math', label: Text('ماث ➕')),
                    const ButtonSegment(
                        value: 'English', label: Text('إنجليزي 🔤')),
                    if (_isGrade4)
                      const ButtonSegment(
                          value: 'Science', label: Text('ساينس 🔬')),
                  ],
                  selected: {_subject},
                  onSelectionChanged: (val) {
                    setState(() {
                      _subject = val.first;
                      _loadQuestions();
                    });
                  },
                ),
                const SizedBox(height: 10),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'all', label: Text('متنوع')),
                    ButtonSegment(value: 'easy', label: Text('سهل')),
                    ButtonSegment(value: 'medium', label: Text('متوسط')),
                    ButtonSegment(value: 'hard', label: Text('تحدي 🔥')),
                  ],
                  selected: {_difficulty},
                  onSelectionChanged: (val) {
                    setState(() {
                      _difficulty = val.first;
                      _loadQuestions();
                    });
                  },
                ),
                if (_examType == 'final') ...[
                  const SizedBox(height: 6),
                  Text(
                    'المراجعة النهائية تشمل كل المستويات، وتعرض المستوى المختار أولاً.',
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                ],
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _governorate,
                  decoration: const InputDecoration(labelText: 'اختر المحافظة'),
                  items: CurriculumData.governorates
                      .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                      .toList(),
                  onChanged: (val) {
                    if (val == null) return;
                    setState(() {
                      _governorate = val;
                      _loadQuestions();
                    });
                  },
                ),
                const SizedBox(height: 20),
                if (currentQ == null)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: Text(
                        'لا توجد أسئلة مطابقة لهذا الاختيار حالياً.',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                  )
                else
                  ..._buildQuestion(currentQ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildQuestion(ExamQuestion q) {
    final isEnglish = looksEnglish(q.questionText);
    final answered = _selectedChoice != null;

    return [
      LinearProgressIndicator(
        value: (_currentIndex + (answered ? 1 : 0)) / _questions.length,
        minHeight: 10,
        borderRadius: BorderRadius.circular(10),
        backgroundColor: Colors.grey.shade200,
        valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.mintGreen),
      ),
      const SizedBox(height: 8),
      Text(
        '${q.subject} | ${q.difficulty.toUpperCase()} | محافظة: ${q.governorate} | سؤال ${_currentIndex + 1} من ${_questions.length} | الدرجة: $_score',
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 12),
      Directionality(
        textDirection: isEnglish ? TextDirection.ltr : TextDirection.rtl,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Text(
                  q.questionText,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 12),
            for (int pos = 0; pos < _order.length; pos++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _buildChoice(q, pos),
              ),
          ],
        ),
      ),
      if (answered) ...[
        const SizedBox(height: 6),
        Text(
          q.explanation,
          style: const TextStyle(
            color: Colors.teal,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: _next,
          child: Text(
            _currentIndex + 1 < _questions.length
                ? 'السؤال التالي'
                : 'إنهاء الاختبار',
          ),
        ),
      ],
    ];
  }

  Widget _buildChoice(ExamQuestion q, int pos) {
    final answered = _selectedChoice != null;
    final isCorrectChoice = _order[pos] == q.correctIndex;
    final isPicked = _selectedChoice == pos;

    Color color = AppTheme.primaryBlue;
    if (answered && isCorrectChoice) {
      color = AppTheme.mintGreen;
    } else if (answered && isPicked) {
      color = AppTheme.playfulCoral;
    } else if (answered) {
      color = Colors.grey.shade400;
    }

    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(60),
      ),
      onPressed: () => _onChoice(pos, q),
      child: Text(q.choices[_order[pos]]),
    );
  }
}
