import 'package:flutter/material.dart';
import '../data/curriculum_data.dart';
import '../services/feedback_service.dart';
import '../services/progress_service.dart';
import '../theme/app_theme.dart';
import '../utils/lang.dart';
import '../widgets/game_result_dialog.dart';

class ExamScreen extends StatefulWidget {
  /// Full grade name, e.g. 'الصف الأول الابتدائي'
  final String grade;

  /// 'الترم الأول' or 'الترم الثاني'
  final String term;

  const ExamScreen({
    super.key,
    required this.grade,
    required this.term,
  });

  @override
  State<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends State<ExamScreen> {
  late String _term;
  String _examType = 'monthly';
  String _governorate = 'الكل';

  List<ExamQuestion> _questions = [];
  List<int> _order = [];
  int _currentIndex = 0;
  int _score = 0;
  int _starsEarned = 0;
  int? _selectedChoice;

  @override
  void initState() {
    super.initState();
    _term = widget.term;
    _loadQuestions();
  }

  void _loadQuestions() {
    _questions = CurriculumData.getExams(
      grade: widget.grade,
      term: _term,
      examType: _examType,
      governorate: _governorate,
    )..shuffle();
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

  void _onChoice(int position, ExamQuestion q) {
    if (_selectedChoice != null) return;
    final correct = _order[position] == q.correctIndex;
    setState(() {
      _selectedChoice = position;
      if (correct) {
        _score++;
        _starsEarned += 2;
      }
    });
    if (correct) {
      FeedbackService.correct();
      ProgressService.addStars(2);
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
                    ButtonSegment(value: 'الترم الأول', label: Text('الترم الأول')),
                    ButtonSegment(value: 'الترم الثاني', label: Text('الترم الثاني')),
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
        'محافظة: ${q.governorate} | سؤال ${_currentIndex + 1} من ${_questions.length} | الدرجة: $_score',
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
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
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
            _currentIndex + 1 < _questions.length ? 'السؤال التالي' : 'إنهاء الاختبار',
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
