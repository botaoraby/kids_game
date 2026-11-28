import 'package:flutter/material.dart';
import '../models/word_item.dart';
import '../services/feedback_service.dart';
import '../services/progress_service.dart';
import '../services/tts_service.dart';
import '../theme/app_theme.dart';
import '../utils/lang.dart';
import '../widgets/game_result_dialog.dart';

/// Tap letters or math equation parts in order to build the target answer.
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
  late List<WordItem> _roundWords;
  int _index = 0;
  List<String> _targetParts = [];
  List<_Tile> _tiles = [];
  List<int?> _slots = [];
  int _score = 0;
  int _starsEarned = 0;
  int _mistakes = 0;
  bool _solved = false;

  @override
  void initState() {
    super.initState();
    _roundWords = List.of(widget.words)..shuffle();
    if (_roundWords.length > 8) {
      _roundWords = _roundWords.take(8).toList();
    }
    _startRound();
  }

  List<String> _tokenizeAnswer(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return const [];

    // في المعادلات والأنماط الحسابية، نقسّم حسب المسافات أو الرموز الحسابية مع الإبقاء على الأرقام متعددة الخانات
    final hasMathSymbols = RegExp(r'[+\-*/=<>]').hasMatch(trimmed);
    if (hasMathSymbols) {
      final matches = RegExp(r'\d+|[+\-*/=<>]').allMatches(trimmed);
      final tokens = matches
          .map((m) => m.group(0)?.trim() ?? '')
          .where((t) => t.isNotEmpty)
          .toList();
      if (tokens.length >= 2) return tokens;
    }

    return trimmed.runes
        .map((r) => String.fromCharCode(r))
        .where((ch) => ch.trim().isNotEmpty)
        .toList();
  }

  void _startRound() {
    final word = _roundWords[_index];
    _targetParts = _tokenizeAnswer(word.plainWord);
    final indexed = <_Tile>[
      for (int i = 0; i < _targetParts.length; i++)
        _Tile(id: i, part: _targetParts[i]),
    ]..shuffle();

    setState(() {
      _tiles = indexed;
      _slots = List<int?>.filled(_targetParts.length, null);
      _solved = false;
    });

  }

  void _tapTile(int tileId) {
    if (_solved) return;
    if (_slots.contains(tileId)) return;
    final emptySlot = _slots.indexOf(null);
    if (emptySlot == -1) return;

    setState(() {
      _slots[emptySlot] = tileId;
    });
    _checkProgress();
  }

  void _tapSlot(int slotIndex) {
    if (_solved) return;
    if (_slots[slotIndex] == null) return;
    setState(() {
      _slots[slotIndex] = null;
    });
  }

  void _useHint() {
    if (_solved) return;
    final nextSlot = _slots.indexOf(null);
    if (nextSlot == -1) return;

    // إذا كان هناك عنصر موضوع في غير مكانه الصحيح في nextSlot أو قبله، نرجعه أولاً
    for (int i = 0; i <= nextSlot; i++) {
      final currentTileId = _slots[i];
      if (currentTileId != null && _tiles[currentTileId].part != _targetParts[i]) {
        setState(() {
          _slots[i] = null;
        });
        return;
      }
    }

    final expectedPart = _targetParts[nextSlot];
    final matchingTile = _tiles.firstWhere(
      (t) => t.part == expectedPart && !_slots.contains(t.id),
      orElse: () => _tiles.firstWhere((t) => !_slots.contains(t.id)),
    );

    setState(() {
      _slots[nextSlot] = matchingTile.id;
    });
    _checkProgress();
  }

  void _checkProgress() {
    if (_slots.any((s) => s == null)) return;
    final built = [for (final id in _slots) _tiles[id!].part].join();
    final expected = _targetParts.join();
    final word = _roundWords[_index];

    if (built == expected) {
      final earned = _mistakes == 0 ? 3 : 2;
      setState(() {
        _solved = true;
        _score++;
        _starsEarned += earned;
      });
      FeedbackService.correct();
    } else {
      _mistakes++;
      FeedbackService.wrong(word.plainWord);
      ProgressService.recordMistake(word.id);
      Future.delayed(const Duration(milliseconds: 550), () {
        if (!mounted || _solved) return;
        setState(() {
          _slots = List<int?>.filled(_targetParts.length, null);
        });
      });
    }
  }

  Future<void> _next() async {
    if (_index + 1 < _roundWords.length) {
      _index++;
      _mistakes = 0;
      _startRound();
      return;
    }

    if (!mounted) return;
    final replay = await GameResultDialog.show(
      context,
      language: _roundWords.first.language,
      correct: _score,
      total: _roundWords.length,
      starsEarned: _starsEarned,
    );
    if (!mounted) return;
    if (replay) {
      setState(() {
        _roundWords.shuffle();
        _index = 0;
        _score = 0;
        _starsEarned = 0;
        _mistakes = 0;
      });
      _startRound();
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final word = _roundWords[_index];
    final isEnglish = looksEnglish(word.plainWord);

    return Scaffold(
      appBar: AppBar(title: Text('${widget.title} • ترتيب العناصر')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  LinearProgressIndicator(
                    value: (_index + (_solved ? 1 : 0)) / _roundWords.length,
                    minHeight: 10,
                    borderRadius: BorderRadius.circular(10),
                    backgroundColor: Colors.grey.shade200,
                    valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'البطاقة ${_index + 1} من ${_roundWords.length}',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      TextButton.icon(
                        onPressed: _solved ? null : _useHint,
                        icon: const Icon(Icons.lightbulb_outline_rounded),
                        label: const Text('تلميح'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(word.emoji, style: const TextStyle(fontSize: 58)),
                  const SizedBox(height: 6),
                  Text(
                    word.translation,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    word.hint,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () {
                      TtsService().speak(word.plainWord, word.language);
                    },
                    icon: const Icon(Icons.volume_up_rounded),
                    label: Text(word.language == 'en' ? 'Hear it' : 'استمع'),
                  ),
                  const Spacer(),
                  Directionality(
                    textDirection: isEnglish ? TextDirection.ltr : TextDirection.rtl,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: [
                        for (int i = 0; i < _slots.length; i++)
                          _SlotBox(
                            part: _slots[i] == null ? null : _tiles[_slots[i]!].part,
                            solved: _solved,
                            onTap: () => _tapSlot(i),
                          ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  const Text(
                    'اضغط على الأجزاء بالترتيب الصحيح 🐝',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  Directionality(
                    textDirection: isEnglish ? TextDirection.ltr : TextDirection.rtl,
                    child: Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      alignment: WrapAlignment.center,
                      children: [
                        for (final tile in _tiles)
                          _PartButton(
                            part: tile.part,
                            used: _slots.contains(tile.id),
                            onTap: () => _tapTile(tile.id),
                          ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  if (_solved)
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _next,
                        child: Text(
                          _index + 1 < _roundWords.length ? 'التالي' : 'إنهاء اللعبة',
                        ),
                      ),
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

class _Tile {
  final int id;
  final String part;

  const _Tile({required this.id, required this.part});
}

class _SlotBox extends StatelessWidget {
  final String? part;
  final bool solved;
  final VoidCallback onTap;

  const _SlotBox({
    required this.part,
    required this.solved,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final filled = part != null;
    final wide = (part?.length ?? 1) > 1;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        constraints: BoxConstraints(minWidth: wide ? 56 : 44),
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: solved
              ? AppTheme.mintGreen.withValues(alpha: 0.2)
              : filled
                  ? AppTheme.primaryBlue.withValues(alpha: 0.12)
                  : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: solved
                ? AppTheme.mintGreen
                : filled
                    ? AppTheme.primaryBlue
                    : Colors.grey.shade300,
            width: 2,
          ),
        ),
        child: Text(
          part ?? '',
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: AppTheme.textDark,
          ),
        ),
      ),
    );
  }
}

class _PartButton extends StatelessWidget {
  final String part;
  final bool used;
  final VoidCallback onTap;

  const _PartButton({
    required this.part,
    required this.used,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final wide = part.length > 1;
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 150),
      opacity: used ? 0.28 : 1,
      child: Material(
        color: AppTheme.brightYellow,
        borderRadius: BorderRadius.circular(16),
        elevation: used ? 0 : 3,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: used ? null : onTap,
          child: Container(
            constraints: BoxConstraints(minWidth: wide ? 60 : 50),
            height: 54,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.center,
            child: Text(
              part,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppTheme.textDark,
              ),
            ),
          ),
        ),
      ),
    );
  }
}