import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/word_item.dart';
import '../services/feedback_service.dart';
import '../services/progress_service.dart';
import '../services/tts_service.dart';
import '../theme/app_theme.dart';
import '../utils/lang.dart';
import '../widgets/game_result_dialog.dart';
import '../widgets/letter_tile.dart';

class GameMissingLettersScreen extends StatefulWidget {
  final List<WordItem> words;
  final String title;

  const GameMissingLettersScreen({
    super.key,
    required this.words,
    required this.title,
  });

  @override
  State<GameMissingLettersScreen> createState() => _GameMissingLettersScreenState();
}

class _GameMissingLettersScreenState extends State<GameMissingLettersScreen> {
  late List<WordItem> _words;
  late List<String> _options;
  late ConfettiController _confettiController;

  int _currentIndex = 0;
  bool _solved = false;
  bool _hadMistake = false;
  int _wrongTick = 0;
  String? _lastWrong;
  String _praise = '';

  int _firstTryCorrect = 0;
  int _starsEarned = 0;

  WordItem get currentWord => _words[_currentIndex];
  String get _lang => currentWord.language;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
    _startGame();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    TtsService().stop();
    super.dispose();
  }

  void _startGame() {
    _words = [...widget.words]..shuffle();
    _currentIndex = 0;
    _firstTryCorrect = 0;
    _starsEarned = 0;
    _prepareWord();
  }

  void _prepareWord() {
    final word = currentWord;
    // Options are stored with the right letter first, so shuffle them and
    // make sure the correct letter is always present.
    final opts = [...word.options]..shuffle();
    if (!opts.contains(word.missingLetter)) {
      opts[0] = word.missingLetter;
      opts.shuffle();
    }
    _options = opts;
    _solved = false;
    _hadMistake = false;
    _lastWrong = null;
    _praise = '';
    _speakCurrentWord();
  }

  void _speakCurrentWord() {
    TtsService().speak(currentWord.word, currentWord.language);
  }

  Future<void> _checkAnswer(String chosen) async {
    if (_solved) return;
    final word = currentWord;

    if (chosen == word.missingLetter) {
      final stars = _hadMistake ? 1 : 3;
      setState(() {
        _solved = true;
        _praise = FeedbackService.praise(word.language);
        _starsEarned += stars;
        if (!_hadMistake) _firstTryCorrect++;
      });
      FeedbackService.correct();
      _confettiController.play();
      _speakCurrentWord();
      await ProgressService.addStars(stars);
      await ProgressService.markWordLearned(word.id);

      await Future.delayed(const Duration(milliseconds: 1600));
      if (!mounted) return;
      if (_currentIndex < _words.length - 1) {
        setState(() {
          _currentIndex++;
          _prepareWord();
        });
      } else {
        _finish();
      }
    } else {
      setState(() {
        _hadMistake = true;
        _lastWrong = chosen;
        _wrongTick++;
      });
      FeedbackService.wrong(word.language);
      ProgressService.recordMistake(word.id);
    }
  }

  Future<void> _finish() async {
    final replay = await GameResultDialog.show(
      context,
      language: _lang,
      correct: _firstTryCorrect,
      total: _words.length,
      starsEarned: _starsEarned,
    );
    if (!mounted) return;
    if (replay) {
      setState(_startGame);
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final word = currentWord;
    final progress = (_currentIndex + (_solved ? 1 : 0)) / _words.length;

    return Directionality(
      textDirection: dirFor(word.language),
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.title),
          actions: [
            IconButton(
              tooltip: tr(word.language, ar: 'استمع', en: 'Listen'),
              icon: const Icon(Icons.volume_up_rounded, size: 32, color: AppTheme.primaryBlue),
              onPressed: _speakCurrentWord,
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: Stack(
          children: [
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 12,
                        backgroundColor: Colors.grey.shade200,
                        valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.mintGreen),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      tr(word.language,
                          ar: 'الكلمة ${_currentIndex + 1} من ${_words.length}',
                          en: 'Word ${_currentIndex + 1} of ${_words.length}'),
                      style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.bold),
                    ),
                    Expanded(
                      child: Center(
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildWordCard(word),
                              const SizedBox(height: 22),
                              Text(
                                tr(word.language,
                                    ar: 'اختر الحرف الناقص:',
                                    en: 'Pick the missing letter:'),
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textDark,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Wrap(
                                alignment: WrapAlignment.center,
                                spacing: 14,
                                runSpacing: 14,
                                children: [
                                  for (final letter in _options) _buildOption(letter),
                                ],
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                height: 30,
                                child: Text(
                                  _praise,
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.mintGreen,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                shouldLoop: false,
                colors: const [
                  AppTheme.brightYellow,
                  AppTheme.playfulCoral,
                  AppTheme.mintGreen,
                  AppTheme.primaryBlue,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWordCard(WordItem word) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(word.emoji, style: const TextStyle(fontSize: 84))
                .animate(key: ValueKey(word.id))
                .scale(duration: 400.ms, curve: Curves.easeOutBack),
            const SizedBox(height: 10),
            Text(
              word.hint,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: Colors.black54),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: AppTheme.creamBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppTheme.primaryBlue.withValues(alpha: 0.3),
                  width: 2,
                ),
              ),
              // Scale long words down instead of overflowing the screen.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (int i = 0; i < word.plainWord.length; i++) _buildLetterSlot(word, i),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              word.translation,
              style: TextStyle(
                fontSize: 16,
                color: Colors.blueGrey.shade400,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOption(String letter) {
    final isWrongPick = _lastWrong == letter && !_solved;
    final isRightPick = _solved && letter == currentWord.missingLetter;

    Color color = AppTheme.primaryBlue;
    if (isRightPick) color = AppTheme.mintGreen;
    if (isWrongPick) color = AppTheme.playfulCoral;

    final tile = LetterTile(
      letter: letter,
      color: color,
      size: 80,
      onTap: () => _checkAnswer(letter),
    );

    if (isWrongPick) {
      // A new key each wrong tap restarts the shake animation.
      return tile
          .animate(key: ValueKey('wrong_$_wrongTick'))
          .shake(hz: 5, duration: 400.ms);
    }
    return tile;
  }

  Widget _buildLetterSlot(WordItem word, int index) {
    final isMissing = index == word.missingIndex;
    final char = isMissing ? (_solved ? word.missingLetter : '_') : word.plainWord[index];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isMissing
            ? (_solved
                ? AppTheme.mintGreen.withValues(alpha: 0.25)
                : AppTheme.brightYellow.withValues(alpha: 0.35))
            : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        char,
        style: TextStyle(
          fontSize: 40,
          fontWeight: FontWeight.bold,
          color: isMissing
              ? (_solved ? AppTheme.mintGreen : AppTheme.playfulCoral)
              : AppTheme.textDark,
        ),
      ),
    );
  }
}
