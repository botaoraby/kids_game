import 'package:shared_preferences/shared_preferences.dart';

/// Snapshot of a child's progress, used to decide which badges are earned.
class ProgressStats {
  final int stars;
  final int learnedWords;
  final int streak;
  final int perfectGames;
  final int gamesPlayed;

  const ProgressStats({
    required this.stars,
    required this.learnedWords,
    required this.streak,
    required this.perfectGames,
    required this.gamesPlayed,
  });
}

class GameBadge {
  final String id;
  final String emoji;
  final String title;
  final String description;
  final bool Function(ProgressStats stats) isEarned;

  const GameBadge({
    required this.id,
    required this.emoji,
    required this.title,
    required this.description,
    required this.isEarned,
  });
}

/// Stores progress per user (keys are prefixed with the logged-in username).
class ProgressService {
  ProgressService._();

  static String _user = 'guest';

  /// Must be called after login so progress is kept separately per child.
  static void setUser(String? username) {
    final clean = (username ?? '').trim().toLowerCase();
    _user = clean.isEmpty ? 'guest' : clean;
  }

  static String _k(String key) => 'p_${_user}_$key';

  static final List<GameBadge> allBadges = [
    GameBadge(
      id: 'first_star',
      emoji: '⭐',
      title: 'أول نجمة',
      description: 'اجمع أول نجمة',
      isEarned: (s) => s.stars >= 1,
    ),
    GameBadge(
      id: 'stars_50',
      emoji: '🌟',
      title: 'نجم صغير',
      description: 'اجمع 50 نجمة',
      isEarned: (s) => s.stars >= 50,
    ),
    GameBadge(
      id: 'stars_150',
      emoji: '🏅',
      title: 'نجم كبير',
      description: 'اجمع 150 نجمة',
      isEarned: (s) => s.stars >= 150,
    ),
    GameBadge(
      id: 'words_5',
      emoji: '📘',
      title: 'قارئ صغير',
      description: 'تعلّم 5 كلمات',
      isEarned: (s) => s.learnedWords >= 5,
    ),
    GameBadge(
      id: 'words_15',
      emoji: '📚',
      title: 'محب الكتب',
      description: 'تعلّم 15 كلمة',
      isEarned: (s) => s.learnedWords >= 15,
    ),
    GameBadge(
      id: 'words_30',
      emoji: '🎓',
      title: 'عبقري الكلمات',
      description: 'تعلّم 30 كلمة',
      isEarned: (s) => s.learnedWords >= 30,
    ),
    GameBadge(
      id: 'streak_3',
      emoji: '🔥',
      title: 'ثلاثة أيام',
      description: 'العب 3 أيام متتالية',
      isEarned: (s) => s.streak >= 3,
    ),
    GameBadge(
      id: 'streak_7',
      emoji: '🚀',
      title: 'أسبوع كامل',
      description: 'العب 7 أيام متتالية',
      isEarned: (s) => s.streak >= 7,
    ),
    GameBadge(
      id: 'perfect_1',
      emoji: '🎯',
      title: 'بلا أخطاء',
      description: 'أنهِ لعبة بدون أي خطأ',
      isEarned: (s) => s.perfectGames >= 1,
    ),
    GameBadge(
      id: 'perfect_5',
      emoji: '👑',
      title: 'ملك الدقة',
      description: 'أنهِ 5 ألعاب بدون أخطاء',
      isEarned: (s) => s.perfectGames >= 5,
    ),
  ];

  // ---------------------------------------------------------------- stars

