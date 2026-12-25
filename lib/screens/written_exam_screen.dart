import 'package:flutter/material.dart';

import '../data/curriculum_data.dart';
import '../models/word_item.dart';
import '../theme/app_theme.dart';
import '../utils/lang.dart';
import '../widgets/illustrated_picture.dart';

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
  late String _term;
  List<String> _availableSubjects = [];
  late String _subject;
  List<ExamQuestion> _questions = [];
  List<_MatchingItem> _matchItems = [];
  List<_MatchingItem> _pictureChoices = [];
  final Map<String, int?> _matchAnswers = {};
  String? _selectedMatchId;
  int? _score;

  @override
  void initState() {
    super.initState();
    _term = widget.term;
    _availableSubjects = _subjectsForTerm(_term);
    _subject = _availableSubjects.contains('Arabic')
        ? 'Arabic'
        : _availableSubjects.isNotEmpty
            ? _availableSubjects.first
            : 'Arabic';
    _loadSubjectContent();
  }

  List<String> _subjectsForTerm(String term) {
    return ExamQuestion.subjects.where((subject) {
      return CurriculumData.getExams(
            grade: widget.grade,
            term: term,
            examType: 'final',
            subject: subject,
          ).isNotEmpty ||
          CurriculumData.getExams(
            grade: widget.grade,
            term: term,
            examType: 'monthly',
            subject: subject,
          ).isNotEmpty;
    }).toList();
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
        'ICT' => 'ICT',
        _ => subject,
      };

  String _normalize(String value) {
    final westernDigits = value.replaceAllMapped(
      RegExp('[٠-٩]'),
      (match) => '${'٠١٢٣٤٥٦٧٨٩'.indexOf(match.group(0)!)}',
    );
    return westernDigits
        .replaceAll(RegExp(r'[ًٌٍَُِّْـ]'), '')
        .replaceAll(RegExp(r'\s+'), '')
        .trim()
        .toLowerCase();
  }

  void _loadSubjectContent() {
    _disposeAnswerControllers();
    var pool = CurriculumData.getExams(
      grade: widget.grade,
      term: _term,
      examType: 'final',
      subject: _subject,
    );
    if (pool.isEmpty) {
      pool = CurriculumData.getExams(
        grade: widget.grade,
        term: _term,
        examType: 'monthly',
        subject: _subject,
      );
    }
    pool.shuffle();
    if (_subject == 'Math') {
      final clockQuestions = pool.where((q) => q.clockHour != null).toList()
        ..shuffle();
      final regularQuestions = pool.where((q) => q.clockHour == null).toList()
        ..shuffle();
      _questions = [
        ...clockQuestions.take(3),
        ...regularQuestions.take(12),
      ]..shuffle();
    } else {
      _questions = pool.take(15).toList();
    }
    _answerControllers.addAll(
      List.generate(_questions.length, (_) => TextEditingController()),
    );

    if (_subject == 'Math') {
      _matchItems = _clockTimes()
          .map(
            (time) => _MatchingItem.clock(
              id: 'clock_${time.hour}_${time.minute}',
              label: _formatTime(time.hour, time.minute),
              hour: time.hour,
              minute: time.minute,
            ),
          )
          .toList();
    } else {
      final candidates = CurriculumData.getWordsByUnit(
        _subject,
        _term,
        grade: widget.grade,
      );
      final seenWords = <String>{};
      _matchItems = candidates
          .where((word) =>
              word.plainWord.trim().isNotEmpty &&
              word.emoji.trim().isNotEmpty &&
              seenWords.add(_normalize(word.plainWord)))
          .take(5)
          .map(_MatchingItem.fromWord)
          .toList();
    }
    _matchItems.shuffle();
    _pictureChoices = [..._matchItems]..shuffle();
    _matchAnswers.clear();
    _selectedMatchId = null;
    _score = null;
  }

  List<_ClockTime> _clockTimes() {
    if (widget.grade == ExamQuestion.grade1Name) {
      return _term == ExamQuestion.term1Name
          ? const [
              _ClockTime(3, 0),
              _ClockTime(6, 0),
              _ClockTime(9, 0),
              _ClockTime(12, 0),
            ]
          : const [
              _ClockTime(1, 30),
              _ClockTime(4, 30),
              _ClockTime(7, 30),
              _ClockTime(10, 30),
            ];
    }
    return _term == ExamQuestion.term1Name
        ? const [
            _ClockTime(2, 15),
            _ClockTime(4, 30),
            _ClockTime(7, 45),
            _ClockTime(10, 0),
          ]
        : const [
            _ClockTime(1, 10),
            _ClockTime(5, 25),
            _ClockTime(8, 40),
            _ClockTime(11, 55),
          ];
  }

  String _formatTime(int hour, int minute) =>
      '$hour:${minute.toString().padLeft(2, '0')}';

  void _changeSubject(String subject) {
    setState(() {
      _subject = subject;
      _loadSubjectContent();
    });
  }

  void _changeTerm(String term) {
    setState(() {
      _term = term;
      _availableSubjects = _subjectsForTerm(term);
      if (!_availableSubjects.contains(_subject)) {
        _subject = _availableSubjects.contains('Arabic')
            ? 'Arabic'
            : _availableSubjects.isNotEmpty
                ? _availableSubjects.first
                : 'Arabic';
      }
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
    for (final item in _matchItems) {
      final selected = _matchAnswers[item.id];
      if (selected != null && _pictureChoices[selected].id == item.id) {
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
      _selectedMatchId = null;
      _nameController.clear();
      _dateController.clear();
      _classController.clear();
    });
  }

  int get _totalQuestions => _questions.length + _matchItems.length;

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
                          '$_term • ${widget.grade}',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 14),
                        DropdownButtonFormField<String>(
                          key: const ValueKey('written-exam-term'),
                          value: _term,
                          decoration: const InputDecoration(
                            labelText: 'الترم',
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: ExamQuestion.term1Name,
                              child: Text('الترم الأول'),
                            ),
                            DropdownMenuItem(
                              value: ExamQuestion.term2Name,
                              child: Text('الترم الثاني'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null && value != _term) {
                              _changeTerm(value);
                            }
                          },
                        ),
                        if (_availableSubjects.length > 1) ...[
                          const SizedBox(height: 14),
                          DropdownButtonFormField<String>(
                            key: const ValueKey('written-exam-subject'),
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
                if (_matchItems.isNotEmpty) _buildMatchingQuestion(),
                if (_questions.isEmpty && _matchItems.isEmpty)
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
            if (question.clockHour != null && question.clockMinute != null) ...[
              const SizedBox(height: 12),
              Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3D6),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: IllustratedClockFace(
                      hour: question.clockHour!,
                      minute: question.clockMinute!,
                      size: 150,
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 10),
            TextField(
              controller: _answerControllers[index],
              keyboardType:
                  question.clockHour == null ? null : TextInputType.datetime,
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
    final isClockMatching = _subject == 'Math';
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isClockMatching
                  ? 'صِل الوقت بالساعة المناسبة 🕒'
                  : 'السؤال التالي: صِل كل كلمة بالصورة المناسبة',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              'اضغط على الكلمة، ثم اضغط على الصورة المناسبة ليظهر خط التوصيل.',
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                const rowHeight = 82.0;
                const connectionGap = 48.0;
                return SizedBox(
                  height: _matchItems.length * rowHeight,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _MatchingLinesPainter(
                            items: _matchItems,
                            pictureChoices: _pictureChoices,
                            connections: Map.of(_matchAnswers),
                            rowHeight: rowHeight,
                            gap: connectionGap,
                            showResults: _score != null,
                          ),
                        ),
                      ),
                      Column(
                        children: [
                          for (var row = 0; row < _matchItems.length; row++)
                            SizedBox(
                              height: rowHeight,
                              child: Directionality(
                                textDirection: TextDirection.ltr,
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: _buildWordMatchCard(
                                        _matchItems[row],
                                        isClockMatching: isClockMatching,
                                      ),
                                    ),
                                    const SizedBox(width: connectionGap),
                                    Expanded(
                                      child: _buildPictureMatchCard(row),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWordMatchCard(
    _MatchingItem item, {
    required bool isClockMatching,
  }) {
    final selected = _selectedMatchId == item.id;
    final isCorrect = _isCorrectMatch(item);
    return InkWell(
      onTap: () => setState(() {
        _selectedMatchId = item.id;
        _score = null;
      }),
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 66,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFFE6D8) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppTheme.playfulCoral : const Color(0xFFD8E1ED),
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_score != null)
              Icon(
                isCorrect ? Icons.check_circle : Icons.cancel,
                color: isCorrect ? Colors.green : Colors.red,
                size: 19,
              ),
            if (_score != null) const SizedBox(width: 5),
            Flexible(
              child: Text(
                item.label,
                textAlign: TextAlign.center,
                textDirection: isClockMatching || _subject != 'Arabic'
                    ? TextDirection.ltr
                    : TextDirection.rtl,
                style: TextStyle(
                  fontSize: isClockMatching ? 19 : 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPictureMatchCard(int index) {
    final item = _pictureChoices[index];
    final isConnected = _matchAnswers.containsValue(index);
    final isCorrect = _score != null &&
        _matchItems.any(
            (word) => _matchAnswers[word.id] == index && word.id == item.id);
    return InkWell(
      onTap: () {
        final selectedId = _selectedMatchId;
        if (selectedId == null) return;
        setState(() {
          _matchAnswers.removeWhere(
            (wordId, pictureIndex) =>
                wordId == selectedId || pictureIndex == index,
          );
          _matchAnswers[selectedId] = index;
          _selectedMatchId = null;
          _score = null;
        });
      },
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 76,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isConnected
                ? (isCorrect ? Colors.green : AppTheme.primaryBlue)
                : const Color(0xFFD8E1ED),
            width: isConnected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Flexible(
              child: IllustratedPicture(
                emoji: item.emoji,
                clockHour: item.hour,
                clockMinute: item.minute,
                size: 58,
                colorIndex: index,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              'صورة ${index + 1}',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: AppTheme.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _isCorrectMatch(_MatchingItem item) {
    final selected = _matchAnswers[item.id];
    return selected != null && _pictureChoices[selected].id == item.id;
  }
}

class _MatchingItem {
  final String id;
  final String label;
  final String emoji;
  final int? hour;
  final int? minute;

  const _MatchingItem({
    required this.id,
    required this.label,
    this.emoji = '',
    this.hour,
    this.minute,
  });

  factory _MatchingItem.fromWord(WordItem word) => _MatchingItem(
        id: word.id,
        label: word.plainWord,
        emoji: word.emoji,
      );

  factory _MatchingItem.clock({
    required String id,
    required String label,
    required int hour,
    required int minute,
  }) =>
      _MatchingItem(
        id: id,
        label: label,
        hour: hour,
        minute: minute,
      );
}

class _ClockTime {
  final int hour;
  final int minute;

  const _ClockTime(this.hour, this.minute);
}

class _MatchingLinesPainter extends CustomPainter {
  final List<_MatchingItem> items;
  final List<_MatchingItem> pictureChoices;
  final Map<String, int?> connections;
  final double rowHeight;
  final double gap;
  final bool showResults;

  const _MatchingLinesPainter({
    required this.items,
    required this.pictureChoices,
    required this.connections,
    required this.rowHeight,
    required this.gap,
    required this.showResults,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final leftX = (size.width - gap) / 2;
    final rightX = leftX + gap;
    for (var wordIndex = 0; wordIndex < items.length; wordIndex++) {
      final pictureIndex = connections[items[wordIndex].id];
      if (pictureIndex == null || pictureIndex >= pictureChoices.length) {
        continue;
      }
      final isCorrect = items[wordIndex].id == pictureChoices[pictureIndex].id;
      final color = showResults
          ? (isCorrect ? const Color(0xFF35A66F) : const Color(0xFFE36A62))
          : const Color(0xFF7861D8);
      final paint = Paint()
        ..color = color.withValues(alpha: 0.85)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round;
      final start = Offset(leftX, rowHeight * (wordIndex + 0.5));
      final end = Offset(rightX, rowHeight * (pictureIndex + 0.5));
      final path = Path()
        ..moveTo(start.dx, start.dy)
        ..cubicTo(
          size.width / 2 - gap / 4,
          start.dy,
          size.width / 2 + gap / 4,
          end.dy,
          end.dx,
          end.dy,
        );
      canvas.drawPath(path, paint);
      canvas.drawCircle(start, 4, Paint()..color = color);
      canvas.drawCircle(end, 4, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant _MatchingLinesPainter oldDelegate) {
    return oldDelegate.connections != connections ||
        oldDelegate.showResults != showResults ||
        oldDelegate.items != items ||
        oldDelegate.pictureChoices != pictureChoices;
  }
}
