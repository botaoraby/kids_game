import 'package:flutter/material.dart';
import '../data/curriculum_data.dart';
import '../models/word_item.dart';
import '../services/daily_challenge_service.dart';
import '../services/feedback_service.dart';
import '../services/progress_service.dart';
import '../theme/app_theme.dart';
import '../utils/lang.dart';
import '../widgets/game_result_dialog.dart';

class DailyChallengeScreen extends StatefulWidget {
  final String grade;

  const DailyChallengeScreen({super.key, required this.grade});

  @override
  State<DailyChallengeScreen> createState() => _DailyChallengeScreenState();
}

class _DailyChallengeScreenState extends State<DailyChallengeScreen> {
  late List<ExamQuestion> _questions;
  List<int> _order = [];
  int _index = 0;
  int _score = 0;
  int _starsEarned = 0;
  int? _selectedChoice;

  @override
  void initState() {
    super.initState();
    _questions = DailyChallengeService.getDailyQuestions(widget.grade);
    _prepareQuestion();
  }

  void _prepareQuestion() {
    _selectedChoice = null;
    if (_index < _questions.length) {
      _order = List.generate(_questions[_index].choices.length, (i) => i)
        ..shuffle();
    } else {
      _order = [];
    }
  }

  void _onChoice(int pos, ExamQuestion q) {
    if (_selectedChoice != null) return;
    final isCorrect = _order[pos] == q.correctIndex;
    const pts = 4;
    setState(() {
      _selectedChoice = pos;
      if (isCorrect) {
        _score++;
        _starsEarned += pts;
      }
    });
    if (isCorrect) {
      FeedbackService.correct();
      ProgressService.addStars(pts);
    } else {
      FeedbackService.wrong('ar');
    }
  }

  Future<void> _next() async {
    if (_index + 1 < _questions.length) {
      setState(() {
        _index++;
        _prepareQuestion();
      });
      return;
    }

    final alreadyDone =
        await DailyChallengeService.isCompletedToday(widget.grade);
    int bonus = 0;
    if (!alreadyDone && _questions.isNotEmpty) {
      await DailyChallengeService.markCompletedToday(widget.grade);
      bonus = 5;
      await ProgressService.addStars(bonus);
    }

    if (!mounted) return;
    final replay = await GameResultDialog.show(
      context,
      language: 'ar',
      correct: _score,
      total: _questions.length,
      starsEarned: _starsEarned + bonus,
    );
    if (!mounted) return;
    if (replay) {
      setState(() {
        _index = 0;
        _score = 0;
        _starsEarned = 0;
      });
      _prepareQuestion();
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('تحدي اليوم 🎯')),
        body: const Center(child: Text('لا توجد أسئلة متاحة حالياً.')),
      );
    }

    final q = _questions[_index];
    final isEnglish = looksEnglish(q.questionText);
    final answered = _selectedChoice != null;

    return Scaffold(
      appBar: AppBar(title: Text('تحدي اليوم 🎯 • ${widget.grade}')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                LinearProgressIndicator(
                  value: (_index + (answered ? 1 : 0)) / _questions.length,
                  minHeight: 10,
                  borderRadius: BorderRadius.circular(10),
                  backgroundColor: Colors.grey.shade200,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.mintGreen),
                ),
                const SizedBox(height: 10),
                Text(
                  '${q.subject} • سؤال ${_index + 1} من ${_questions.length} • الدرجة: $_score',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 14),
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
                      const SizedBox(height: 14),
                      for (int pos = 0; pos < _order.length; pos++)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: !answered
                                  ? AppTheme.primaryBlue
                                  : _order[pos] == q.correctIndex
                                      ? AppTheme.mintGreen
                                      : _selectedChoice == pos
                                          ? AppTheme.playfulCoral
                                          : Colors.grey.shade400,
                              foregroundColor: Colors.white,
                              minimumSize: const Size.fromHeight(58),
                            ),
                            onPressed: () => _onChoice(pos, q),
                            child: Text(q.choices[_order[pos]]),
                          ),
                        ),
                    ],
                  ),
                ),
                if (answered) ...[
                  const SizedBox(height: 8),
                  Text(
                    q.explanation,
                    style: const TextStyle(
                      color: Colors.teal,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 14),
                  FilledButton(
                    onPressed: _next,
                    child: Text(
                      _index + 1 < _questions.length
                          ? 'السؤال التالي'
                          : 'إنهاء التحدي واستلام النجوم',
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MistakePracticeScreen extends StatefulWidget {
  final String grade;
  final List<WordItem> words;

  const MistakePracticeScreen({
    super.key,
    required this.grade,
    required this.words,
  });

  @override
  State<MistakePracticeScreen> createState() => _MistakePracticeScreenState();
}

class _MistakePracticeScreenState extends State<MistakePracticeScreen> {
  late List<WordItem> _queue;
  int _index = 0;
  bool _showAnswer = false;
  int _reviewed = 0;

  @override
  void initState() {
    super.initState();
    _queue = List.of(widget.words)..shuffle();
  }

  Future<void> _markMastered() async {
    final current = _queue[_index];
    await ProgressService.markWordLearned(current.id);
    await ProgressService.addStars(2);
    FeedbackService.correct();
    _moveNext();
  }

  void _moveNext() {
    if (_index + 1 < _queue.length) {
      setState(() {
        _index++;
        _showAnswer = false;
        _reviewed++;
      });
    } else {
      Navigator.of(context).pop(_reviewed + 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final word = _queue[_index];

    return Scaffold(
      appBar: AppBar(title: const Text('مراجعة الأخطاء 🛠️')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'عنصر ${_index + 1} من ${_queue.length}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Text(word.emoji, style: const TextStyle(fontSize: 64)),
                          const SizedBox(height: 12),
                          Text(
                            word.translation,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            word.hint,
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 15, color: Colors.grey.shade600),
                          ),
                          if (_showAnswer) ...[
                            const Divider(height: 28),
                            Text(
                              word.plainWord,
                              style: const TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryBlue,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (!_showAnswer)
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () {
                          setState(() => _showAnswer = true);
                        },
                        child: const Text('إظهار الإجابة'),
                      ),
                    ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          onPressed: _markMastered,
                          child: const Text('أتقنته (+2 ⭐)'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _moveNext,
                          child: const Text('التالي'),
                        ),
                      ),
                    ],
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