  static Future<int> getStars() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_k('stars')) ?? 0;
  }

  static Future<void> addStars(int amount) async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt(_k('stars')) ?? 0;
    await prefs.setInt(_k('stars'), current + amount);
    await recordActivity();
  }

  // ---------------------------------------------------------------- words

  static Future<Set<String>> getLearnedIds() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_k('learned')) ?? const <String>[]).toSet();
  }

  /// Returns true when the word was learned for the first time.
  static Future<bool> markWordLearned(String wordId) async {
    final prefs = await SharedPreferences.getInstance();
    final ids =
        (prefs.getStringList(_k('learned')) ?? const <String>[]).toSet();
    if (!ids.add(wordId)) return false;
    await prefs.setStringList(_k('learned'), ids.toList());
    await recordActivity();
    return true;
  }

  static Future<bool> isWordLearned(String wordId) async {
    return (await getLearnedIds()).contains(wordId);
  }

  static Future<int> learnedCount(Iterable<String> wordIds) async {
    final learned = await getLearnedIds();
    return wordIds.where((id) => learned.contains(id)).length;
  }

  // ------------------------------------------------------------- mistakes

  static Future<void> recordMistake(String wordId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _k('miss_$wordId');
    await prefs.setInt(key, (prefs.getInt(key) ?? 0) + 1);
  }

  static Future<String?> loadExamSession(String sessionId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_k('exam_session_$sessionId'));
  }

  static Future<void> saveExamSession(String sessionId, String snapshot) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_k('exam_session_$sessionId'), snapshot);
  }

  static Future<void> clearExamSession(String sessionId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_k('exam_session_$sessionId'));
  }

  static Future<int> mistakeCount(String wordId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_k('miss_$wordId')) ?? 0;
  }

  // --------------------------------------------------------------- streak

  static String _dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Called whenever the child does something; keeps the daily streak.
  static Future<void> recordActivity() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final today = _dateKey(now);
    final last = prefs.getString(_k('last_active'));
    if (last == today) return;

    final yesterday = _dateKey(DateTime(now.year, now.month, now.day - 1));
    final streak = prefs.getInt(_k('streak')) ?? 0;
    await prefs.setInt(_k('streak'), last == yesterday ? streak + 1 : 1);
    await prefs.setString(_k('last_active'), today);
  }

  static Future<int> getStreak() async {
    final prefs = await SharedPreferences.getInstance();
    final last = prefs.getString(_k('last_active'));
    if (last == null) return 0;
    final now = DateTime.now();
    final today = _dateKey(now);
    final yesterday = _dateKey(DateTime(now.year, now.month, now.day - 1));
    if (last != today && last != yesterday) return 0;
    return prefs.getInt(_k('streak')) ?? 0;
  }

  // ---------------------------------------------------------- game stats

  static Future<void> recordGameResult({required bool perfect}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(
        _k('games_played'), (prefs.getInt(_k('games_played')) ?? 0) + 1);
    if (perfect) {
      await prefs.setInt(
          _k('perfect_games'), (prefs.getInt(_k('perfect_games')) ?? 0) + 1);
    }
    await recordActivity();
  }

  static Future<ProgressStats> getStats() async {
    final prefs = await SharedPreferences.getInstance();
    final learned = await getLearnedIds();
    return ProgressStats(
      stars: prefs.getInt(_k('stars')) ?? 0,
      learnedWords: learned.length,
      streak: await getStreak(),
      perfectGames: prefs.getInt(_k('perfect_games')) ?? 0,
      gamesPlayed: prefs.getInt(_k('games_played')) ?? 0,
    );
  }

  // --------------------------------------------------------------- badges

  static Future<Set<String>> earnedBadgeIds() async {
    final stats = await getStats();
    return allBadges.where((b) => b.isEarned(stats)).map((b) => b.id).toSet();
  }

  /// Returns badges earned since the last call, and remembers them.
  static Future<List<GameBadge>> claimNewBadges() async {
    final prefs = await SharedPreferences.getInstance();
    final stats = await getStats();
    final seen =
        (prefs.getStringList(_k('badges_seen')) ?? const <String>[]).toSet();
    final fresh = allBadges
        .where((b) => b.isEarned(stats) && !seen.contains(b.id))
        .toList();
    if (fresh.isNotEmpty) {
      seen.addAll(fresh.map((b) => b.id));
      await prefs.setStringList(_k('badges_seen'), seen.toList());
    }
    return fresh;
  }
}
