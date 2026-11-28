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

class GameSpellingBeeScreen extends StatefulWidget {
  final List<WordItem> words;
  final String title;

  const GameSpellingBeeScreen({
    super.key,
    required this.words,
    required this.title,
  });

  @override
  State<GameSpellingBeeScreen> createState() => _GameSpellingBeeScreenState();
}

class _GameSpellingBeeScreenState extends State<GameSpellingBeeScreen> {
  late List<WordItem> _words;
  late List<String> _shuffledLetters;
  final List<String> _assembledLetters = [];
  late ConfettiController _confettiController;

  int _currentIndex = 0;
  bool _isSuccess = false;
  bool _hadMistake = false;
  int _wrongTick = 0;
  int? _wrongIndex;

  int _firstTryCorrect = 0;
  int _starsEarned = 0;

  WordItem get currentWord => _words[_currentIndex];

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
    _initCurrentWord();
  }

  void _initCurrentWord() {
    _assembledLetters.clear();
    _isSuccess = false;
    _hadMistake = false;
    _wrongIndex = null;

    final target = currentWord.plainWord.split('');
    var letters = [...target]..shuffle();
    // Avoid showing the letters already in the right order.
    if (target.length > 1) {
      for (int tries = 0; tries < 5 && _sameOrder(letters, target); tries++) {
        letters = [...target]..shuffle();
      }
    }
    _shuffledLetters = letters;
    _speak();
  }

  bool _sameOrder(List<String> a, List<String> b) {
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  void _speak() {
    TtsService().speak(currentWord.word, currentWord.language);
  }

  void _onLetterTap(int index) {
    if (_isSuccess) return;

    final tappedLetter = _shuffledLetters[index];
    final targetWord = currentWord.plainWord;
    final nextExpectedIndex = _assembledLetters.length;

    if (tappedLetter == targetWord[nextExpectedIndex]) {
      setState(() {
        _assembledLetters.add(tappedLetter);
        _shuffledLetters.removeAt(index);
        _wrongIndex = null;
      });
      if (_assembledLetters.length == targetWord.length) {
        _onWordCompleted();
      }
    } else {
      setState(() {
        _hadMistake = true;
        _wrongIndex = index;
        _wrongTick++;
      });
      FeedbackService.wrong(currentWord.language);
      ProgressService.recordMistake(currentWord.id);
    }
  }

  Future<void> _onWordCompleted() async {
    final stars = _hadMistake ? 2 : 4;
    setState(() {
      _isSuccess = true;
      _starsEarned += stars;
      if (!_hadMistake) _firstTryCorrect++;
    });
    FeedbackService.correct();
    _confettiController.play();
    _speak();
    await ProgressService.addStars(stars);
    await ProgressService.markWordLearned(currentWord.id);

    await Future.delayed(const Duration(milliseconds: 1800));
    if (!mounted) return;

    if (_currentIndex < _words.length - 1) {
      setState(() {
        _currentIndex++;
        _initCurrentWord();
      });
    } else {
      _finish();
    }
  }

  Future<void> _finish() async {
    final replay = await GameResultDialog.show(
      context,
      language: currentWord.language,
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
    final lang = word.language;
    final progress = (_currentIndex + (_isSuccess ? 1 : 0)) / _words.length;

    return Directionality(
      textDirection: dirFor(lang),
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.title),
          actions: [
            IconButton(
              tooltip: tr(lang, ar: 'استمع', en: 'Listen'),
              icon: const Icon(Icons.volume_up_rounded, size: 32, color: AppTheme.primaryBlue),
              onPressed: _speak,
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
                      tr(lang,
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
                              Text(word.emoji, style: const TextStyle(fontSize: 84))
                                  .animate(key: ValueKey(word.id))
                                  .scale(duration: 400.ms, curve: Curves.easeOutBack),
                              const SizedBox(height: 8),
                              Text(
                                word.translation,
                                style: const TextStyle(
                                  fontSize: 20,
                                  color: Colors.black54,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 10),
                              FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppTheme.brightYellow,
                                  foregroundColor: AppTheme.textDark,
                                ),
                                onPressed: _speak,
                                icon: const Icon(Icons.volume_up_rounded, size: 28),
                                label: Text(tr(lang, ar: 'اسمع الكلمة', en: 'Hear the word')),
                              ),
                              const SizedBox(height: 22),
                              _buildSlots(word),
                              const SizedBox(height: 26),
                              Text(
                                tr(lang,
                                    ar: 'رتّب الحروف لتكوين الكلمة 🐝',
                                    en: 'Tap the letters in order 🐝'),
                                style: const TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textDark,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Wrap(
                                alignment: WrapAlignment.center,
                                spacing: 12,
                                runSpacing: 12,
                                children: [
                                  for (int i = 0; i < _shuffledLetters.length; i++)
                                    _buildPoolTile(i),
                                ],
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
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlots(WordItem word) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: List.generate(word.plainWord.length, (i) {
        final hasLetter = i < _assembledLetters.length;
        return Container(
          width: 54,
          height: 64,
          decoration: BoxDecoration(
            color: hasLetter ? AppTheme.mintGreen : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: hasLetter
                  ? AppTheme.mintGreen
                  : AppTheme.primaryBlue.withValues(alpha: 0.4),
              width: 2.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            hasLetter ? _assembledLetters[i] : '',
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        );
      }),
    );
  }

  Widget _buildPoolTile(int index) {
    final isWrong = _wrongIndex == index;
    final tile = LetterTile(
      letter: _shuffledLetters[index],
      color: isWrong ? AppTheme.playfulCoral : AppTheme.brightYellow,
      textColor: isWrong ? Colors.white : AppTheme.textDark,
      size: 72,
      onTap: () => _onLetterTap(index),
    );
    if (isWrong) {
      return tile
          .animate(key: ValueKey('wrong_$_wrongTick'))
          .shake(hz: 5, duration: 400.ms);
    }
    return tile;
  }
}
