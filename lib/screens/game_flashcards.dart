import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/word_item.dart';
import '../services/feedback_service.dart';
import '../services/progress_service.dart';
import '../services/tts_service.dart';
import '../theme/app_theme.dart';
import '../utils/lang.dart';
import '../widgets/game_result_dialog.dart';

class GameFlashcardsScreen extends StatefulWidget {
  final List<WordItem> words;
  final String title;

  const GameFlashcardsScreen({
    super.key,
    required this.words,
    required this.title,
  });

  @override
  State<GameFlashcardsScreen> createState() => _GameFlashcardsScreenState();
}

class _GameFlashcardsScreenState extends State<GameFlashcardsScreen> {
  int _currentIndex = 0;
  bool _isFlipped = false;
  int _starsEarned = 0;
  final Set<String> _memorizedWordIds = {};

  WordItem get currentWord => widget.words[_currentIndex];
  String get _lang => currentWord.language;

  @override
  void initState() {
    super.initState();
    _loadProgress();
    _speak();
  }

  @override
  void dispose() {
    TtsService().stop();
    super.dispose();
  }

  Future<void> _loadProgress() async {
    final learned = await ProgressService.getLearnedIds();
    if (!mounted) return;
    setState(() {
      for (final word in widget.words) {
        if (learned.contains(word.id)) _memorizedWordIds.add(word.id);
      }
    });
  }

  void _speak() {
    TtsService().speak(currentWord.word, currentWord.language);
  }

  void _toggleFlip() {
    setState(() => _isFlipped = !_isFlipped);
    if (_isFlipped) _speak();
  }

  void _goTo(int index) {
    setState(() {
      _currentIndex = index;
      _isFlipped = false;
    });
    _speak();
  }

  Future<void> _markAsMemorized() async {
    final word = currentWord;
    final isNew = await ProgressService.markWordLearned(word.id);
    // Stars only for words learned for the first time (no star farming).
    if (isNew) {
      await ProgressService.addStars(2);
      _starsEarned += 2;
    }
    if (!mounted) return;

    FeedbackService.correct();
    setState(() => _memorizedWordIds.add(word.id));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          tr(_lang,
              ar: 'ممتاز! تم حفظ الكلمة ⭐',
              en: 'Great! Word memorized ⭐'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppTheme.mintGreen,
        duration: const Duration(milliseconds: 900),
      ),
    );

    final allDone = _memorizedWordIds.length >= widget.words.length;
    if (allDone) {
      await Future.delayed(const Duration(milliseconds: 700));
      if (!mounted) return;
      final replay = await GameResultDialog.show(
        context,
        language: _lang,
        correct: _memorizedWordIds.length,
        total: widget.words.length,
        starsEarned: _starsEarned,
      );
      if (!mounted) return;
      if (replay) {
        setState(() {
          _starsEarned = 0;
          _currentIndex = 0;
          _isFlipped = false;
        });
        _speak();
      } else {
        Navigator.of(context).pop();
      }
    } else if (_currentIndex < widget.words.length - 1) {
      await Future.delayed(const Duration(milliseconds: 600));
      if (mounted) _goTo(_currentIndex + 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final word = currentWord;
    final isLearned = _memorizedWordIds.contains(word.id);

    return Directionality(
      textDirection: dirFor(_lang),
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.title),
          actions: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  const Icon(Icons.star_rounded, color: AppTheme.brightYellow, size: 28),
                  const SizedBox(width: 4),
                  Text(
                    '${_memorizedWordIds.length}/${widget.words.length}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ],
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                Text(
                  tr(_lang,
                      ar: 'اضغط على البطاقة لتقلبها واسمع النطق الصحيح 🎴',
                      en: 'Tap the card to flip it and hear the word 🎴'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: Center(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final cardHeight = min(380.0, constraints.maxHeight);
                        return GestureDetector(
                          onTap: _toggleFlip,
                          child: TweenAnimationBuilder<double>(
                            duration: const Duration(milliseconds: 500),
                            curve: Curves.easeInOutBack,
                            tween: Tween<double>(begin: 0, end: _isFlipped ? 180 : 0),
                            builder: (context, val, child) {
                              final isBack = val >= 90;
                              return Transform(
                                alignment: Alignment.center,
                                transform: Matrix4.identity()
                                  ..setEntry(3, 2, 0.001)
                                  ..rotateY((val * pi) / 180),
                                child: Container(
                                  width: double.infinity,
                                  height: cardHeight,
                                  padding: const EdgeInsets.all(24),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(32),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppTheme.primaryBlue.withValues(alpha: 0.18),
                                        blurRadius: 18,
                                        offset: const Offset(0, 10),
                                      ),
                                    ],
                                    border: Border.all(
                                      color: isLearned
                                          ? AppTheme.mintGreen
                                          : AppTheme.brightYellow,
                                      width: 3,
                                    ),
                                  ),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: isBack
                                        ? Transform(
                                            alignment: Alignment.center,
                                            transform: Matrix4.identity()..rotateY(pi),
                                            child: _buildBackCard(word),
                                          )
                                        : _buildFrontCard(word),
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconButton(
                      iconSize: 48,
                      color: AppTheme.primaryBlue,
                      icon: const Icon(Icons.arrow_back_ios_rounded),
                      onPressed: _currentIndex > 0 ? () => _goTo(_currentIndex - 1) : null,
                    ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            isLearned ? AppTheme.mintGreen : AppTheme.brightYellow,
                        foregroundColor: AppTheme.textDark,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                        elevation: 4,
                      ),
                      icon: Icon(
                        isLearned ? Icons.check_circle_rounded : Icons.star_rounded,
                        size: 28,
                      ),
                      label: Text(
                        isLearned
                            ? tr(_lang, ar: 'محفوظة! 🌟', en: 'Memorized! 🌟')
                            : tr(_lang, ar: 'حفظتها! ⭐', en: 'I know it! ⭐'),
                      ),
                      onPressed: _markAsMemorized,
                    ),
                    IconButton(
                      iconSize: 48,
                      color: AppTheme.primaryBlue,
                      icon: const Icon(Icons.arrow_forward_ios_rounded),
                      onPressed: _currentIndex < widget.words.length - 1
                          ? () => _goTo(_currentIndex + 1)
                          : null,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFrontCard(WordItem word) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(word.emoji, style: const TextStyle(fontSize: 96))
            .animate(key: ValueKey(word.id))
            .scale(duration: 350.ms),
        const SizedBox(height: 18),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 300),
          child: Text(
            word.hint,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.textDark,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: AppTheme.creamBg,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            word.category,
            style: TextStyle(color: Colors.blueGrey.shade600, fontSize: 15),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          tr(word.language,
              ar: '👆 اضغط لرؤية الكلمة وسماع نطقها',
              en: '👆 Tap to see the word and hear it'),
          style: const TextStyle(fontSize: 14, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildBackCard(WordItem word) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          word.word,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 52,
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryBlue,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          word.translation,
          style: TextStyle(
            fontSize: 22,
            color: Colors.grey.shade600,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 22),
        IconButton.filled(
          iconSize: 44,
          style: IconButton.styleFrom(
            backgroundColor: AppTheme.brightYellow,
            foregroundColor: AppTheme.textDark,
            padding: const EdgeInsets.all(18),
          ),
          icon: const Icon(Icons.volume_up_rounded),
          onPressed: _speak,
        ),
        const SizedBox(height: 10),
        Text(
          tr(word.language,
              ar: 'استمع وكرر بصوت عالٍ 🗣️',
              en: 'Listen and say it out loud 🗣️'),
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppTheme.mintGreen,
          ),
        ),
      ],
    );
  }
}
