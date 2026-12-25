import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';

import '../data/curriculum_data.dart';
import '../services/feedback_service.dart';
import '../services/progress_service.dart';
import '../theme/app_theme.dart';
import '../utils/lang.dart';
import '../widgets/exam_result_dialog.dart';

enum _ExamMode { training, challenge }

class ExamScreen extends StatefulWidget {
  final String grade;
  final String term;
  final String initialSubject;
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
  static const int _roundSize = 10;

  late String _term;
  late String _subject;
  String _examType = 'monthly';
  String _difficulty = 'all';
  String _governorate = 'الكل';
  _ExamMode _mode = _ExamMode.training;

  List<ExamQuestion> _questions = [];
  List<int> _order = [];
  final Set<String> _wrongQuestionIds = {};
  int _currentIndex = 0;
  int _score = 0;
  int _starsEarned = 0;
  int _wrongAttemptsOnCurrent = 0;
  int? _selectedChoice;
  String? _feedbackText;
  bool _isStarted = false;
  bool _isLoadingSession = true;
  bool _isMistakeReview = false;
  int _elapsedBeforeResume = 0;
  DateTime? _clockStartedAt;
  Timer? _clockTicker;

  bool get _isGrade4 => widget.grade.contains('الرابع');

  String get _sessionKey => Uri.encodeComponent(
        [
          widget.grade,
          _term,
          _subject,
          _examType,
          _difficulty,
          _governorate,
        ].join('|'),
      );

  int get _elapsedSeconds {
    final runningSeconds = _clockStartedAt == null
        ? 0
        : DateTime.now().difference(_clockStartedAt!).inSeconds;
    return _elapsedBeforeResume + runningSeconds;
  }

