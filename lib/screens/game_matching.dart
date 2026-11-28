import 'dart:math';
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

/// Match each picture with its word. Words are played in rounds of 4 pairs.
class GameMatchingScreen extends StatefulWidget {
  final List<WordItem> words;
  final String title;

  const GameMatchingScreen({
    super.key,
    required this.words,
    required this.title,
  });

  @override
  State<GameMatchingScreen> createState() => _GameMatchingScreenState();
}

class _GameMatchingScreenState extends State<GameMatchingScreen> {
  static const int _pairsPerRound = 4;

  late List<List<WordItem>> _rounds;
  late List<WordItem> _pictures;
  late List<WordItem> _labels;
  late ConfettiController _confettiController;

  final Set<String> _matched = {};
  final Set<String> _mistakeIds = {};

  int _roundIndex = 0;
  String? _selectedPicture;
  String? _selectedLabel;
  String? _wrongPicture;
  String? _wrongLabel;
  int _wrongTick = 0;
  bool _busy = false;
  String _praise = '';

  int _firstTryCorrect = 0;
  int _starsEarned = 0;

  String get _lang => widget.words.first.language;
  List<WordItem> get _round => _rounds[_roundIndex];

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
    final shuffled = [...widget.words]..shuffle();
    final rounds = <List<WordItem>>[];
    for (int i = 0; i < shuffled.length; i += _pairsPerRound) {
      rounds.add(shuffled.sublist(i, min(i + _pairsPerRound, shuffled.length)));
    }
    // A lonely last word joins the previous round instead of its own round.
    if (rounds.length > 1 && rounds.last.length == 1) {
      final last = rounds.removeLast();
      rounds.last.addAll(last);
    }
    _rounds = rounds;
    _roundIndex = 0;
    _firstTryCorrect = 0;
    _starsEarned = 0;
    _mistakeIds.clear();
    _startRound();
  }

  void _startRound() {
    _pictures = [..._round]..shuffle();
    _labels = [..._round]..shuffle();
    _matched.clear();
    _selectedPicture = null;
    _selectedLabel = null;
    _wrongPicture = null;
    _wrongLabel = null;
    _praise = '';
    _busy = false;
  }

  void _onPictureTap(WordItem word) {
    if (_busy || _matched.contains(word.id)) return;
    TtsService().speak(word.word, word.language);
    setState(() => _selectedPicture = word.id);
    _evaluate();
  }

  void _onLabelTap(WordItem word) {
    if (_busy || _matched.contains(word.id)) return;
    setState(() => _selectedLabel = word.id);
    _evaluate();
  }

  Future<void> _evaluate() async {
    final picture = _selectedPicture;
    final label = _selectedLabel;
    if (picture == null || label == null) return;
    if (picture == label) {
      await _onMatch(picture);
    } else {
      await _onMismatch(picture, label);
    }
  }

  Future<void> _onMatch(String id) async {
    _busy = true;
    final word = _round.firstWhere((w) => w.id == id);
    final hadMistake = _mistakeIds.contains(id);
    final stars = hadMistake ? 1 : 2;

    setState(() {
      _matched.add(id);
      _selectedPicture = null;
      _selectedLabel = null;
      _starsEarned += stars;
      if (!hadMistake) _firstTryCorrect++;
      _praise = FeedbackService.praise(word.language);
    });
    FeedbackService.correct();
    TtsService().speak(word.word, word.language);
    ProgressService.addStars(stars);
    ProgressService.markWordLearned(id);

    if (_matched.length == _round.length) {
      _confettiController.play();
      await Future.delayed(const Duration(milliseconds: 1400));
      if (!mounted) return;
      if (_roundIndex < _rounds.length - 1) {
        setState(() {
          _roundIndex++;
          _startRound();
        });
      } else {
        await _finish();
      }
    } else {
      _busy = false;
    }
  }

  Future<void> _onMismatch(String pictureId, String labelId) async {
    _busy = true;
    _mistakeIds.add(pictureId);
    setState(() {
      _wrongPicture = pictureId;
      _wrongLabel = labelId;
      _wrongTick++;
    });
    FeedbackService.wrong(_lang);
    ProgressService.recordMistake(pictureId);

    await Future.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;
    setState(() {
      _selectedPicture = null;
      _selectedLabel = null;
      _wrongPicture = null;
      _wrongLabel = null;
      _busy = false;
    });
  }

  Future<void> _finish() async {
    final replay = await GameResultDialog.show(
      context,
      language: _lang,
      correct: _firstTryCorrect,
      total: widget.words.length,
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
    return Directionality(
      textDirection: dirFor(_lang),
      child: Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: Stack(
          children: [
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                child: Column(
                  children: [
                    Text(
                      tr(_lang,
                          ar: 'الجولة ${_roundIndex + 1} من ${_rounds.length}',
                          en: 'Round ${_roundIndex + 1} of ${_rounds.length}'),
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      tr(_lang,
                          ar: 'اضغط على الصورة ثم على كلمتها 👆',
                          en: 'Tap a picture, then its word 👆'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                    SizedBox(
                      height: 30,
                      child: Text(
                        _praise,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.mintGreen,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              children: [
                                for (final w in _pictures)
                                  Expanded(child: _buildPictureTile(w)),
                              ],
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              children: [
                                for (final w in _labels) Expanded(child: _buildLabelTile(w)),
                              ],
                            ),
                          ),
                        ],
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

  Widget _buildPictureTile(WordItem word) {
    return _tile(
      id: word.id,
      selected: _selectedPicture == word.id,
      wrong: _wrongPicture == word.id,
      onTap: () => _onPictureTap(word),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(word.emoji, style: const TextStyle(fontSize: 52)),
      ),
    );
  }

  Widget _buildLabelTile(WordItem word) {
    return _tile(
      id: word.id,
      selected: _selectedLabel == word.id,
      wrong: _wrongLabel == word.id,
      onTap: () => _onLabelTap(word),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          word.word,
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: AppTheme.textDark,
          ),
        ),
      ),
    );
  }

  Widget _tile({
    required String id,
    required bool selected,
    required bool wrong,
    required VoidCallback onTap,
    required Widget child,
  }) {
    final matched = _matched.contains(id);

    Color border = Colors.grey.shade300;
    Color fill = Colors.white;
    if (matched) {
      border = AppTheme.mintGreen;
      fill = AppTheme.mintGreen.withValues(alpha: 0.15);
    } else if (wrong) {
      border = AppTheme.playfulCoral;
      fill = AppTheme.playfulCoral.withValues(alpha: 0.15);
    } else if (selected) {
      border = AppTheme.primaryBlue;
      fill = AppTheme.primaryBlue.withValues(alpha: 0.10);
    }

    Widget tile = GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: border, width: selected || matched || wrong ? 4 : 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Center(child: child),
            if (matched)
              const Align(
                alignment: Alignment.topRight,
                child: Icon(Icons.check_circle_rounded, color: AppTheme.mintGreen, size: 26),
              ),
          ],
        ),
      ),
    );

    if (wrong) {
      tile = tile
          .animate(key: ValueKey('wrong_${_wrongTick}_$id'))
          .shake(hz: 5, duration: 400.ms);
    }
    return tile;
  }
}