  bool get _canRetryWrongAnswer {
    if (_mode != _ExamMode.training ||
        _selectedChoice == null ||
        _wrongAttemptsOnCurrent > 0 ||
        _currentIndex >= _questions.length) {
      return false;
    }
    return _order[_selectedChoice!] != _questions[_currentIndex].correctIndex;
  }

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
    _restoreSavedSession();
  }

  @override
  void dispose() {
    _clockTicker?.cancel();
    super.dispose();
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

    if (_examType == 'midterm' ||
        _examType == 'final' ||
        _difficulty == 'hard') {
      pool.sort((a, b) {
        int rank(String difficulty) {
          if (_difficulty != 'all' && difficulty == _difficulty) return 0;
          return switch (difficulty) {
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

    _questions = pool.take(_targetQuestionCount()).toList();
    _currentIndex = 0;
    _score = 0;
    _starsEarned = 0;
    _wrongAttemptsOnCurrent = 0;
    _selectedChoice = null;
    _feedbackText = null;
    _wrongQuestionIds.clear();
    _isStarted = false;
    _isMistakeReview = false;
    _prepareQuestion();
  }

  Future<void> _restoreSavedSession() async {
    final raw = await ProgressService.loadExamSession(_sessionKey);
    if (!mounted) return;
    if (raw == null) {
      setState(() => _isLoadingSession = false);
      return;
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Saved exam session must be an object');
      }
      final ids = decoded['questionIds'];
      final rawWrongIds = decoded['wrongQuestionIds'];
      final rawOrder = decoded['answerOrder'];
      if (ids is! List ||
          ids.any((id) => id is! String) ||
          rawWrongIds is! List ||
          rawWrongIds.any((id) => id is! String) ||
          rawOrder is! List ||
          rawOrder.any((index) => index is! int)) {
        throw const FormatException('Saved exam session has invalid lists');
      }
      final questionById = {
        for (final question in egyptGovernorateExams) question.id: question,
      };
      final restoredQuestions = [
        for (final id in ids.cast<String>())
          if (questionById[id] != null) questionById[id]!,
      ];
      final index = decoded['currentIndex'];
      final score = decoded['score'];
      final stars = decoded['starsEarned'];
      final retryCount = decoded['wrongAttemptsOnCurrent'];
      final elapsed = decoded['elapsedSeconds'];
      final selected = decoded['selectedChoice'];
      final mode = decoded['mode'];
      if (restoredQuestions.length != ids.length ||
          index is! int ||
          index < 0 ||
          index >= restoredQuestions.length ||
          score is! int ||
          score < 0 ||
          score > restoredQuestions.length ||
          stars is! int ||
          stars < 0 ||
          retryCount is! int ||
          retryCount < 0 ||
          retryCount > 1 ||
          elapsed is! int ||
          elapsed < 0 ||
          (selected != null && selected is! int) ||
          (selected is int && (selected < 0 || selected >= rawOrder.length)) ||
          mode is! String ||
          !_orderIsValid(
            rawOrder.cast<int>(),
            restoredQuestions[index].choices.length,
          )) {
        throw const FormatException('Saved exam session is incomplete');
      }

      setState(() {
        _questions = restoredQuestions;
        _currentIndex = index;
        _score = score;
        _starsEarned = stars;
        _wrongAttemptsOnCurrent = retryCount;
        _selectedChoice = selected as int?;
        _order = rawOrder.cast<int>();
        _wrongQuestionIds
          ..clear()
          ..addAll(rawWrongIds.cast<String>());
        _mode = _ExamMode.values.firstWhere(
          (value) => value.name == mode,
          orElse: () => _ExamMode.training,
        );
        _isStarted = true;
        _isMistakeReview = false;
        _isLoadingSession = false;
      });
      _startClock(elapsedSeconds: elapsed);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('رجعنا جولتك من مكان ما وقفت 👏')),
      );
    } on FormatException catch (error) {
      await ProgressService.clearExamSession(_sessionKey);
      if (!mounted) return;
      debugPrint('Exam progress: discarded invalid saved session: $error');
      setState(() => _isLoadingSession = false);
    }
  }

  bool _orderIsValid(List<int> order, int choiceCount) {
    return order.length == choiceCount &&
        order.toSet().length == choiceCount &&
        order.every((index) => index >= 0 && index < choiceCount);
  }

  void _changeSettings(VoidCallback change) {
    setState(() {
      change();
      _loadQuestions();
      _isLoadingSession = true;
    });
    _restoreSavedSession();
  }

  void _prepareQuestion() {
    _selectedChoice = null;
    _wrongAttemptsOnCurrent = 0;
    _feedbackText = null;
    if (_currentIndex < _questions.length) {
      _order = List.generate(_questions[_currentIndex].choices.length, (i) => i)
        ..shuffle();
    } else {
      _order = [];
    }
  }

  int _pointsForQuestion(ExamQuestion question) {
    return switch (question.difficulty) {
      'hard' => 4,
      'medium' => 3,
      _ => 2,
    };
  }

  Future<void> _startSession() async {
    setState(() {
      _isStarted = true;
      _isMistakeReview = false;
      _currentIndex = 0;
      _score = 0;
      _starsEarned = 0;
      _wrongQuestionIds.clear();
      _prepareQuestion();
    });
    _startClock();
    await _saveSession();
  }

  void _startClock({int elapsedSeconds = 0}) {
    _clockTicker?.cancel();
    _elapsedBeforeResume = elapsedSeconds;
    _clockStartedAt = DateTime.now();
    _clockTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_mode == _ExamMode.challenge && mounted) {
        setState(() {});
      }
    });
  }

  int _stopClock() {
    final elapsed = _elapsedSeconds;
    _clockTicker?.cancel();
    _clockTicker = null;
    _clockStartedAt = null;
    _elapsedBeforeResume = elapsed;
    return elapsed;
  }

  Future<void> _saveSession() async {
    if (!_isStarted || _isMistakeReview || _questions.isEmpty) return;
    await ProgressService.saveExamSession(
      _sessionKey,
      jsonEncode({
        'questionIds': _questions.map((question) => question.id).toList(),
        'currentIndex': _currentIndex,
        'score': _score,
        'starsEarned': _starsEarned,
        'wrongQuestionIds': _wrongQuestionIds.toList(),
        'answerOrder': _order,
        'selectedChoice': _selectedChoice,
        'wrongAttemptsOnCurrent': _wrongAttemptsOnCurrent,
        'mode': _mode.name,
        'elapsedSeconds': _elapsedSeconds,
      }),
    );
  }

  Future<void> _onChoice(int position, ExamQuestion question) async {
    if (_selectedChoice != null) return;
    final correct = _order[position] == question.correctIndex;
    final points = _pointsForQuestion(question);
    setState(() {
      _selectedChoice = position;
      if (correct) {
        _score++;
        _starsEarned += points;
        _wrongQuestionIds.remove(question.id);
        _feedbackText = FeedbackService.praise('ar');
      } else {
        _wrongQuestionIds.add(question.id);
        _feedbackText =
            _mode == _ExamMode.training && _wrongAttemptsOnCurrent == 0
                ? 'مش دي، جرّب مرة تانية 💡'
                : 'الإجابة الصحيحة ظهرت، كمل شجاع 💪';
      }
    });
    if (correct) {
      FeedbackService.correct();
      await ProgressService.addStars(points);
    } else {
      FeedbackService.wrong('ar');
    }
    await _saveSession();
  }

  Future<void> _tryAgain() async {
    setState(() {
      _wrongAttemptsOnCurrent++;
      _selectedChoice = null;
      _feedbackText = null;
    });
    await _saveSession();
  }

  Future<void> _next() async {
    if (_currentIndex + 1 < _questions.length) {
      setState(() {
        _currentIndex++;
        _prepareQuestion();
      });
      await _saveSession();
      if (_currentIndex % _roundSize == 0) {
        await _showRoundBreak();
      }
      return;
    }
    await _finishSession();
  }

  Future<void> _showRoundBreak() async {
    final completedRound = _currentIndex ~/ _roundSize;
    final totalRounds = (_questions.length / _roundSize).ceil();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🎉', style: TextStyle(fontSize: 56)),
              const SizedBox(height: 8),
              Text(
                'خلصت الجولة $completedRound من $totalRounds!',
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text('جمعت $_starsEarned نجمة لحد دلوقتي ⭐'),
            ],
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            FilledButton.icon(
              onPressed: () => Navigator.pop(dialogContext),
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('نكمل!'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _finishSession() async {
    final elapsed = _stopClock();
    final mistakes = _questions
        .where((question) => _wrongQuestionIds.contains(question.id))
        .toList();
    if (!_isMistakeReview) {
      await ProgressService.clearExamSession(_sessionKey);
    }
    if (!mounted) return;

    final action = await ExamResultDialog.show(
      context,
      correct: _score,
      total: _questions.length,
      starsEarned: _starsEarned,
      elapsedSeconds: _mode == _ExamMode.challenge ? elapsed : 0,
      mistakeCount: mistakes.length,
      isMistakeReview: _isMistakeReview,
    );
    if (!mounted) return;

    if (action == ExamResultAction.replay) {
      setState(() {
        _questions.shuffle();
        _isStarted = true;
        _isMistakeReview = false;
        _resetSession();
      });
      _startClock();
      await _saveSession();
    } else if (action == ExamResultAction.reviewMistakes && !_isMistakeReview) {
      setState(() {
        _questions = mistakes;
        _mode = _ExamMode.training;
        _isStarted = true;
        _isMistakeReview = true;
        _resetSession();
      });
      _startClock();
    } else {
      Navigator.of(context).pop();
    }
  }

  void _resetSession() {
    _currentIndex = 0;
    _score = 0;
    _starsEarned = 0;
    _wrongQuestionIds.clear();
    _prepareQuestion();
  }

  @override
  Widget build(BuildContext context) {
    final currentQuestion =
        _currentIndex < _questions.length ? _questions[_currentIndex] : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isMistakeReview ? 'مراجعة الأخطاء 🔁' : 'المراجعات 🎮'),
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
              child: _isLoadingSession
                  ? const Center(child: CircularProgressIndicator())
                  : !_isStarted
                      ? _buildSetup()
                      : currentQuestion == null
                          ? const Center(
                              child: Text('لا توجد أسئلة متاحة حالياً.'))
                          : _buildPlaying(currentQuestion),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSetup() {
    return ListView(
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
              Text('🚀', style: TextStyle(fontSize: 38)),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'اختار جولتك واستعد للتحدي!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _setupSection(
          title: 'الترم',
          child: SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'الترم الأول', label: Text('الأول')),
              ButtonSegment(value: 'الترم الثاني', label: Text('الثاني')),
            ],
            selected: {_term},
            onSelectionChanged: (value) => _changeSettings(
              () => _term = value.first,
            ),
          ),
        ),
        _setupSection(
          title: 'نوع الاختبار',
          child: SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'monthly', label: Text('شهري')),
              ButtonSegment(value: 'midterm', label: Text('نصف العام')),
              ButtonSegment(value: 'final', label: Text('نهائي')),
            ],
            selected: {_examType},
            onSelectionChanged: (value) => _changeSettings(
              () => _examType = value.first,
            ),
          ),
        ),
        _setupSection(
          title: 'المادة',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _subjectChoice('all', 'كل المواد'),
              _subjectChoice('Arabic', 'عربي 📖'),
              _subjectChoice('Math', 'ماث ➕'),
              _subjectChoice('English', 'إنجليزي 🔤'),
              if (_isGrade4) _subjectChoice('Science', 'علوم 🔬'),
              if (_isGrade4) _subjectChoice('ICT', 'ICT 💻'),
            ],
          ),
        ),
        _setupSection(
          title: 'مستوى الأسئلة',
          child: SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'all', label: Text('متنوع')),
              ButtonSegment(value: 'easy', label: Text('سهل')),
              ButtonSegment(value: 'medium', label: Text('متوسط')),
              ButtonSegment(value: 'hard', label: Text('تحدي 🔥')),
            ],
            selected: {_difficulty},
            onSelectionChanged: (value) => _changeSettings(
              () => _difficulty = value.first,
            ),
          ),
        ),
        _setupSection(
          title: 'طريقة اللعب',
          child: SegmentedButton<_ExamMode>(
            segments: const [
              ButtonSegment(
                value: _ExamMode.training,
                label: Text('تدريب 🧠'),
              ),
              ButtonSegment(
                value: _ExamMode.challenge,
                label: Text('تحدي بوقت ⏱️'),
              ),
            ],
            selected: {_mode},
            onSelectionChanged: (value) {
              setState(() => _mode = value.first);
            },
          ),
        ),
        if (_examType == 'final' && _difficulty != 'all')
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Text(
              'المراجعة النهائية تشمل كل المستويات، وتعرض المستوى المختار أولاً.',
              style: TextStyle(color: AppTheme.textDark),
              textAlign: TextAlign.center,
            ),
          ),
        DropdownButtonFormField<String>(
          value: _governorate,
          decoration: const InputDecoration(labelText: 'المحافظة'),
          items: CurriculumData.governorates
              .map((governorate) => DropdownMenuItem(
                    value: governorate,
                    child: Text(governorate),
                  ))
              .toList(),
          onChanged: (value) {
            if (value == null) return;
            _changeSettings(() => _governorate = value);
          },
        ),
        const SizedBox(height: 14),
        if (_questions.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                const Text('🧩', style: TextStyle(fontSize: 28)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${_questions.length} سؤالًا • جولات من $_roundSize أسئلة',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Text('⭐ $_starsEarned'),
              ],
            ),
          ),
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: _questions.isEmpty ? null : _startSession,
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(62),
            backgroundColor: AppTheme.mintGreen,
          ),
          icon: const Icon(Icons.play_arrow_rounded, size: 28),
          label: Text(
            _questions.isEmpty ? 'لا توجد أسئلة' : 'ابدأ الجولة! 🎮',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  Widget _setupSection({required String title, required Widget child}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 7, right: 4),
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
          child,
        ],
      ),
    );
  }

  Widget _subjectChoice(String value, String label) {
    final selected = _subject == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => _changeSettings(() => _subject = value),
      selectedColor: AppTheme.primaryBlue.withValues(alpha: 0.18),
      side: BorderSide(
        color: selected ? AppTheme.primaryBlue : Colors.grey.shade300,
      ),
    );
  }

  Widget _buildPlaying(ExamQuestion question) {
    final isEnglish = looksEnglish(question.questionText);
    final totalRounds = (_questions.length / _roundSize).ceil();
    final roundNumber = (_currentIndex ~/ _roundSize) + 1;
    final roundQuestion = (_currentIndex % _roundSize) + 1;
    final retryPending = _canRetryWrongAnswer;
    final answered = _selectedChoice != null && !retryPending;
    final progress = (_currentIndex + (answered ? 1 : 0)) / _questions.length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: _statChip(
                '🎯',
                'الجولة $roundNumber / $totalRounds',
                AppTheme.purpleFun,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _statChip(
                '⭐',
                '$_starsEarned نجمة',
                AppTheme.brightYellow,
              ),
            ),
            if (_mode == _ExamMode.challenge) ...[
              const SizedBox(width: 8),
              Expanded(
                child: _statChip(
                  '⏱️',
                  _formatTime(_elapsedSeconds),
                  AppTheme.primaryBlue,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 14),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 12,
            backgroundColor: Colors.grey.shade200,
            valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.mintGreen),
          ),
        ),
        const SizedBox(height: 7),
        Text(
          'السؤال ${_currentIndex + 1} من ${_questions.length}  •  السؤال $roundQuestion من $_roundSize في الجولة',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.grey.shade700,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 14),
        Directionality(
          textDirection: isEnglish ? TextDirection.ltr : TextDirection.rtl,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.primaryBlue.withValues(alpha: 0.12),
                      AppTheme.purpleFun.withValues(alpha: 0.10),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: AppTheme.primaryBlue.withValues(alpha: 0.16),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '${_subjectEmoji(question.subject)}  ${question.subject}  •  ${_difficultyLabel(question.difficulty)}',
                      style: const TextStyle(
                        color: AppTheme.primaryBlue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      question.questionText,
                      style: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              for (int position = 0; position < _order.length; position++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _buildChoice(question, position, retryPending),
                ),
            ],
          ),
        ),
        if (_feedbackText != null) ...[
          const SizedBox(height: 4),
          Text(
            _feedbackText!,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: retryPending ? AppTheme.playfulCoral : AppTheme.mintGreen,
            ),
          ),
        ],
        if (retryPending) ...[
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: _tryAgain,
            icon: const Icon(Icons.lightbulb_outline_rounded),
            label: const Text('حاول مرة تانية'),
          ),
        ] else if (answered) ...[
          const SizedBox(height: 8),
          if (question.explanation.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.mintGreen.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                '💡 ${question.explanation}',
                style: const TextStyle(
                  color: AppTheme.textDark,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _next,
            icon: Icon(
              _currentIndex + 1 < _questions.length
                  ? Icons.arrow_forward_rounded
                  : Icons.flag_rounded,
            ),
            label: Text(
              _currentIndex + 1 < _questions.length
                  ? 'السؤال التالي'
                  : 'إنهاء الجولة',
            ),
          ),
        ],
      ],
    );
  }

  Widget _statChip(String emoji, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(emoji),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChoice(ExamQuestion question, int position, bool retryPending) {
    final hasAnswer = _selectedChoice != null;
    final isCorrectChoice = _order[position] == question.correctIndex;
    final isPicked = _selectedChoice == position;
    Color color = AppTheme.primaryBlue;
    IconData? icon;
    if (hasAnswer && !retryPending && isCorrectChoice) {
      color = AppTheme.mintGreen;
      icon = Icons.check_circle_rounded;
    } else if (hasAnswer && isPicked) {
      color = AppTheme.playfulCoral;
      icon = Icons.close_rounded;
    } else if (hasAnswer && !retryPending) {
      color = Colors.grey.shade400;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          if (!hasAnswer)
            BoxShadow(
              color: color.withValues(alpha: 0.18),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
        ],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(62),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        onPressed: hasAnswer ? null : () => _onChoice(position, question),
        child: Row(
          children: [
            Expanded(
              child: Text(
                question.choices[_order[position]],
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 19),
              ),
            ),
            if (icon != null) Icon(icon),
          ],
        ),
      ),
    );
  }

  String _subjectEmoji(String subject) => switch (subject) {
        'Arabic' => '📖',
        'English' => '🔤',
        'Math' => '🧮',
        'Science' => '🔬',
        _ => '⭐',
      };

  String _difficultyLabel(String difficulty) => switch (difficulty) {
        'easy' => 'سهل',
        'medium' => 'متوسط',
        'hard' => 'تحدي 🔥',
        _ => 'متنوع',
      };

  String _formatTime(int seconds) =>
      '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';
}
